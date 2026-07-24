## Prerequisites

- Linux Kernel: **v6.18.32**
- Target Board: **BeaglePlay (AM62x)**
- Architecture: **ARM64**
- Cross Compiler: **aarch64-linux-gnu-**

---

## Setup Toolchain

Source the toolchain environment before building.

```bash
source ../bootloader/setup-toolchain.sh
```

Verify the compiler:

```bash
echo $CROSS_COMPILE
${CROSS_COMPILE}gcc --version
```

---

## Build Environment

```bash
export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-
```

---

## Configure the Kernel

### Load Default Configuration

Use the BeaglePlay default configuration.

```bash
make ARCH=arm64 CROSS_COMPILE=${CROSS_COMPILE} defconfig
```

> Replace `defconfig` with the appropriate board defconfig if required.

Examples:

```bash
make ARCH=arm64 CROSS_COMPILE=${CROSS_COMPILE_64} defconfig
make ARCH=arm64 CROSS_COMPILE=${CROSS_COMPILE_64} multi_v8_defconfig
```

---

## Clean the Build

### Clean object files

```bash
make ARCH=arm64 CROSS_COMPILE=${CROSS_COMPILE_64} clean
```

### Clean configuration + generated files

```bash
make ARCH=arm64 CROSS_COMPILE=${CROSS_COMPILE_64} mrproper
```

---

## Kernel Configuration Menu

Launch menuconfig.

```bash
make ARCH=arm64 CROSS_COMPILE=${CROSS_COMPILE_64} menuconfig
```

Save the configuration when exiting.

---

## Save Current Configuration

Generate a minimal defconfig from the current `.config`.

```bash
make ARCH=arm64 CROSS_COMPILE=${CROSS_COMPILE_64} savedefconfig
```

The generated configuration is stored as:

```text
defconfig
```

---

# Build Commands

## Build Everything

Build the kernel image, Device Tree Blobs, and kernel modules.

```bash
make -j$(nproc) \
    ARCH=arm64 \
    CROSS_COMPILE=${CROSS_COMPILE_64}
```

---

## Build Kernel Image Only

```bash
make -j$(nproc) \
    ARCH=arm64 \
    CROSS_COMPILE=${CROSS_COMPILE_64} \
    Image
```

Output:

```text
arch/arm64/boot/Image
```

---

## Build Compressed Kernel Image

```bash
make -j$(nproc) \
    ARCH=arm64 \
    CROSS_COMPILE=${CROSS_COMPILE_64} \
    Image.gz
```

Output:

```text
arch/arm64/boot/Image.gz
```

---

## Build Device Tree Blobs (DTBs)

```bash
make -j$(nproc) \
    ARCH=arm64 \
    CROSS_COMPILE=${CROSS_COMPILE_64} \
    dtbs
```

Output:

```text
arch/arm64/boot/dts/
```

---

## Build Kernel Modules

```bash
make -j$(nproc) \
    ARCH=arm64 \
    CROSS_COMPILE=${CROSS_COMPILE_64} \
    modules
```

---

## Install Modules

Install modules into a staging directory.

```bash
make \
    ARCH=arm64 \
    CROSS_COMPILE=${CROSS_COMPILE_64} \
    INSTALL_MOD_PATH=./modules_install \
    modules_install
```

Installed modules:

```text
modules_install/lib/modules/<kernel-version>/
```

---

## Build Specific DTB

Example:

```bash
make ARCH=arm64 CROSS_COMPILE=${CROSS_COMPILE_64} \
    arch/arm64/boot/dts/ti/k3-am625-beagleplay.dtb
```

---

## Build a Specific Driver

Example:

```bash
make ARCH=arm64 CROSS_COMPILE=${CROSS_COMPILE_64} \
    drivers/net/ethernet/ti/
```

---

# Build Artifacts

| Artifact | Location |
|----------|----------|
| Kernel Image | `arch/arm64/boot/Image` |
| Compressed Image | `arch/arm64/boot/Image.gz` |
| vmlinux | `vmlinux` |
| DTBs | `arch/arm64/boot/dts/` |
| Modules | `*.ko` under source tree |
| Installed Modules | `modules_install/lib/modules/` |

---

# Useful Commands

### Number of CPUs used for build

```bash
nproc
```

### Kernel Version

```bash
make kernelrelease
```

### Display Kernel Configuration

```bash
cat .config
```

### Search for a Configuration Option

```bash
grep CONFIG_USB .config
```

### Compare Configuration Changes

```bash
scripts/diffconfig old.config .config
```

---

# Recommended Build Workflow

```text
1. Source Toolchain
2. Export ARCH and CROSS_COMPILE
3. make mrproper            (optional)
4. make defconfig
5. make menuconfig          (customize)
6. make -j$(nproc)
7. Copy Image + DTB
8. Install Modules
9. Boot and Validate
```

```bash 
export KERNEL_SRC=$PWD export BUILD_DIR=$PWD/build 

make O=${BUILD_DIR} ARCH=arm64 CROSS_COMPILE=${CROSS_COMPILE} defconfig 
make O=${BUILD_DIR} ARCH=arm64 CROSS_COMPILE=${CROSS_COMPILE} -j$(nproc)

```