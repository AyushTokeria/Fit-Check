# Anny tooling (not shipped in the app)

Anny is NAVER LABS Europe's open human body model (PyTorch). The app cannot run
PyTorch, so the plan is to convert Anny to a compact file on a Mac and shape,
skin and animate it in Swift. Read [docs/ANNY.md](../../docs/ANNY.md) first for
the licence rules and the findings.

## Set up (once)

```sh
cd tools/anny
python3 -m venv .venv            # Python 3.10 or newer
.venv/bin/pip install anny==0.6.1
ANNY_CACHE_DIR=.cache .venv/bin/python inspect_model.py
```

The first run takes about half a minute while Anny builds its cache.

## Rules

- Use only the default `anny` topology and rig. Never pass `topology="smplx"`,
  `smpl` or `soma`, and never install the `smpl` extra: the SMPL-X files are
  non-commercial only and Anny can download them when asked.
- `.venv/` and `.cache/` are ignored by git.
