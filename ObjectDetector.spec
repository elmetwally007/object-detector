# PyInstaller build recipe. Build with:  pyinstaller --noconfirm ObjectDetector.spec
import sys

from PyInstaller.utils.hooks import collect_dynamic_libs

# Only the small bundled models go inside the app. The big optional ones (365-object Medium,
# and the 80-object Tiny, Medium, Large, X-Large) are copied to %APPDATA%\ObjectDetector\models by install.ps1 instead,
# so the build stays small and fast.
M = "object_detector/models"
datas = [("assets", "assets")] + [
    (f"{M}/{name}", M) for name in
    ("dfine_s_obj365.onnx", "objects365_labels.txt", "yolox_nano.onnx", "yolox_s.onnx",
     "efficientnet_b0.onnx", "imagenet_labels.txt", "NOTICE.md")
]

a = Analysis(
    ["run.py"],
    pathex=["."],
    datas=datas,
    # ONNX Runtime's DLLs, including DirectML.dll for the GPU on Windows.
    binaries=collect_dynamic_libs("onnxruntime"),
    # QtMultimedia is NOT excluded: the app uses it to list and open cameras.
    excludes=["tkinter", "matplotlib", "torch", "torchvision", "timm", "PySide6.QtWebEngineCore", "PySide6.QtWebEngineWidgets",
              "PySide6.Qt3DCore", "PySide6.QtQuick", "PySide6.QtQml", "PySide6.QtCharts",
              "PySide6.QtDataVisualization", "PySide6.QtPdf", "PySide6.QtBluetooth"],
)
pyz = PYZ(a.pure)
exe = EXE(
    pyz, a.scripts, [],
    exclude_binaries=True,
    name="Object Detector",
    icon="assets/icon.ico" if sys.platform == "win32" else None,
    console=False,
)
coll = COLLECT(exe, a.binaries, a.datas, name="Object Detector")
