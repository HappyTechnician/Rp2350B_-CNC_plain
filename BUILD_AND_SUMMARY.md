Summary and Build Directions
==========================

Summary
-------
- Target board: RP2350B_5X (RP2350-based 3-axis CNC controller).
- Key code changes made in this workspace:
  - Added `Y2_*` pin aliases in `boards/RP2350B_5X_map.h` to support a second Y motor.
  - Enabled `Y_GANGED` in `my_machine.h` to request synchronous ganged Y motors while keeping separate limit input pins.
  - Added default `CONTROL_PORT` and several `*_PORT` macros (set to `IOPORT_UNASSIGNED`) in `boards/RP2350B_5X_map.h` to satisfy grblHAL build-time macros.
  - Patched top-level `CMakeLists.txt` to expose TinyUSB includes and avoid forcing an RP2040-only board; added conditional RP2350 include handling.
  - Created/updated `Dockerfile` (workspace root) to provide a reproducible Ubuntu build image including the GNU Arm Embedded Toolchain (prebuilt tarball) and Pico SDK submodules.

Build artifacts produced by a successful build (examples):
- `build/grblHAL.uf2` — UF2 image you can copy to a mounted RP2350 mass-storage bootloader.
- `build/grblHAL.elf` — full ELF for debugging.
- `build/grblHAL.bin` — raw binary.

Containerized build directions (recommended, reproducible)
-------------------------------------------------------
Prerequisites on host:
- Docker Desktop (or Docker Engine) installed and running.
- The workspace is checked out at `/Users/<you>/.../RP2040` (your current workspace).

Quick one-line build (runs inside the project root):

```bash
docker run --rm -v "$PWD":/workspace -w /workspace rp2040-build:latest \
  /bin/bash -lc "set -euo pipefail; cd /opt/pico-sdk || exit 1; git submodule update --init --recursive || true; cd /workspace; rm -rf build; mkdir -p build; cmake -B build -S . -G Ninja -DCMAKE_BUILD_TYPE=Release -DPICO_PLATFORM=rp2350 -DPICO_BOARD=pimoroni_tiny2350 -DPICO_BUILD_TESTS=OFF -DPICO_BUILD_EXAMPLES=OFF; ninja -C build"
```

Notes:
- The above uses the `rp2040-build:latest` image (created from `Dockerfile` in this repo) which includes the GNU Arm Embedded Toolchain and the Pico SDK with required submodules.
- If you need to rebuild the Docker image locally (e.g. after editing `Dockerfile`), run:

```bash
docker build --platform=linux/amd64 -t rp2040-build:latest .
```

Copying/Flashing
-----------------
- After a successful build the UF2 will be at `build/grblHAL.uf2`.
- To copy to a macOS Desktop (example already performed):

```bash
cp build/grblHAL.uf2 ~/Desktop/
```

- To flash onto the board using picotool (optional):

```bash
# inside the container or with picotool installed locally
picotool load build/grblHAL.uf2 -f
```

If pushing to remote GitHub
--------------------------
- This workspace will now include `BUILD_AND_SUMMARY.md` with these directions.
- I will attempt to commit and push the file to the remote you provided. If the push fails due to authentication, please run the `git push` yourself with proper credentials or provide a deploy key/permission.

Contact / Next steps
--------------------
- If you want, I can also:
  - Create a concise README update instead of a separate file.
  - Add an automated `Makefile` or `build.sh` wrapper to run the docker command.
  - Create a release in the target GitHub repo with the UF2 attached once pushing succeeds.
