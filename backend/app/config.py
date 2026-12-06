import os
from pathlib import Path

PLASTIC_CLASS_NAMES = ("HDPE", "PET", "PP", "PS")
NON_PLASTIC_CLASS_NAME = "NON_PLASTIC"
OPEN_SET_CLASS_NAMES = (*PLASTIC_CLASS_NAMES, NON_PLASTIC_CLASS_NAME)
CLASS_NAMES = PLASTIC_CLASS_NAMES
CLASS_TO_INDEX = {class_name: index for index, class_name in enumerate(CLASS_NAMES)}
OPEN_SET_CLASS_TO_INDEX = {
    class_name: index for index, class_name in enumerate(OPEN_SET_CLASS_NAMES)
}

PROJECT_ROOT = Path(__file__).resolve().parents[2]
MODEL_DIRECTORY = PROJECT_ROOT / "ml" / "models"
MODEL_ARTIFACT_NAME = os.environ.get(
    "RESNET50_MODEL_ARTIFACT",
    "resnet50_open_set",
)
if MODEL_ARTIFACT_NAME not in {"resnet50", "resnet50_open_set"}:
    raise ValueError(
        "RESNET50_MODEL_ARTIFACT must be 'resnet50' or 'resnet50_open_set'."
    )
CHECKPOINT_PATH = MODEL_DIRECTORY / f"{MODEL_ARTIFACT_NAME}_best.pth"
CLASS_MAPPING_PATH = MODEL_DIRECTORY / f"{MODEL_ARTIFACT_NAME}_classes.json"

CONFIDENCE_THRESHOLD = 0.55
TOP_TWO_MARGIN_THRESHOLD = 0.15
MAX_UPLOAD_BYTES = 10 * 1024 * 1024
MAX_IMAGE_PIXELS = 40_000_000
