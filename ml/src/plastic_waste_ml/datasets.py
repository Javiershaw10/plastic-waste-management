"""Dataset loading with a fixed, case-insensitive plastic class mapping."""

from pathlib import Path
from typing import Any

from torchvision.datasets import ImageFolder

from plastic_waste_ml.config import (
    CLASS_NAMES,
)


class PlasticWasteImageFolder(ImageFolder):
    """ImageFolder with an explicit, stable class order."""

    def __init__(
        self,
        root: str,
        *args: Any,
        class_names: tuple[str, ...] = CLASS_NAMES,
        **kwargs: Any,
    ) -> None:
        if not class_names or len(set(class_names)) != len(class_names):
            raise ValueError("class_names must contain unique class names")
        self.class_names = tuple(class_names)
        super().__init__(root, *args, **kwargs)

    def find_classes(self, directory: str) -> tuple[list[str], dict[str, int]]:
        class_name_by_casefold = {
            class_name.casefold(): class_name for class_name in self.class_names
        }
        actual_names: dict[str, str] = {}
        for path in Path(directory).iterdir():
            if not path.is_dir():
                continue
            canonical_name = class_name_by_casefold.get(path.name.casefold())
            if canonical_name is None:
                raise ValueError(f"Unexpected class folder in {directory}: {path.name}")
            if canonical_name in actual_names:
                raise ValueError(
                    f"Multiple folder names match class {canonical_name} "
                    f"case-insensitively in {directory}"
                )
            actual_names[canonical_name] = path.name

        missing_classes = [
            name for name in self.class_names if name not in actual_names
        ]
        if missing_classes:
            raise ValueError(
                f"Missing class folders in {directory}: {', '.join(missing_classes)}"
            )

        classes = [actual_names[name] for name in self.class_names]
        class_to_idx = {
            actual_names[name]: index for index, name in enumerate(self.class_names)
        }
        return classes, class_to_idx


def validate_class_mapping(
    dataset: PlasticWasteImageFolder,
    split_name: str,
    class_names: tuple[str, ...] | None = None,
) -> None:
    """Confirm a dataset's directory names resolve to the configured indices."""
    expected_names = dataset.class_names if class_names is None else class_names
    expected_mapping = {
        class_name: index for index, class_name in enumerate(expected_names)
    }
    class_name_by_casefold = {
        class_name.casefold(): class_name for class_name in expected_names
    }
    normalized_mapping: dict[str, int] = {}
    for folder_name, index in dataset.class_to_idx.items():
        canonical_name = class_name_by_casefold.get(folder_name.casefold())
        if canonical_name is None or canonical_name in normalized_mapping:
            raise ValueError(
                f"Unexpected or ambiguous class mapping in {split_name}: "
                f"{dataset.class_to_idx}"
            )
        normalized_mapping[canonical_name] = index

    if normalized_mapping != expected_mapping:
        raise ValueError(
            f"{split_name} class mapping {normalized_mapping} "
            f"does not match configured mapping {expected_mapping}"
        )
