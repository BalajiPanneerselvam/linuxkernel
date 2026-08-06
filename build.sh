#!/bin/bash

set -e

CMD=${1:-help}

source /home/balajipanneerselvam/projects/bare-metal-linux/bootloader/setup-toolchain.sh

export ARCH=arm64
export CROSS_COMPILE=${CROSS_COMPILE_64}

KERNEL_SRC=$(cd -- "$(dirname -- "$0")" && pwd)
BUILD_DIR=${KERNEL_SRC}/build
REPORT_DIR=${KERNEL_SRC}/metrics/reports
CSV_FILE=${KERNEL_SRC}/metrics/build_history.csv

mkdir -p "${BUILD_DIR}"
mkdir -p "${REPORT_DIR}"

resolve_dts_target()
{
    local input="$1"

    if [ "${input}" = "all" ]; then
        echo "all"
        return
    fi

    local candidate="${input}"

    case "${candidate}" in
        arch/arm64/boot/dts/*|arch/arm/boot/dts/*)
            ;;
        *)
            if [ -f "${candidate}" ]; then
                :
            elif [ -f "${KERNEL_SRC}/${candidate}" ]; then
                candidate="${candidate}"
            elif [ -f "${KERNEL_SRC}/arch/arm64/boot/dts/${candidate}" ]; then
                candidate="arch/arm64/boot/dts/${candidate}"
            elif [ -f "${KERNEL_SRC}/arch/arm/boot/dts/${candidate}" ]; then
                candidate="arch/arm/boot/dts/${candidate}"
            else
                candidate="arch/arm64/boot/dts/${candidate}"
            fi
            ;;
    esac

    case "${candidate}" in
        arch/arm64/boot/dts/*)
            candidate="${candidate#arch/arm64/boot/dts/}"
            ;;
        arch/arm/boot/dts/*)
            candidate="${candidate#arch/arm/boot/dts/}"
            ;;
    esac

    case "${candidate}" in
        *.dts)
            candidate="${candidate%.dts}.dtb"
            ;;
        *.dtsi)
            candidate="${candidate%.dtsi}.dtb"
            ;;
    esac

    echo "${candidate}"
}

usage()
{
    echo
    echo "Usage:"
    echo
    echo "  $0 defconfig"
    echo "  $0 menuconfig"
    echo "  $0 build"
    echo "  $0 dts [all|<path/to/file.dts>]"
    echo "  $0 clean"
    echo "  $0 mrproper"
    echo
    exit 1
}

case ${CMD} in

build)

START=$(date +%s)

make O=${BUILD_DIR} -j$(nproc)

END=$(date +%s)

BUILD_TIME=$((END-START))
BUILD_MIN=$((BUILD_TIME / 60))
BUILD_SEC=$((BUILD_TIME % 60))

IMAGE=${BUILD_DIR}/arch/arm64/boot/Image
VMLINUX=${BUILD_DIR}/vmlinux
CONFIG=${BUILD_DIR}/.config

IMAGE_BYTES=$(stat -c%s "${IMAGE}")
IMAGE_MB=$(du -m "${IMAGE}" | cut -f1)

VMLINUX_MB=$(du -m "${VMLINUX}" | cut -f1)

read TEXT DATA BSS <<< $(size ${VMLINUX} | awk 'NR==2 {print $1,$2,$3}')

BUILTIN=$(grep "=y" ${CONFIG} | wc -l)
MODULES=$(grep "=m" ${CONFIG} | wc -l)
DISABLED=$(grep "is not set" ${CONFIG} | wc -l)

GIT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
GIT_COMMIT=$(git rev-parse --short HEAD)
DATE=$(date +"%Y-%m-%d %H:%M:%S")


TEXT_MB=$(awk "BEGIN {printf \"%.2f\", ${TEXT}/1024/1024}")
DATA_MB=$(awk "BEGIN {printf \"%.2f\", ${DATA}/1024/1024}")
BSS_KB=$(awk "BEGIN {printf \"%.0f\", ${BSS}/1024}")

IMAGE_BYTES=$(stat -c%s "${IMAGE}")
IMAGE_MB=$(awk "BEGIN {printf \"%.2f\", ${IMAGE_BYTES}/1024/1024}")

echo
echo "==============================================="
echo "         Kernel Build Report"
echo "==============================================="
echo
echo "Date           : ${DATE}"
echo "Branch         : ${GIT_BRANCH}"
echo "Commit         : ${GIT_COMMIT}"
echo
echo "Build Time     : ${BUILD_MIN} min ${BUILD_SEC} sec (${BUILD_TIME} sec)"
echo
echo "Image Size     : ${IMAGE_BYTES} Bytes (${IMAGE_MB} MB)"
echo "vmlinux        : ${VMLINUX_MB} MB"
echo
echo ".text Section    : ${TEXT} Bytes (${TEXT_MB} MB)"
echo ".data Section    : ${DATA} Bytes (${DATA_MB} MB)"
echo ".bss Section     : ${BSS} Bytes (${BSS_KB} KB)"
echo
echo "Built-in       : ${BUILTIN}"
echo "Modules        : ${MODULES}"
echo "Disabled       : ${DISABLED}"
echo
echo "==============================================="

if [ ! -f ${CSV_FILE} ]; then
    echo "Date,Branch,Commit,BuildTimeSec,ImageMB,VmlinuxMB,Text,Data,Bss,Builtin,Modules,Disabled" > ${CSV_FILE}
fi

echo "${DATE},${GIT_BRANCH},${GIT_COMMIT},${BUILD_TIME},${IMAGE_MB},${VMLINUX_MB},${TEXT},${DATA},${BSS},${BUILTIN},${MODULES},${DISABLED}" >> ${CSV_FILE}

;;

clean)

make O=${BUILD_DIR} clean

;;

mrproper)

make O=${BUILD_DIR} mrproper

;;

defconfig)

make O=${BUILD_DIR} defconfig

;;

savedefconfig)

make O=${BUILD_DIR} savedefconfig

;;

menuconfig)

make O=${BUILD_DIR} menuconfig

;;

dts)

DTS_TARGET=${2:-all}

if [ "${DTS_TARGET}" = "all" ]; then
    echo "Building all device tree blobs..."
    make O=${BUILD_DIR} dtbs
else
    RESOLVED_TARGET=$(resolve_dts_target "${DTS_TARGET}")
    echo "Building device tree target: ${RESOLVED_TARGET}"
    make O=${BUILD_DIR} "${RESOLVED_TARGET}"
fi

;;

*)

usage

;;

esac