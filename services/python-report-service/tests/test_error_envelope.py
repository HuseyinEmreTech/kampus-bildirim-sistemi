import pytest
from fastapi.testclient import TestClient

from app.main import app, get_core_client
from app.settings import Settings, get_settings


@pytest.fixture(autouse=True)
def settings_override():
    app.dependency_overrides[get_settings] = lambda: Settings(
        core_api_base_url='http://core.test', core_api_timeout_seconds=2,
        core_api_page_size=50, service_host='127.0.0.1', service_port=8001,
        service_healthcheck_host='localhost', service_healthcheck_timeout_seconds=2,
        report_export_filename='export.csv',
    )
    yield
    app.dependency_overrides.clear()


@pytest.mark.parametrize('query', [{'status': 'Unknown'}, {'category': 'Unknown'}])
def test_invalid_filter_returns_project_validation_error(query):
    with TestClient(app) as client:
        response = client.get('/api/reports/export', params=query,
                              headers={'Authorization': 'Bearer fake-token'})
    assert response.status_code == 400
    error = response.json()['error']
    assert error['code'] == 'VALIDATION_ERROR'
    assert isinstance(error['message'], str)
    assert isinstance(error['details'], str)
    assert 'Unknown' not in error['details']


def test_missing_bearer_returns_project_error():
    with TestClient(app) as client:
        response = client.get('/api/reports/export')
    assert response.status_code == 401
    assert response.json()['error']['code'] == 'UNAUTHORIZED'


def test_missing_route_returns_project_error():
    with TestClient(app) as client:
        response = client.get('/missing')
    assert response.status_code == 404
    assert response.json()['error']['code'] == 'NOT_FOUND'


def test_openapi_documents_400_instead_of_default_422():
    with TestClient(app) as client:
        schema = client.get('/openapi.json').json()
    responses = schema['paths']['/api/reports/export']['get']['responses']
    assert '400' in responses
    assert '422' not in responses


def test_internal_error_does_not_leak_exception():
    def broken_client():
        raise RuntimeError('private-test-diagnostic')
    app.dependency_overrides[get_core_client] = broken_client
    with TestClient(app, raise_server_exceptions=False) as client:
        response = client.get('/api/reports/export',
                              headers={'Authorization': 'Bearer fake-token'})
    assert response.status_code == 500
    assert response.json()['error']['code'] == 'INTERNAL_ERROR'
    assert 'private-test-diagnostic' not in response.text
