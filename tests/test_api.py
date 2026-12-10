"""FastAPI integration tests for scBridge-FM Web Workbench endpoints."""

from __future__ import annotations

from fastapi.testclient import TestClient

from app.server import app

client = TestClient(app)


def test_index_and_status_endpoints() -> None:
    r_idx = client.get("/")
    assert r_idx.status_code == 200
    assert "scBridge-FM" in r_idx.text

    r_st = client.get("/api/status")
    assert r_st.status_code == 200
    data = r_st.json()
    assert "hardware" in data
    assert data["hardware"]["device"] in {"cuda", "mps", "cpu"}
    assert "datasets" in data


def test_summary_and_offline_gptcelltype_endpoint() -> None:
    r_sum = client.get("/api/summary")
    assert r_sum.status_code == 200
    body = r_sum.json()
    assert "summary" in body
    assert "figures" in body

    r_gpt = client.post(
        "/api/gptcelltype",
        json={"genes": ["GHRL", "MBOAT4", "PHGR1", "ACSL1"], "tissue": "Human Pancreas", "model": "offline"},
    )
    assert r_gpt.status_code == 200
    res = r_gpt.json()
    assert "predicted_cell_type" in res
