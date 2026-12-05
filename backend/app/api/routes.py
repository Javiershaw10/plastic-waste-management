from typing import Annotated

from fastapi import APIRouter, File, HTTPException, Request, UploadFile
from starlette.concurrency import run_in_threadpool

from app.config import (
    CONFIDENCE_THRESHOLD,
    MAX_UPLOAD_BYTES,
    NON_PLASTIC_CLASS_NAME,
    TOP_TWO_MARGIN_THRESHOLD,
)
from app.schemas import HealthResponse, PredictionResponse
from app.services.image_validation import InvalidImageError, decode_image
from app.services.predictor import PredictorProtocol

router = APIRouter()


@router.get("/health", response_model=HealthResponse)
async def health(request: Request) -> HealthResponse:
    return HealthResponse(
        status="ok",
        model="resnet50",
        model_loaded=hasattr(request.app.state, "predictor"),
    )


@router.post("/predict", response_model=PredictionResponse)
async def predict(
    request: Request,
    file: Annotated[
        UploadFile, File(description="Gambar plastik yang akan diprediksi")
    ],
) -> PredictionResponse:
    try:
        image_bytes = await file.read(MAX_UPLOAD_BYTES + 1)
    finally:
        await file.close()

    if len(image_bytes) > MAX_UPLOAD_BYTES:
        raise HTTPException(
            status_code=413,
            detail=f"Ukuran gambar melebihi batas {MAX_UPLOAD_BYTES // (1024 * 1024)} MB.",
        )

    try:
        image = decode_image(image_bytes)
    except InvalidImageError as error:
        raise HTTPException(status_code=400, detail=str(error)) from error

    predictor: PredictorProtocol = request.app.state.predictor
    probabilities = await run_in_threadpool(predictor.predict, image)
    ranked = sorted(probabilities.items(), key=lambda item: item[1], reverse=True)
    predicted_class, confidence = ranked[0]
    margin = confidence - ranked[1][1]
    confident = (
        confidence >= CONFIDENCE_THRESHOLD and margin >= TOP_TWO_MARGIN_THRESHOLD
    )
    if not confident:
        status = "unknown"
        predicted_plastic_class = None
        message = (
            "Objek belum dapat dikenali. Coba foto ulang dengan cahaya cukup, "
            "satu objek, dan kamera tidak bergerak."
        )
    elif predicted_class == NON_PLASTIC_CLASS_NAME:
        status = "non_plastic"
        predicted_plastic_class = None
        message = "Objek ini tidak dikenali sebagai salah satu jenis plastik."
    else:
        status = "recognized"
        predicted_plastic_class = predicted_class
        message = "Jenis plastik berhasil diprediksi."

    return PredictionResponse(
        status=status,
        predicted_class=predicted_plastic_class,
        confidence=confidence,
        margin=margin,
        class_probabilities=probabilities,
        message=message,
    )
