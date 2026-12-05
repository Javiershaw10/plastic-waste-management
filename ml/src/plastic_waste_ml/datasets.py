"""Dataset loading with a fixed, case-insensitive plastic class mapping."""

from pathlib import Path

from torchvision.datasets import ImageFolder

from plastic_waste_ml.config import (
    CLASS_NAME_BY_CASEFOLD,
    CLASS_NAMES,
    CLASS_TO_INDEX,
)


class PlasticWasteImageFolder(ImageFolder):
    """ImageFolder that maps directory names to the configured class indices."""

    def find_classes(self, directory: str) -> tuple[list[str], dict[str, int]]:
        actual_names: dict[str, str] = {}
        for path in Path(directory).iterdir():
            if not path.is_dir():
                continue
            canonical_name = CLASS_NAME_BY_CASEFOLD.get(path.name.casefold())
            if canonical_name is None:
                raise ValueError(f"Unexpected class folder in {directory}: {path.name}")
            if canonical_name in actual_names:
                raise ValueError(
                    f"Multiple folder names match class {canonical_name} "
                    f"case-insensitively in {directory}"
                )
            actual_names[canonical_name] = path.name

        missing_classes = [name for name in CLASS_NAMES if name not in actual_names]
        if missing_classes:
            raise ValueError(
                f"Missing class folders in {directory}: {', '.join(missing_classes)}"
            )

        classes = [actual_names[name] for name in CLASS_NAMES]
        class_to_idx = {
            actual_names[name]: CLASS_TO_INDEX[name] for name in CLASS_NAMES
        }
        return classes, class_to_idx


def validate_class_mapping(dataset: ImageFolder, split_name: str) -> None:
    """Confirm a dataset's directory names resolve to the configured indices."""
    normalized_mapping: dict[str, int] = {}
    for folder_name, index in dataset.class_to_idx.items():
        canonical_name = CLASS_NAME_BY_CASEFOLD.get(folder_name.casefold())
        if canonical_name is None or canonical_name in normalized_mapping:
            raise ValueError(
                f"Unexpected or ambiguous class mapping in {split_name}: "
                f"{dataset.class_to_idx}"
            )
        normalized_mapping[canonical_name] = index

    if normalized_mapping != CLASS_TO_INDEX:
        raise ValueError(
            f"{split_name} class mapping {normalized_mapping} "
            f"does not match configured mapping {CLASS_TO_INDEX}"
        )
