from fastapi.testclient import TestClient

import pytest

from app.main import app

client = TestClient(app)


def test_health():
    resp = client.get("/health")
    assert resp.status_code == 200
    assert resp.json() == {"status": "ok"}


def test_lookup_returns_matching_user():
    resp = client.get("/users", params={"name": "alice"})
    assert resp.status_code == 200
    assert [u["name"] for u in resp.json()] == ["alice"]


# Security regression test for the planted SQL injection.
# strict=True means this must FAIL today (the app is vulnerable). Once the fix
# PR parameterizes the query, the test passes, strict xfail turns that into a
# failure, and the fix PR removes this marker. The test then guards the fix.
@pytest.mark.xfail(strict=True, reason="Planted SQL injection; remove this marker in the fix PR")
def test_injection_payload_returns_no_users():
    resp = client.get("/users", params={"name": "' OR '1'='1"})
    assert resp.status_code == 200
    assert resp.json() == []
