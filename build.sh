#!/bin/bash
# Copyright (c) 2026 ravindu644 <droidcasts@protonmail.com>
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Linux 5.15 arm64 (GKI) kernel build script for SM-A166P

set -euo pipefail

# cd to the repo root
KERNEL_ROOT="$(dirname "$(readlink -f "$0")")"
cd "${KERNEL_ROOT}"

# init submodules
git submodule update --init --recursive || true

# generate localversion. kbuild does not know the KMI tag, so write it here:
#   5.15.189-android13-8-ravindu644-<sha>
BUILD_VERSION=$(git log -1 --pretty=%h 2>/dev/null)
if [ -z "$BUILD_VERSION" ]; then
    export BUILD_VERSION="dev"
fi
KMI="$(sed -n 's/^BRANCH=\([^-]*\).*/\1/p' build.config.common build.config.constants 2>/dev/null | head -1)-$(sed -n 's/^KMI_GENERATION=//p' build.config.common)"
cat << EOF > "${KERNEL_ROOT}/arch/arm64/configs/version.config"
CONFIG_LOCALVERSION_AUTO=n
CONFIG_LOCALVERSION="-${KMI}-ravindu644-${BUILD_VERSION}"
EOF

# GKI build options on top of the stock config: thin LTO builds much faster than full LTO,
# and keeping every symbol exported needs no symbol list from samsung's build server
cat << EOF > "${KERNEL_ROOT}/arch/arm64/configs/gki.config"
CONFIG_LTO_CLANG_THIN=y
CONFIG_LTO_CLANG_FULL=n
CONFIG_TRIM_UNUSED_KSYMS=n
EOF

# create build folders
mkdir -p out dist

# export toolchain path and core variables
export PATH="${HOME}/toolchains/clang-r450784e/bin:${PATH}"
export KBUILD_BUILD_USER="@ravindu644"

# download the toolchain if it isn't there yet
download_toolchains(){
    local base="https://github.com/ravindu644/Android-Kernel-Tutorials/releases/download/toolchains"
    if [ ! -x "${HOME}/toolchains/clang-r450784e/bin/clang" ]; then
        echo "[INFO]: downloading clang-r450784e..."
        mkdir -p "${HOME}/toolchains/clang-r450784e"
        wget -q --show-progress -O- "${base}/clang-r450784e.tar.gz" | tar -xz -C "${HOME}/toolchains/clang-r450784e"
    fi
}

# build options for the kernel
BUILD_OPTIONS=(
    -C "${KERNEL_ROOT}"
    O="${KERNEL_ROOT}/out"
    -j"$(nproc)"
    ARCH=arm64
    LLVM=1
    LLVM_IAS=1
    HOSTCC=gcc
    HOSTCXX=g++
    LOCALVERSION=
)

# compile the kernel
build_kernel(){
    # make default configuration.
    make "${BUILD_OPTIONS[@]}" a166p_stock_defconfig custom.config droidspaces.config gki.config version.config

    # menuconfig, only when someone is at a terminal (skipped in CI)
    [ -t 0 ] && make "${BUILD_OPTIONS[@]}" menuconfig

    # Build the kernel
    make "${BUILD_OPTIONS[@]}" || exit 1

    # Copy the built kernel to the build directory
    cp "${KERNEL_ROOT}/out/arch/arm64/boot/Image" "${KERNEL_ROOT}/dist/Image"
}

# build boot.img out from the compiled kernel
# -n keeps the stock ramdisk as is, repack still compresses our raw Image like stock
build_boot_img(){
    local work="${KERNEL_ROOT}/out/bootimg" mb="${KERNEL_ROOT}/prebuilts/magiskboot"
    rm -rf "${work}" && mkdir -p "${work}" && cd "${work}"
    "${mb}" unpack -n "${KERNEL_ROOT}/prebuilts/boot.img"
    cp "${KERNEL_ROOT}/dist/Image" kernel
    "${mb}" repack "${KERNEL_ROOT}/prebuilts/boot.img" "${KERNEL_ROOT}/dist/boot.img"
    cd "${KERNEL_ROOT}" && rm -rf "${work}"

    # newer Wingtech bootloaders reject boot images without Samsung's SignerVer02 block
    python3 "${KERNEL_ROOT}/scripts/fix_samsung_boot.py" "${KERNEL_ROOT}/dist/boot.img"
}

# build an odin-flashable tar out from the packed boot.img
build_tar(){
    cd "${KERNEL_ROOT}/dist"
    tar -cvf "SM-A166P-BakaSU-SuSFS-${BUILD_VERSION}.tar" boot.img && \
        echo -e "\n[INFO]: TAR BUILT SUCCESSFULLY..!\n"
    cd "${KERNEL_ROOT}"
}

download_toolchains
build_kernel
build_boot_img
build_tar
