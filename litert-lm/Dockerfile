FROM ubuntu:resolute

# LiteRT-LM's GPU delegate on Linux uses Vulkan via the NVIDIA driver.
# Basing on ubuntu:resolute (26.04) matches the host distro, so the Vulkan
# loader (libvulkan1), glibc, and X11 runtime libraries are the exact versions
# the host's driver 595 userspace libs were built against.
#
# The NVIDIA container runtime mounts the driver userspace libraries
# (libGLX_nvidia.so.0, libnvidia-glcore.so, etc.) and injects the Vulkan ICD
# JSON at /etc/vulkan/icd.d/nvidia_icd.json when the "graphics" capability is
# requested (see NVIDIA_DRIVER_CAPABILITIES below).
#
# libglib2.0-0 is needed by the bundled LiteRT native libraries.
# libxext6 and friends are transitive deps of libGLX_nvidia.so.0.
RUN apt-get update && apt-get install -y --no-install-recommends \
        python3 \
        python3-pip \
        libvulkan1 \
        vulkan-tools \
        libglib2.0-0 \
        libxext6 \
        libx11-6 \
        libxcb1 \
        libxau6 \
        libxdmcp6 \
        libglvnd0 \
        libgl1 \
        libegl1 \
        libx11-xcb1 \
        curl \
        ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Bake the NVIDIA Vulkan ICD manifest into the image. The NVIDIA container
# runtime normally injects /etc/vulkan/icd.d/nvidia_icd.json when the
# "graphics" driver capability is requested, but only in legacy mode; in
# CDI/default "auto" mode the manifest is missing and the Vulkan loader
# reports "vkCreateInstance: Found no drivers!". Baking it in works under
# both modes (in legacy mode the runtime overwrites it with an equivalent
# file). api_version 1.3.0 is a safe floor: the loader caps apps at
# min(requested, declared), and Dawn/WebGPU needs no more than Vulkan 1.3.
# The driver userspace libs (libGLX_nvidia.so.0 etc.) are still mounted by
# the runtime via NVIDIA_DRIVER_CAPABILITIES=...,graphics.
COPY nvidia_icd.json /etc/vulkan/icd.d/nvidia_icd.json

# Also bake the glvnd EGL vendor manifest for NVIDIA. NVIDIA's Vulkan ICD
# lives in the unified GL library and discovers GPUs through the glvnd EGL
# vendor mechanism: without 10_nvidia.json, libEGL_nvidia.so.0 is never
# loaded, the RM path (/dev/nvidiactl) is never initialized, and the ICD
# returns no devices ("Could not get 'vkCreateInstance' via
# 'vk_icdGetInstanceProcAddr'"). Old nvidia-container-toolkit hooks (e.g.
# 1.12.x) do not inject this file into containers.
COPY 10_nvidia.json /usr/share/glvnd/egl_vendor.d/10_nvidia.json

# Install the LiteRT-LM CLI from PyPI (no source build required).
RUN pip3 install --no-cache-dir --upgrade --break-system-packages litert-lm-nightly

# litert-lm 0.14.0's `serve` hardcodes max_num_tokens=None and ignores
# config.json (config support lands in the unreleased 0.15.0). Patch the
# installed package to raise the context length. Bump the number as needed.
# RUN SERVE_UTIL="$(python3 -c 'import litert_lm_cli.commands.serve_util as m; print(m.__file__)')" \
#     && sed -i 's/^  max_num_tokens = None$/  max_num_tokens = 65536/' "$SERVE_UTIL" \
#     && grep -q 'max_num_tokens = 65536' "$SERVE_UTIL"

# litert_LM_DIR controls where the model registry + config live (~/.litert-lm
# by default). Kept separate from the HuggingFace download cache.
# NVIDIA_DRIVER_CAPABILITIES is set in docker-compose.yml via the deploy.resources
# devices capabilities field, not here.
ENV LITERT_LM_DIR=/root/.litert-lm \
    HF_HOME=/root/.cache/huggingface \
    LITERT_LM_PORT=8001

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 8001
ENTRYPOINT ["/entrypoint.sh"]
