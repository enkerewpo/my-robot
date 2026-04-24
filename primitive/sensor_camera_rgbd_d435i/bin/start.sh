#!/usr/bin/env bash
set -euo pipefail

: "${REALSENSE_WS:=$HOME/wheatfox/packages/realsense_drv}"
: "${CAMERA_NAME:=camera_435i}"
: "${RGB_PROFILE:=640x360x30}"
: "${ENABLE_DEPTH:=true}"
: "${ENABLE_IMU:=false}"

source /opt/ros/${ROS_DISTRO:-humble}/setup.bash
source "$REALSENSE_WS/install/setup.bash"

exec ros2 launch realsense2_camera rs_launch.py \
  camera_name:="$CAMERA_NAME" \
  rgb_camera.profile:="$RGB_PROFILE" \
  enable_depth:="$ENABLE_DEPTH" \
  align_depth.enable:=true \
  unite_imu_method:=2 \
  enable_gyro:="$ENABLE_IMU" \
  enable_accel:="$ENABLE_IMU" \
  publish_tf:=false
