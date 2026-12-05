<p align="center"><img src="assets/icon.png" width="96" alt="Object Detector icon"></p>

<h1 align="center">Object Detector</h1>

<p align="center">
A free, open-source desktop app that detects people, cars, phones and 77 other everyday objects
from your webcam, and shows how confident it is about each one.<br>
<b>Runs 100% offline. No account, no API keys, and your camera feed never leaves your computer.</b>
</p>

![Object Detector finding people and cars](docs/screenshots/app-light.png)

<p align="center"><i>Light and dark themes. It follows your system setting, or pick one from the ☀ / 🌙 button.</i></p>

## Features

**1. Live webcam detection.** Press **Start camera** and it finds objects in real time:
- a colored box around every object, labelled with its name and confidence (for example *person 84%*)
- **365 everyday object types** (Objects365): people, cars, phones, **headphones, earphones,
  glasses, microphones**, pens, keyboards, mice, cups, bottles, watches, hats, shoes, traffic
  cones, tripods and many more
- **uses your graphics card** on Windows (NVIDIA, AMD or Intel, through DirectML) for a much
  higher frame rate, and runs on an ordinary laptop CPU when there isn't one
- lists your real cameras by name (built-in, USB, virtual). Pick one and it switches right away,
  even while running. Plugged in a new one? It appears automatically, or press ⟳
- pause, and save a snapshot as PNG or JPG

**2. Confidence you can see and control.**
- every box shows its confidence as a percentage
- the **What it sees** panel lists each object type, how many there are, and the best confidence
- a **Min confidence** slider hides weak guesses (default 35%)
- the frame rate is shown in the status bar

**3. Show only what you care about.** Tick *Show all object types*, or untick it and choose
objects from a searchable list. One click on **People, cars, phones** sets the most common filter.

**4. Images and video files too.** Use **Open image or video…** to run the same detection on a
photo (JPG, PNG, …) or a video (MP4, AVI, MOV, …). You can also drag a file onto the app's
shortcut, or pass it on the command line.

**5. "What is this?" for everything else.** For anything the detector doesn't know (a stapler,
a guitar pick…), press **Select an object to identify**
and drag a box around it. A second model that knows about 1,000 everyday things names it, with
its confidence and two other guesses. Like everything else, it runs on your computer.

**6. Pick speed or accuracy.** Two 365-object models (*Small*, the default, and *Medium*) and six
faster 80-object models, from *Nano* to *X-Large*.

![Dark theme](docs/screenshots/app-dark.png)

Your camera, model, confidence and object choices are remembered for next time.

## Install (Windows)

**Easiest:** download `ObjectDetector-Setup-x.y.z.exe` from the
[Releases](../../releases) page, run it, and tick *Create a desktop icon*.

**From source:** clone or download this repository, then double-click `install.bat`. It finds
Python 3.10 to 3.13 (or installs it with winget), builds the app, and adds Desktop and Start Menu
shortcuts. Run `uninstall.bat` to remove it. After installing once, `run_from_source.bat` starts
the app without rebuilding.

