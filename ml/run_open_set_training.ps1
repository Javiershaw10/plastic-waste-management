$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$pythonCommand = Get-Command python -ErrorAction Stop
$python = $pythonCommand.Source
Set-Location $projectRoot

$mlSource = Join-Path $projectRoot "ml\src"
if ([string]::IsNullOrWhiteSpace($env:PYTHONPATH)) {
    $env:PYTHONPATH = $mlSource
} else {
    $env:PYTHONPATH = "$mlSource;$env:PYTHONPATH"
}

$cudaAvailable = & $python -c "import torch; print(torch.cuda.is_available())"
if ($LASTEXITCODE -ne 0) {
    throw "Tidak dapat memeriksa instalasi PyTorch pada interpreter: $python"
}
if ($cudaAvailable.Trim() -ne "True") {
    throw "CUDA tidak tersedia. Instal PyTorch/torchvision yang mendukung GPU ini, lalu coba lagi."
}

$classNames = @("HDPE", "PET", "PP", "PS", "NON_PLASTIC")
foreach ($split in @("train", "val", "test")) {
    foreach ($className in $classNames) {
        $classDirectory = Join-Path $projectRoot "dataset\$split\$className"
        if (-not (Test-Path -LiteralPath $classDirectory -PathType Container)) {
            throw "Folder dataset tidak ditemukan: $classDirectory"
        }
        $imageCount = (
            Get-ChildItem -LiteralPath $classDirectory -File -Recurse |
                Measure-Object
        ).Count
        if ($imageCount -eq 0) {
            throw "Folder dataset tidak memiliki file: $classDirectory"
        }
    }
}

$openSetCheckpoint = Join-Path $projectRoot "ml\models\resnet50_open_set_best.pth"
$openSetMapping = Join-Path $projectRoot "ml\models\resnet50_open_set_classes.json"
if ((Test-Path -LiteralPath $openSetCheckpoint) -or
    (Test-Path -LiteralPath $openSetMapping)) {
    throw "Open-set checkpoint files already exist. Back them up or remove them deliberately before retraining."
}

& $python -m plastic_waste_ml.verify_dataloader --include-non-plastic
if ($LASTEXITCODE -ne 0) {
    throw "Validasi dataset gagal; training dibatalkan."
}

& $python -m plastic_waste_ml.train --model resnet50 --include-non-plastic --epochs 10
if ($LASTEXITCODE -ne 0) {
    throw "Training gagal."
}

& $python -m plastic_waste_ml.evaluate --model resnet50 --include-non-plastic
if ($LASTEXITCODE -ne 0) {
    throw "Evaluasi test gagal."
}

Write-Output "Training dan evaluasi selesai. Periksa ml\reports\open_set sebelum mengaktifkan model."
