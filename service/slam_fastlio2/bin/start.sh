#!/usr/bin/env bash
# FASTLIO2 SLAM — uses atlas_bridge to resolve lidar3d/imu topic names,
# then launches lio_node + pgo_node + pc2grid + scan_publisher + cloud_acc.
set -euo pipefail

: "${MAPPING_RBNX_ROOT:=$HOME/wheatfox/packages/mapping_rbnx}"
: "${MAPPING_RBNX_WS:=$HOME/wheatfox/packages/mapping_rbnx_ws}"
: "${MID360_WS:=$HOME/wheatfox/packages/mid360_drv}"

source /opt/ros/${ROS_DISTRO:-humble}/setup.bash
[ -f "$MID360_WS/install/setup.bash" ]       && source "$MID360_WS/install/setup.bash"
[ -f "$MAPPING_RBNX_WS/install/setup.bash" ] && source "$MAPPING_RBNX_WS/install/setup.bash"

export RMW_IMPLEMENTATION="${RMW_IMPLEMENTATION:-rmw_cyclonedds_cpp}"
export PYTHONPATH="$MAPPING_RBNX_ROOT/src:$MAPPING_RBNX_ROOT/proto_gen:${PYTHONPATH:-}"

# (1) atlas_bridge — discovers lidar3d + imu topics, writes /tmp/lio_resolved.yaml
rm -f /tmp/lio_resolved.yaml
python3 -m mapping_rbnx.atlas_bridge 2>&1 | sed "s/^/[bridge] /" &
BRIDGE_PID=$!
trap "kill -TERM $BRIDGE_PID 2>/dev/null || true" INT TERM EXIT

for _ in $(seq 1 30); do
  [[ -f /tmp/lio_resolved.yaml ]] && break
  sleep 0.5
done
[[ -f /tmp/lio_resolved.yaml ]] \
  || { echo "atlas_bridge never wrote /tmp/lio_resolved.yaml"; exit 1; }

# (2) SLAM launch
exec ros2 launch "$MAPPING_RBNX_ROOT/launch/slam_mapping_native.launch.py"
