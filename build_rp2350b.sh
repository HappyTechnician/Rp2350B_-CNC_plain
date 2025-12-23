#!/bin/sh
set -e
# build_rp2350b.sh
# Simple build directive to configure and build grblHAL for RP2350B using Docker

IMAGE_NAME=rp2040-build
BOARD=weact_studio_rp2350b_core

echo "Building with Docker image ${IMAGE_NAME} for board ${BOARD}..."
docker build -t ${IMAGE_NAME} .
docker run --rm -v "$PWD":/workspace -w /workspace ${IMAGE_NAME} \
  /bin/sh -c "cmake -S . -B build -DPICO_BOARD=${BOARD} && cmake --build build -- -j4"

echo "Copying UF2 to Desktop..."
cp build/grblHAL.uf2 "$HOME/Desktop/grblHAL_RP2350B.uf2"
echo "Done: $HOME/Desktop/grblHAL_RP2350B.uf2"
