# Contributing

Thanks for helping! Good first contributions:

- **Better drawing and display** in `object_detector/draw.py` (label styles, colors, a
  per-object counter, a heatmap mode).
- **New features in the window** in `object_detector/app.py`: recording annotated video,
  alerts when a chosen object appears, zones that count objects crossing a line.
- **Friendly names** for objects in `object_detector/labels.py` (`ALIASES`), including names
  in other languages.
- **Other models**: any YOLOX or D-FINE model exported to ONNX works with `--model path.onnx`
  (files whose name starts with `dfine` are treated as D-FINE). Adding a
  new entry to `MODELS` in `object_detector/models.py` (file name, SHA-256, description) makes it
  appear in the app.

## Dev setup

```bash
python -m venv .venv
# Windows: .venv\Scripts\activate    macOS/Linux: source .venv/bin/activate
pip install -r requirements-dev.txt
python run.py          # start the app
python -m pytest -q    # run tests (the window tests run headless)
```

Please add a test in `tests/` for behavior changes, and keep the app fully offline:
no network calls except the optional, user-run model download in `object_detector/download.py`.
