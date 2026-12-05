from collections.abc import Mapping
from io import BytesIO

import pytest
from fastapi.testclient import TestClient
from PIL import Image

from app.config import MAX_UPLOAD_BYTES
from app.main import create_app


class StubPredictor:
    def __init__(self, probabilities: Mapping[str, float]) -> None:
        self._probabilities = probabilities

    def predict(self, image: Image.Image) -> dict[str, float]:
        assert image.mode == "RGB"
        return dict(self._probabilities)


def _client(probabilities: Mapping[str, float]) -> TestClient:
    return TestClient(create_app(lambda: StubPredictor(probabilities)))


def _png_bytes() -> bytes:
    image = Image.new("RGB", (32, 24), color=(30, 120, 60))
    data = BytesIO()
    image.save(data, format="PNG")
    return data.getvalue()


def test_health_reports_loaded_model() -> None:
    with _client({"HDPE": 0.7, "PET": 0.2, "PP": 0.06, "PS": 0.04}) as client:
        response = client.get(
            "/health",
            headers={"Origin": "http://localhost:5000"},
        )

    assert response.status_code == 200
    assert response.headers["access-control-allow-origin"] == "http://localhost:5000"
    assert response.json() == {
        "status": "ok",
        "model": "resnet50",
        "model_loaded": True,
    }


def test_local_web_origin_can_preflight_multipart_prediction() -> None:
    with _client({"HDPE": 0.7, "PET": 0.2, "PP": 0.06, "PS": 0.04}) as client:
        response = client.options(
            "/predict",
            headers={
                "Origin": "http://127.0.0.1:8765",
                "Access-Control-Request-Method": "POST",
                "Access-Control-Request-Headers": "content-type",
            },
        )

    assert response.status_code == 200
    assert response.headers["access-control-allow-origin"] == "http://127.0.0.1:8765"
    assert "POST" in response.headers["access-control-allow-methods"]


def test_predict_returns_class_when_confidence_and_margin_pass_thresholds() -> None:
    probabilities = {"HDPE": 0.7, "PET": 0.2, "PP": 0.06, "PS": 0.04}
    with _client(probabilities) as client:
        response = client.post(
            "/predict",
            files={"file": ("sample.png", _png_bytes(), "image/png")},
        )

    assert response.status_code == 200
    assert response.json()["status"] == "recognized"
    assert response.json()["predicted_class"] == "HDPE"
    assert response.json()["confidence"] == pytest.approx(0.7)
    assert response.json()["margin"] == pytest.approx(0.5)
    assert response.json()["class_probabilities"] == probabilities


def test_predict_returns_non_plastic_when_open_set_model_is_confident() -> None:
    probabilities = {
        "HDPE": 0.10,
        "PET": 0.08,
        "PP": 0.06,
        "PS": 0.04,
        "NON_PLASTIC": 0.72,
    }
    with _client(probabilities) as client:
        response = client.post(
            "/predict",
            files={"file": ("sample.png", _png_bytes(), "image/png")},
        )

    assert response.status_code == 200
    assert response.json()["status"] == "non_plastic"
    assert response.json()["predicted_class"] is None
    assert response.json()["confidence"] == pytest.approx(0.72)
    assert response.json()["margin"] == pytest.approx(0.62)
    assert response.json()["class_probabilities"] == probabilities


@pytest.mark.parametrize(
    "probabilities",
    [
        {"HDPE": 0.54, "PET": 0.20, "PP": 0.16, "PS": 0.10},
        {"HDPE": 0.56, "PET": 0.42, "PP": 0.01, "PS": 0.01},
    ],
)
def test_predict_returns_unknown_for_uncertain_scores(
    probabilities: Mapping[str, float],
) -> None:
    with _client(probabilities) as client:
        response = client.post(
            "/predict",
            files={"file": ("sample.png", _png_bytes(), "image/png")},
        )

    assert response.status_code == 200
    assert response.json()["status"] == "unknown"
    assert response.json()["predicted_class"] is None


@pytest.mark.parametrize(
    ("content", "expected_status"),
    [
        (b"", 400),
        (b"not an image", 400),
        (b"x" * (MAX_UPLOAD_BYTES + 1), 413),
    ],
)
def test_predict_rejects_empty_invalid_and_oversized_files(
    content: bytes,
    expected_status: int,
) -> None:
    with _client({"HDPE": 0.7, "PET": 0.2, "PP": 0.06, "PS": 0.04}) as client:
        response = client.post(
            "/predict",
            files={"file": ("sample.bin", content, "application/octet-stream")},
        )

    assert response.status_code == expected_status
