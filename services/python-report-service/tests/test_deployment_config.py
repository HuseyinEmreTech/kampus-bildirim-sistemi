import json
import os
import subprocess
from pathlib import Path

import pytest


REPOSITORY_ROOT = Path(__file__).resolve().parents[3]


@pytest.fixture(scope="module")
def production_compose_config():
    environment = {
        **os.environ,
        "POSTGRES_PASSWORD": "compose-test-password",
        "APP_DB_PASSWORD": "compose-test-app-password",
        "JWT_ACCESS_SECRET": "compose-test-access-secret-0123456789",
        "JWT_REFRESH_SECRET": "compose-test-refresh-secret-0123456789",
        "CAMPUS_SW_LAT": "36.5840",
        "CAMPUS_SW_LNG": "36.1715",
        "CAMPUS_NE_LAT": "36.5900",
        "CAMPUS_NE_LNG": "36.1770",
    }
    result = subprocess.run(
        [
            "docker",
            "compose",
            "-f",
            str(REPOSITORY_ROOT / "compose.prod.yaml"),
            "--profile",
            "https",
            "--profile",
            "servisler",
            "config",
            "--format",
            "json",
        ],
        cwd=REPOSITORY_ROOT,
        env=environment,
        capture_output=True,
        check=False,
        text=True,
    )

    assert result.returncode == 0, result.stderr
    return json.loads(result.stdout)


def test_caddy_routes_report_export_to_python_service():
    caddyfile = (REPOSITORY_ROOT / "Caddyfile").read_text(encoding="utf-8")

    assert "handle /api/reports/export*" in caddyfile
    assert "reverse_proxy python-report-service:8001" in caddyfile


def test_python_report_service_port_is_not_published_externally(
    production_compose_config,
):
    ports = production_compose_config["services"]["python-report-service"].get(
        "ports", []
    )

    assert all(
        port.get("host_ip") in {"127.0.0.1", "::1"}
        for port in ports
    )


def test_server_and_caddy_have_distinct_static_addresses(
    production_compose_config,
):
    server_network = (
        production_compose_config["services"]["server"]["networks"].get("default")
        or {}
    )
    caddy_network = (
        production_compose_config["services"]["caddy"]["networks"].get("default")
        or {}
    )
    server_address = server_network.get("ipv4_address")
    caddy_address = caddy_network.get("ipv4_address")

    assert server_address is not None
    assert caddy_address is not None
    assert server_address != caddy_address


def test_database_uses_a_private_network_unshared_with_python(
    production_compose_config,
):
    networks = production_compose_config["networks"]
    database_networks = set(production_compose_config["services"]["db"]["networks"])
    python_networks = set(
        production_compose_config["services"]["python-report-service"]["networks"]
    )
    server_networks = set(production_compose_config["services"]["server"]["networks"])

    assert networks.get("database", {}).get("internal") is True
    assert database_networks == {"database"}
    assert "database" not in python_networks
    assert {"default", "database"}.issubset(server_networks)
