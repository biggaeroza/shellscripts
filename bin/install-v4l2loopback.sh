#!/bin/bash
# install-v4l2loopback.sh
# Builds and installs v4l2loopback from source for the running kernel,
# then optionally reconfigures iriunwebcam if it's pending.

set -e

KERNEL=$(uname -r)
BUILD_DIR=$(mktemp -d)
trap 'rm -rf "$BUILD_DIR"' EXIT

echo "==> Kernel: $KERNEL"
echo "==> Installing build dependencies..."
sudo apt install -y dkms "linux-headers-${KERNEL}" git build-essential

echo "==> Cloning v4l2loopback..."
git clone https://github.com/umlaeute/v4l2loopback.git "$BUILD_DIR/v4l2loopback"

echo "==> Building and installing..."
cd "$BUILD_DIR/v4l2loopback"
make
sudo make install
sudo depmod -a

echo "==> Loading module..."
sudo modprobe v4l2loopback

if lsmod | grep -q v4l2loopback; then
    echo "==> v4l2loopback loaded successfully."
else
    echo "ERROR: Module did not load. Check dmesg for details." >&2
    exit 1
fi

# Reconfigure iriunwebcam if it's in a broken state
if dpkg -l iriunwebcam 2>/dev/null | grep -q "^iF\|^iU"; then
    echo "==> Reconfiguring iriunwebcam..."
    sudo dpkg --configure iriunwebcam
    echo "==> iriunwebcam configured."
fi

echo "==> Done."
