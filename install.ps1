# Object Detector - Windows installer
# Builds the app from source, installs it for the current user and adds
# Desktop + Start Menu shortcuts. Safe to run again to update.
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$AppName = 'Object Detector'

function Step($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }

function Find-Python {
    $candidates = @(
        @('py', '-3.13'), @('py', '-3.12'), @('py', '-3.11'), @('py', '-3'),
        @('python'), @("$env:LOCALAPPDATA\Programs\Python\Python313\python.exe"),
        @("$env:LOCALAPPDATA\Programs\Python\Python312\python.exe")
    )
    foreach ($c in $candidates) {
        try {
            $exe = $c[0]; $rest = @($c | Select-Object -Skip 1)
            $out = & $exe @rest -c "import sys; print('%d.%d' % sys.version_info[:2])" 2>$null
            if ($LASTEXITCODE -eq 0 -and $out -match '^3\.(1[0-3])$') { return ,$c }
        } catch { }
    }
    return $null
}

Step 'Looking for Python 3.10 - 3.13'
$py = Find-Python
if (-not $py) {
    Write-Host 'Python not found. Installing Python 3.12 for your user with winget...'
    try {
        winget install -e --id Python.Python.3.12 --scope user --accept-package-agreements --accept-source-agreements
    } catch {
        Write-Host 'Automatic install failed. Install Python 3.12 from https://www.python.org/downloads/ (tick "Add python.exe to PATH"), then run install.bat again.' -ForegroundColor Yellow
        exit 1
    }
    $py = Find-Python
    if (-not $py) { Write-Host 'Python was installed. Close this window and run install.bat again.' -ForegroundColor Yellow; exit 1 }
}
Write-Host "Using: $($py -join ' ')"

Step 'Creating a private Python environment (.venv)'
if (-not (Test-Path '.venv\Scripts\python.exe')) {
    & $py[0] @($py | Select-Object -Skip 1) -m venv .venv
}
$vpy = Join-Path $PSScriptRoot '.venv\Scripts\python.exe'

Step 'Installing libraries (first run takes a few minutes)'
& $vpy -m pip install --upgrade pip --quiet
# The GPU build (onnxruntime-directml) replaces the CPU-only onnxruntime; both can't be installed.
& $vpy -c "import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)"
if ($LASTEXITCODE -eq 0) {
    & $vpy -m pip show onnxruntime 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) { & $vpy -m pip uninstall -y onnxruntime --quiet }
}
& $vpy -m pip install -r requirements.txt pyinstaller --quiet
if ($LASTEXITCODE -ne 0) { throw 'pip install failed' }
& $vpy -c "from object_detector.runtime import gpu_available as g; print('GPU acceleration: ' + ('available' if g() else 'not available, the app will use the CPU'))"

Step 'Checking the detection models'
if (-not (Test-Path 'object_detector\models\yolox_s.onnx')) {
    Write-Host 'The Small model is missing. Downloading it once (36 MB)...'
    & $vpy -m object_detector.download s
    if ($LASTEXITCODE -ne 0) { Write-Host 'Download failed. The app will use the Nano model instead.' -ForegroundColor Yellow }
} else { Write-Host 'Models found.' }

Step 'Copying extra models'
$userModels = Join-Path $env:APPDATA 'ObjectDetector\models'
New-Item -ItemType Directory -Force -Path $userModels | Out-Null
foreach ($m in 'dfine_m_obj365.onnx','yolox_tiny.onnx','yolox_m.onnx','yolox_l.onnx','yolox_x.onnx') {
    $src = Join-Path 'object_detector\models' $m
    $dst = Join-Path $userModels $m
    if ((Test-Path $src) -and -not ((Test-Path $dst) -and ((Get-Item $dst).Length -eq (Get-Item $src).Length))) {
        Copy-Item $src $dst -Force
        Write-Host "  $m"
    }
}

Step 'Building the app'
& $vpy -m PyInstaller --noconfirm --log-level WARN ObjectDetector.spec
if ($LASTEXITCODE -ne 0) { throw 'Build failed' }

Step 'Installing'
$dest = Join-Path $env:LOCALAPPDATA "Programs\$AppName"
Get-Process -Name $AppName -ErrorAction SilentlyContinue | Stop-Process -Force
if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
Copy-Item "dist\$AppName" $dest -Recurse
$exe = Join-Path $dest "$AppName.exe"

Step 'Creating shortcuts'
$shell = New-Object -ComObject WScript.Shell
$places = @(
    [Environment]::GetFolderPath('Desktop'),
    [Environment]::GetFolderPath('Programs')
)
foreach ($dir in $places) {
    $lnk = $shell.CreateShortcut((Join-Path $dir "$AppName.lnk"))
    $lnk.TargetPath = $exe
    $lnk.WorkingDirectory = $dest
    $lnk.IconLocation = "$exe,0"
    $lnk.Description = 'Detect people, cars, phones and other objects from your webcam, offline'
    $lnk.Save()
}

Write-Host "`nDone! '$AppName' is on your Desktop and in the Start Menu." -ForegroundColor Green
Write-Host 'It runs fully offline. No account, no cloud, nothing is uploaded.'
Start-Process $exe
