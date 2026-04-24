#!/usr/bin/env bash
# Launch URDF state publisher + joint state publisher for Ranger Mini.
set -euo pipefail
HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

# Pre-built workspace on this robot. Adjust via env if relocated.
: "${RANGER_DESCRIPTION_WS:=$HOME/wheatfox/packages/ranger_example_description}"

source /opt/ros/${ROS_DISTRO:-humble}/setup.bash
source "$RANGER_DESCRIPTION_WS/install/setup.bash"

: "${URDF_FILE:=ranger_mini.xacro}"

exec ros2 launch ranger_description display.launch.py \
  model:="$(ros2 pkg prefix ranger_description)/share/ranger_description/urdf/$URDF_FILE"
