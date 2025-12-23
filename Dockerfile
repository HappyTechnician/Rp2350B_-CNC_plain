FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ARG TARGETARCH

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    build-essential \
    cmake \
    ninja-build \
    python3 \
    python3-pip \
    pkg-config \
    libusb-1.0-0-dev \
    xz-utils \
    wget \
  gcc-arm-none-eabi \
  binutils-arm-none-eabi \
  libnewlib-arm-none-eabi \
 && rm -rf /var/lib/apt/lists/*

# Install pip packages commonly used by pico projects
RUN python3 -m pip install --no-cache-dir pyserial

# Install the Pico SDK
WORKDIR /opt
RUN git clone --depth=1 https://github.com/raspberrypi/pico-sdk.git pico-sdk
ENV PICO_SDK_PATH=/opt/pico-sdk
RUN cd /opt/pico-sdk && git submodule update --init --recursive || true

# For amd64 builds, download the prebuilt GNU Arm Embedded Toolchain
# (provides g++ and libstdc++ for arm-none-eabi). For other architectures
# rely on distribution packages where available.
RUN if [ "${TARGETARCH}" = "amd64" ]; then \
    wget -O /tmp/gcc-arm-none-eabi.tar.bz2 \
      https://developer.arm.com/-/media/Files/downloads/gnu-rm/10.3-2021.10/gcc-arm-none-eabi-10.3-2021.10-x86_64-linux.tar.bz2 \
    && tar -xjf /tmp/gcc-arm-none-eabi.tar.bz2 -C /opt \
    && rm /tmp/gcc-arm-none-eabi.tar.bz2; \
  fi

ENV PATH="/opt/gcc-arm-none-eabi-10.3-2021.10/bin:${PATH}"

WORKDIR /workspace

# Default command will open a shell; build invoked by mounting workspace and running commands
CMD ["/bin/bash"]
