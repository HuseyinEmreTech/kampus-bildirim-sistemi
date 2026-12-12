import csv
import io
from collections.abc import AsyncIterator
from typing import Annotated, Any

import httpx
from fastapi import Depends, FastAPI, Header, HTTPException, Query, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse, Response
from starlette.exceptions import HTTPException as StarletteHTTPException

from app.contracts import ReportCategory, ReportStatus
from app.settings import Settings, get_settings

CSV_FIELDS = ("reportId", "category", "description", "status", "createdAt", "place")
SPREADSHEET_FORMULA_PREFIXES = ("=", "+", "-", "@")
INVALID_CORE_RESPONSE_DETAIL = "Core API returned an invalid response."
INVALID_REPORT_DETAIL = "Core API returned an invalid report."

app = FastAPI(title="Campus Report Python Service")

ERROR_CODES = {
    400: "VALIDATION_ERROR", 401: "UNAUTHORIZED", 403: "FORBIDDEN",
    404: "NOT_FOUND", 405: "METHOD_NOT_ALLOWED", 429: "RATE_LIMITED",
    500: "INTERNAL_ERROR", 502: "BAD_GATEWAY", 503: "SERVICE_UNAVAILABLE",
}


def _error_response(status: int, message: str, details: str = "", headers=None):
    return JSONResponse(status_code=status, headers=headers, content={
        "error": {"code": ERROR_CODES.get(status, "HTTP_ERROR"),
                  "message": message, "details": details},
    })


@app.exception_handler(StarletteHTTPException)
async def http_error(_request: Request, error: StarletteHTTPException):
    return _error_response(error.status_code, str(error.detail), headers=error.headers)


@app.exception_handler(RequestValidationError)
async def validation_error(_request: Request, error: RequestValidationError):
    # Yalnızca alan yolu; token, ham gövde veya hatalı değer yanıta taşınmaz.
    fields = sorted({".".join(str(part) for part in item["loc"])
                     for item in error.errors()})
    return _error_response(400, "İstek alanları geçersiz.", ",".join(fields))


@app.exception_handler(Exception)
async def server_error(_request: Request, _error: Exception):
    return _error_response(500, "Sunucu hatası.")


async def get_core_client(
    settings: Annotated[Settings, Depends(get_settings)],
) -> AsyncIterator[httpx.AsyncClient]:
    async with httpx.AsyncClient(
        base_url=settings.core_api_base_url,
        timeout=settings.core_api_timeout_seconds,
    ) as client:
        yield client


def _require_bearer_token(authorization: str | None) -> str:
    parts = authorization.split() if authorization else []
    if len(parts) != 2 or parts[0].lower() != "bearer":
        raise HTTPException(
            status_code=401,
            detail="Bearer access token is required.",
        )
    return authorization


def _core_payload_items(payload: Any) -> tuple[list[dict[str, Any]], int]:
    if not isinstance(payload, dict):
        raise HTTPException(status_code=502, detail=INVALID_CORE_RESPONSE_DETAIL)

    items = payload.get("items")
    total = payload.get("total")
    if (
        not isinstance(items, list)
        or not isinstance(total, int)
        or isinstance(total, bool)
        or total < 0
        or any(not isinstance(item, dict) for item in items)
    ):
        raise HTTPException(status_code=502, detail=INVALID_CORE_RESPONSE_DETAIL)

    return items, total


def _report_query_params(
    page: int,
    page_size: int,
    status: ReportStatus | None,
    category: ReportCategory | None,
    assignee: str | None,
    building_id: str | None,
) -> dict[str, str | int]:
    params: dict[str, str | int] = {"page": page, "pageSize": page_size}
    if status is not None:
        params["status"] = status.value
    if category is not None:
        params["category"] = category.value
    if assignee is not None:
        params["assignee"] = assignee
    if building_id is not None:
        params["buildingId"] = building_id
    return params


def _raise_for_core_status(upstream: httpx.Response) -> None:
    if 400 <= upstream.status_code < 500:
        raise HTTPException(
            status_code=upstream.status_code,
            detail="Core API rejected the request.",
        )
    if upstream.status_code < 200 or upstream.status_code >= 300:
        raise HTTPException(status_code=502, detail="Core API request failed.")