**macOS / Linux (from source):**

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python run.py
```

macOS asks for camera permission the first time. If you said no, allow your terminal (or the app)
in System Settings → Privacy & Security → Camera. On Linux, your user needs access to
`/dev/video0` (usually by being in the `video` group).

Internet is only needed once, to install the libraries. After that everything runs offline.

### Optional: the bigger models

While you are online, run:

```bash
python -m object_detector.download          # Tiny, Medium, Large and X-Large (about 730 MB), checks SHA-256
python -m object_detector.download m        # or just one
```

Run it **before** `install.bat`, which copies them to `%APPDATA%\ObjectDetector\models` for the
app (they're kept out of the .exe so the build stays small). Or use
`python -m object_detector.download --user`, which saves them straight to your user
folder (`%APPDATA%\ObjectDetector\models` on Windows). You can also copy the `.onnx` files there by
hand on a computer that is never online.

**365 object types** ([D-FINE](https://github.com/Peterande/D-FINE) trained on Objects365, Apache 2.0):

| Model | Size | Speed (4-core CPU) | Included |
| --- | --- | --- | --- |
| **365 objects, Small (default)** | 42 MB | about 160-250 ms per frame | yes |
| 365 objects, Medium | 79 MB | about 300-360 ms per frame | yes, in the repo |

These aren't on any download server: they were converted to ONNX for this app and live in the
repository. `install.bat` copies the Medium one to your user folder.

**80 object types** ([YOLOX](https://github.com/Megvii-BaseDetection/YOLOX) trained on COCO, faster):

| Model | Size | Speed (4-core CPU) | Accuracy (COCO mAP) | Included |
| --- | --- | --- | --- | --- |
| Nano | 3.6 MB | about 12 ms per frame | 25.8 | yes |
| Tiny | 20 MB | about 30 ms per frame | 32.8 | download |
| Small | 36 MB | about 70 ms per frame | 40.5 | yes |
| Medium | 101 MB | about 175 ms per frame | 46.9 | download |
| Large | 217 MB | about 375 ms per frame | 49.7 | download |
| X-Large | 396 MB | about 620 ms per frame | 51.1 | download |

Times are for the model alone. Your numbers will depend on your computer. The 80-object models
only know COCO's list, so things outside it get forced into the closest type: a headset
microphone can come out as "toothbrush", a headset as "hair drier", and anything held near the
ear as "cell phone". The 365-object models know headphones, earphones, microphones and glasses,
which avoids most of those mix-ups.

### Running on the GPU

On Windows, `install.bat` installs the DirectML build of ONNX Runtime, which runs the models on
any DirectX 12 graphics card: NVIDIA, AMD or Intel, including the graphics built into most
laptops. Nothing else (no CUDA, no drivers beyond your normal ones) is needed. At the end of the
install it prints whether GPU acceleration is available.

In the app, **Detection → Run on** chooses *GPU if available* (default) or *CPU only*. The line
under the model shows where it is actually running, for example *Loaded dfine_s_obj365.onnx on
GPU (DirectML)*. If the graphics card can't run a model, the app quietly switches to the CPU
instead of stopping. GPU speed depends on the card; the times in the tables above are for the CPU.
DirectML needs Python 3.11 or newer; with Python 3.10 the app runs on the CPU.

### Command line

There is also a command-line version with no window, handy for scripts and servers:

```bash
python -m object_detector.cli --source photo.jpg --save result.jpg --no-window
python -m object_detector.cli --source street.mp4 --save annotated.mp4 --classes person,car --no-window
python -m object_detector.cli --camera 0 --no-window      # print what the webcam sees
python -m object_detector.cli --list-classes
```

Options include `--model s|nano|tiny|m|path.onnx`, `--conf 0.5`, `--iou 0.45`, `--device auto|gpu|cpu` and `--threads N`.
Friendly names work in `--classes`: `phone`, `people`, `tv`, `sofa` and `table` are understood.

## How it works

Everything is plain Python running on your machine:

| Part | File |
| --- | --- |
| Model loading, image preparation, decoding the model output, removing duplicate boxes | `object_detector/detector.py` |
| Choosing the GPU or CPU, with automatic fallback | `object_detector/runtime.py` |
| Object names (80 COCO, 365 Objects365) and friendly aliases | `object_detector/labels.py`, `object_detector/models/objects365_labels.txt` |
| Which models exist, where they are stored | `object_detector/models.py` |
| One-time download of the optional models (with checksum check) | `object_detector/download.py` |
| Drawing boxes, labels and confidence | `object_detector/draw.py` |
| "What is this?": 1,000-object classifier | `object_detector/identify.py` |
| Finding cameras by name and reading frames (Qt Multimedia, OpenCV fallback) | `object_detector/cameras.py` |
| Desktop window (PySide6 / Qt) and detection thread | `object_detector/app.py` |
| Command-line version | `object_detector/cli.py` |
| Models (D-FINE Objects365, YOLOX and the EfficientNet-B0 classifier, ONNX format) | `object_detector/models/` |

Each frame is resized to the model's input size, then [ONNX Runtime](https://onnxruntime.ai/)
runs the detector on the GPU (DirectML on Windows) or the CPU. The 365-object D-FINE model is a transformer that proposes 300
candidate boxes and scores each one against all 365 types; the 80-object YOLOX models score a
grid of positions. Boxes below the minimum confidence are dropped, and overlapping boxes for the
same object are merged. OpenCV reads the camera and draws the boxes.

**Limits:** a detector can only name the types it was trained on (365 or 80), so anything else is
missed or labelled as the closest type. Use *What is this?* for those. The offline classifier knows about
1,000 things but is less reliable on small, blurry or cluttered selections, so it shows its
confidence and two alternatives. Drawing a tight box around a large, well-lit object works best.
Small, far-away or partly hidden objects are found less reliably, especially with Nano. Objects
that look alike can be mixed up (a mouse held in a hand can look like a phone). If that happens,
try the Medium model, bring the object closer, improve the lighting, or raise the minimum confidence.
Confidence is the model's own estimate, not a guarantee.

## Troubleshooting

- **The camera list is empty or a camera is missing:** close other apps that use the camera
  (Zoom, Teams, a browser tab), plug it in, and press ⟳.
- **Black picture or "Could not open":** the app tries a second way to open the camera
  automatically. If it still fails, check the camera privacy settings (Windows: Settings →
  Privacy & security → Camera → *Let desktop apps access your camera*).
- **It says it runs on the CPU although I have a graphics card:** update your graphics driver
  and run `install.bat` again. You can also pick *CPU only* if the GPU gives odd results.

## Build the Windows installer yourself

```powershell
pip install -r requirements-dev.txt
pyinstaller --noconfirm ObjectDetector.spec          # -> dist\Object Detector\
iscc /DAppVersion=1.0.0 packaging\installer.iss      # -> Output\ObjectDetector-Setup-1.0.0.exe (needs Inno Setup)
```

Or push a tag like `v1.0.0`. The **Release** GitHub Action builds the installer and a portable
zip, then attaches them to a GitHub release.

## Contributing

Pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE). The YOLOX model files are © Megvii and the EfficientNet-B0 classifier comes from
[timm](https://github.com/huggingface/pytorch-image-models), both Apache 2.0; see
[object_detector/models/NOTICE.md](object_detector/models/NOTICE.md).
The screenshots use a frame from OpenCV's `vtest.avi` sample video.
