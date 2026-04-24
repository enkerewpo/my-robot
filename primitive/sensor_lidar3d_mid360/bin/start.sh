#!/usr/bin/env bash
set -euo pipefail

: "${MID360_WS:=$HOME/wheatfox/packages/mid360_drv}"
: "${MID360_LAUNCH:=$MID360_WS/install/livox_ros_driver2/share/livox_ros_driver2/launch_ROS2/msg_MID360_launch.py}"

source /opt/ros/${ROS_DISTRO:-humble}/setup.bash
source "$MID360_WS/install/setup.bash"

# Ensure Livox CustomMsg output (xfer_format=1). FASTLIO2 needs this.
if [[ -f "$MID360_LAUNCH" ]] && grep -q 'xfer_format   = 0' "$MID360_LAUNCH"; then
  sed -i 's|xfer_format   = 0|xfer_format   = 1|' "$MID360_LAUNCH"
fi

exec ros2 launch livox_ros_driver2 msg_MID360_launch.py
