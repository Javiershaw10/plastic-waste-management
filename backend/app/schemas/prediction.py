from typing import Literal

from pydantic import BaseModel, Field

PlasticClass = Literal["HDPE", "PET", "PP", "PS"]


class PredictionResponse(BaseModel):
    status: Literal["recognized", "unknown"]
    predicted_class: PlasticClass | None
    confidence: float = Field(ge=0, le=1)
    margin: float = Field(ge=0, le=1)
    class_probabilities: dict[PlasticClass, float]
    message: str
