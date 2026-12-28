#!/usr/bin/env bash
set -euo pipefail

# GenZ-ICP ROS 2 Foxy setup
# Tested configuration target: Ubuntu 20.04 + ROS 2 Foxy

WS="$HOME/colcon_ws"
SRC="$WS/src"
GENZ_DIR="$SRC/genz-icp"

echo "======================================"
echo " GenZ-ICP ROS 2 Foxy Setup"
echo "======================================"

# Check operating system
if ! grep -q '20.04' /etc/os-release; then
    echo "ERROR: This setup script targets Ubuntu 20.04."
    exit 1
fi

# Check ROS 2 Foxy installation
if [ ! -f /opt/ros/foxy/setup.bash ]; then
    echo "ERROR: ROS 2 Foxy was not found at /opt/ros/foxy."
    exit 1
fi

set +u
source /opt/ros/foxy/setup.bash
set -u

echo "ROS distribution: $ROS_DISTRO"

if [ "$ROS_DISTRO" != "foxy" ]; then
    echo "ERROR: Expected ROS 2 Foxy."
    exit 1
fi

# Install required dependencies
echo "Installing required dependencies..."

sudo apt-get update

sudo apt-get install -y \
    build-essential \
    cmake \
    git \
    python3-colcon-common-extensions \
    ros-foxy-ament-cmake \
    ros-foxy-ament-index-cpp \
    ros-foxy-geometry-msgs \
    ros-foxy-nav-msgs \
    ros-foxy-rcutils \
    ros-foxy-rclcpp \
    ros-foxy-rclcpp-components \
    ros-foxy-rcpputils \
    ros-foxy-sensor-msgs \
    ros-foxy-tf2-ros \
    ros-foxy-ros2launch \
    ros-foxy-ros-environment \
    ros-foxy-sophus \
    libeigen3-dev \
    libtbb-dev \
    libyaml-cpp-dev

# Prepare workspace
mkdir -p "$SRC"

# Reuse the existing source checkout or clone it if absent.
if [ -L "$GENZ_DIR" ]; then
    echo "Using existing GenZ-ICP source symlink:"
    readlink -f "$GENZ_DIR"
elif [ -d "$GENZ_DIR/.git" ]; then
    echo "Using existing GenZ-ICP Git checkout:"
    git -C "$GENZ_DIR" remote get-url origin
elif [ -e "$GENZ_DIR" ]; then
    echo "ERROR: $GENZ_DIR exists but is not a Git checkout or symlink."
    exit 1
else
    git clone https://github.com/cocel-postech/genz-icp.git "$GENZ_DIR"
fi

# Verify that the resolved source is a Git repository.
REAL_GENZ_DIR="$(readlink -f "$GENZ_DIR")"
if ! git -C "$REAL_GENZ_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "ERROR: GenZ-ICP source is not a valid Git repository."
    exit 1
fi

# Verify expected ROS package structure
if [ ! -f "$GENZ_DIR/ros/package.xml" ]; then
    echo "ERROR: GenZ-ICP ROS package was not found."
    exit 1
fi

# Limit memory usage on low-resource machines
export PYTHONNOUSERSITE=1
export CMAKE_BUILD_PARALLEL_LEVEL=1
export MAKEFLAGS=-j1

cd "$WS"

echo "Building GenZ-ICP with one worker..."

colcon build \
    --base-paths "$GENZ_DIR/ros" \
    --packages-select genz_icp \
    --parallel-workers 1 \
    --cmake-args \
        -DUSE_SYSTEM_EIGEN3=ON \
        -DUSE_SYSTEM_SOPHUS=ON \
        -DUSE_SYSTEM_TBB=ON

echo "Sourcing workspace..."
set +u
source "$WS/install/setup.bash"
set -u

echo
echo "======================================"
echo " GenZ-ICP build completed successfully"
echo "======================================"
echo
echo "To use GenZ-ICP in a new terminal:"
echo "set +u
source /opt/ros/foxy/setup.bash
set -u"
echo "source ~/colcon_ws/install/setup.bash"
echo
echo "Check the package with:"
echo "ros2 pkg list | grep genz_icp"
