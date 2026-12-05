from typing import Literal

from pydantic import BaseModel, Field

PlasticClass = Literal["HDPE", "PET", "PP", "PS"]
PredictionClass = Literal["HDPE", "PET", "PP", "PS", "NON_PLASTIC"]
PredictionStatus = Literal["recognized", "unknown", "non_plastic"]


class PredictionResponse(BaseModel):
    status: PredictionStatus
    predicted_class: PlasticClass | None
    confidence: float = Field(ge=0, le=1)
    margin: float = Field(ge=0, le=1)
    class_probabilities: dict[PredictionClass, float]
    message: str
