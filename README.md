# my-robot — deployment config for the lab Ranger Mini (wheatfox stack)

Reference layout of a real-robot Robonix deployment, using the
`dev-packaging` branch's new package spec: full-word namespaces
(`primitive/`, `service/`, `skill/`, `system/`), per-package
`package_manifest.yaml` + `CAPABILITY.md`, a top-level
`robonix_manifest.yaml` that `rbnx` reads and fans out.

Hardware in this deployment:
- AgileX Ranger Mini (4-wheel Mecanum, CAN)
- Livox MID360 3D LiDAR + 6-axis IMU
- Intel RealSense D435i RGB-D

## Layout

```
my-robot/
├── robonix_manifest.yaml         deploy manifest — rbnx entry point
├── primitive/
│   ├── description/              URDF + static TF
│   ├── sensor_lidar3d_mid360/    MID360 driver (primitive/sensor/lidar3d + imu)
│   ├── sensor_camera_rgbd_d435i/ D435i driver  (primitive/sensor/rgb + depth)
│   └── base_ranger_mini/         Ranger chassis (primitive/base/odom + cmd)
├── service/
│   └── slam_fastlio2/            FASTLIO2 3D-LIDAR SLAM (service/slam/*)
├── skill/                        empty — agent skills live here when we add them
└── scripts/
    ├── run.sh                    temp launcher (rbnx CLI doesn't handle this spec yet)
    └── stop.sh                   kill everything
```

Every sensor primitive declares `mounted_frame` = a URDF link from
`primitive/description/ranger_mini`. That's the only cross-package
reference — removing that one line makes the primitive portable to any
robot that has that frame in its URDF.

## Why this split

| Namespace  | Who owns it                                           |
|------------|-------------------------------------------------------|
| system/    | Robonix itself: atlas, pilot, executor, liaison, memory, vlm |
| primitive/ | Hardware drivers — sensors, actuators, description    |
| service/   | Scene / domain services — SLAM, nav, safety monitor   |
| skill/     | Agent capability units the Pilot dispatches           |

`memory` and `vlm` are **system**, not `service` — they are infrastructure
that the core (pilot) hard-depends on. Scene services are optional for
any given deployment; memory and vlm are not.

## Running

Until `rbnx deploy robonix_manifest.yaml` on `dev-packaging` catches up
to this spec, use the temporary launcher:

```bash
bash scripts/run.sh
# ...
bash scripts/stop.sh
```

Each component runs in its own `screen` session. Logs go to
`/tmp/myrobot-<component>.log`.

## Mapping the current robot (quick path)

```bash
bash scripts/run.sh
rviz2 -d ~/wheatfox/fastlio2_slam.rviz   # includes RobotModel + LaserScan2D
# drive the robot around
ros2 service call /pgo/save_maps std_srvs/srv/Trigger  # persist
bash scripts/stop.sh
```

The 2D occupancy grid quality still uses a ternary output — walls look
hard, small furniture is OPEN-eroded away. Fix planned in
`pointcloud_to_grid.py` (switch to log-odds probability output).