async def _fetch_report_page(
    core_client: httpx.AsyncClient,
    page: int,
    page_size: int,
    authorization: str,
    status: ReportStatus | None,
    category: ReportCategory | None,
    assignee: str | None,
    building_id: str | None,
) -> tuple[list[dict[str, Any]], int]:
    params = _report_query_params(
        page,
        page_size,
        status,
        category,
        assignee,
        building_id,
    )
    try:
        upstream = await core_client.get(
            "/api/reports",
            params=params,
            headers={"Authorization": authorization},
        )
    except httpx.RequestError as error:
        raise HTTPException(
            status_code=502,
            detail="Core API is unavailable.",
        ) from error

    _raise_for_core_status(upstream)
    try:
        return _core_payload_items(upstream.json())
    except ValueError as error:
        raise HTTPException(
            status_code=502,
            detail=INVALID_CORE_RESPONSE_DETAIL,
        ) from error


async def _fetch_reports(
    core_client: httpx.AsyncClient,
    page_size: int,
    authorization: str,
    status: ReportStatus | None,
    category: ReportCategory | None,
    assignee: str | None,
    building_id: str | None,
) -> list[dict[str, Any]]:
    reports: list[dict[str, Any]] = []
    page = 1

    while True:
        items, total = await _fetch_report_page(
            core_client,
            page,
            page_size,
            authorization,
            status,
            category,
            assignee,
            building_id,
        )
        reports.extend(items)
        if len(reports) >= total:
            return reports[:total]
        if not items:
            raise HTTPException(
                status_code=502,
                detail="Core API returned incomplete pagination data.",
            )
        page += 1


def _spreadsheet_safe(value: Any) -> str:
    text = "" if value is None else str(value)
    if text.lstrip().startswith(SPREADSHEET_FORMULA_PREFIXES):
        return f"'{text}"
    return text


def _report_csv(reports: list[dict[str, Any]]) -> str:
    output = io.StringIO(newline="")
    writer = csv.DictWriter(output, fieldnames=CSV_FIELDS)
    writer.writeheader()

    for report in reports:
        required_fields = CSV_FIELDS[:-1]
        if any(
            not isinstance(report.get(field), str)
            for field in required_fields
        ):
            raise HTTPException(status_code=502, detail=INVALID_REPORT_DETAIL)

        place = report.get("place")
        if place is not None and not isinstance(place, str):
            raise HTTPException(status_code=502, detail=INVALID_REPORT_DETAIL)

        row = {
            "reportId": report.get("reportId"),
            "category": report.get("category"),
            "description": report.get("description"),
            "status": report.get("status"),
            "createdAt": report.get("createdAt"),
            "place": place,
        }
        writer.writerow({key: _spreadsheet_safe(value) for key, value in row.items()})

    return output.getvalue()


@app.get("/health")
async def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get(
    "/api/reports/export",
    responses={
        "4XX": {"description": "Project error envelope: error.code/message/details."},
        400: {"description": "Invalid request filters."},
        401: {"description": "Bearer access token is missing or invalid."},
        502: {"description": "Core API is unavailable or returned an invalid response."},
    },
)
async def export_reports(
    core_client: Annotated[httpx.AsyncClient, Depends(get_core_client)],
    settings: Annotated[Settings, Depends(get_settings)],
    status: Annotated[
        ReportStatus | None,
        Query(description="Rapor durumu filtresi."),
    ] = None,
    category: Annotated[
        ReportCategory | None,
        Query(description="Rapor kategorisi filtresi."),
    ] = None,
    assignee: Annotated[
        str | None,
        Query(description="Atanan görevliye göre rapor filtresi."),
    ] = None,
    building_id: Annotated[
        str | None,
        Query(
            alias="buildingId",
            description="Bina kimliğine göre rapor filtresi.",
        ),
    ] = None,
    authorization: Annotated[str | None, Header()] = None,
) -> Response:
    token = _require_bearer_token(authorization)
    reports = await _fetch_reports(
        core_client,
        settings.core_api_page_size,
        token,
        status,
        category,
        assignee,
        building_id,
    )
    return Response(
        content=_report_csv(reports),
        media_type="text/csv",
        headers={
            "Content-Disposition": (
                f'attachment; filename="{settings.report_export_filename}"'
            )
        },
    )
