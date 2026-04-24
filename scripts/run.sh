#!/usr/bin/env bash
# my-robot temporary launcher — does what `rbnx deploy robonix_manifest.yaml`
# will eventually do once the dev-packaging CLI catches up. Orders:
#   1. atlas (system)
#   2. primitive/description   → URDF + static TF
#   3. primitive/sensor/lidar3d (MID360 → atlas registers lidar3d + imu)
#   4. primitive/sensor/camera (optional)
#   5. primitive/base           (optional — wheel odom)
#   6. service/slam             (FASTLIO2 consumes lidar3d + imu)
#   7. (future) skills
#
# Each component is launched in its own `screen` session so a single
# Ctrl-C in any one doesn't kill the whole stack; use scripts/stop.sh
# to tear down cleanly.
set -euo pipefail

HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$HERE"

: "${ROBONIX_SRC:=$HOME/wheatfox/robonix}"
: "${ROBONIX_ATLAS:=127.0.0.1:50051}"
export ROBONIX_ATLAS

export PATH="$HOME/.cargo/bin:$PATH"

start() {
  local name="$1" cmd="$2"
  screen -X -S "$name" quit 2>/dev/null || true
  screen -dmS "$name" bash -c "$cmd > /tmp/myrobot-$name.log 2>&1"
  sleep 1
  echo "[myrobot] $name → /tmp/myrobot-$name.log"
}

rbnx_start() {  # rbnx_start <node_id> <pkg_path>
  local nid="$1" pkg="$2"
  (cd "$ROBONIX_SRC/rust" && cargo run -p robonix-cli -- \
    start --endpoint "$ROBONIX_ATLAS" -p "$pkg" -n "$nid")
}

# 1. atlas
start atlas "cd $ROBONIX_SRC/rust && cargo run -p robonix-atlas"
sleep 3

# 2. description
start description "$(readlink -f primitive/description/bin/start.sh)"

# 3. MID360 via rbnx (registers lidar3d + imu to atlas)
start mid360 "$(type -p bash) -c \"rbnx_start() { (cd $ROBONIX_SRC/rust && cargo run -p robonix-cli -- start --endpoint $ROBONIX_ATLAS -p \$1 -n \$2); }; rbnx_start $(readlink -f primitive/sensor_lidar3d_mid360) com.robonix.primitive.sensor.lidar3d.mid360\""

# 4. camera (optional — skip by default to keep bandwidth low)
# start camera "rbnx_start: primitive/sensor_camera_rgbd_d435i"

# 5. base (ranger wheel odom)
# start base "rbnx_start: primitive/base_ranger_mini"

# 6. SLAM (waits for lidar3d in atlas)
sleep 6
start slam "$(readlink -f service/slam_fastlio2/bin/start.sh)"

echo ""
echo "[myrobot] stack up. screens: $(screen -ls | grep -c Socket)"
screen -ls | sed 's/^/  /'
echo ""
echo "Logs under /tmp/myrobot-*.log. Tear down: scripts/stop.sh"
