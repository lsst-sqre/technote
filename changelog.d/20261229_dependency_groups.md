### Other changes

- The `dev` extra is removed from the package's metadata, so `pip install technote[dev]` no longer installs the test tools. Technote's development dependencies are now dependency groups in `pyproject.toml` that are pinned in `uv.lock`; set up a development environment with `make init`, as the development guide describes.
