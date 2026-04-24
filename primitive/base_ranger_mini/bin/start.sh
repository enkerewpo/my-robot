#!/usr/bin/env bash
set -euo pipefail

: "${RANGER_WS:=$HOME/wheatfox/packages/ranger_drv}"
: "${CAN_PORT:=can0}"

source /opt/ros/${ROS_DISTRO:-humble}/setup.bash
source "$RANGER_WS/install/setup.bash"

# The ranger_bringup launch file internally reads CAN_PORT env.
exec ros2 launch ranger_bringup ranger_mini.launch.py can_port:="$CAN_PORT"
