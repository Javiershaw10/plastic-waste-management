from pathlib import Path

CLASS_NAMES = ("HDPE", "PET", "PP", "PS")
CLASS_TO_INDEX = {class_name: index for index, class_name in enumerate(CLASS_NAMES)}

PROJECT_ROOT = Path(__file__).resolve().parents[2]
MODEL_DIRECTORY = PROJECT_ROOT / "ml" / "models"
CHECKPOINT_PATH = MODEL_DIRECTORY / "resnet50_best.pth"
CLASS_MAPPING_PATH = MODEL_DIRECTORY / "resnet50_classes.json"

CONFIDENCE_THRESHOLD = 0.55
TOP_TWO_MARGIN_THRESHOLD = 0.15
MAX_UPLOAD_BYTES = 10 * 1024 * 1024
MAX_IMAGE_PIXELS = 40_000_000
