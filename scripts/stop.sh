#!/usr/bin/env bash
set -euo pipefail
for s in atlas description mid360 camera base slam; do
  screen -X -S "$s" quit 2>/dev/null && echo "[myrobot] killed $s" || true
done
pkill -9 -f "robonix-atlas\|robonix-pilot\|robonix-executor\|livox_ros_driver2\|lio_node\|pgo_node\|robot_state_publisher\|joint_state_publisher\|atlas_bridge\|scan_publisher\|pointcloud_to_grid\|cloud_accumulator" 2>/dev/null || true
echo "[myrobot] stopped."
