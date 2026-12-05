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
        response = client.get("/health")

    assert response.status_code == 200
    assert response.json() == {
        "status": "ok",
        "model": "resnet50",
        "model_loaded": True,
    }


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
