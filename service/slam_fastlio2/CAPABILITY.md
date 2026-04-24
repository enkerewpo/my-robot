# service/slam/fastlio2

LiDAR-Inertial SLAM service powered by FASTLIO2 + pose-graph optimisation
(PGO) for loop closure, plus 2D projections (occupancy grid + virtual
laser scan) for Nav2 integration. Pure CPU — no GPU/CUDA required.

## Consumes

- `robonix/primitive/sensor/lidar3d`   — Livox CustomMsg cloud
- `robonix/primitive/sensor/imu`       — sensor_msgs/Imu

## Exports

### Odometry & 3D map
- `robonix/service/slam/lio_odom`       → `/fastlio2/lio_odom` (`nav_msgs/Odometry`, `lidar → body`)
- `robonix/service/slam/world_cloud`    → `/fastlio2/world_cloud` (voxelised `PointCloud2`, ~1 Hz)

### 2D projections (for Nav2 / rviz)
- `robonix/service/slam/occupancy_grid` → `/robonix/map/occupancy_grid` (log-odds-derived `nav_msgs/OccupancyGrid`)
- `robonix/service/slam/scan_2d`        → `/robonix/map/scan_2d` (720-bin `sensor_msgs/LaserScan`)

### Control / lifecycle (gRPC services)
- `robonix/service/slam/status`         → current mode + episode stats
- `robonix/service/slam/switch_mode`    → mapping / localization
- `robonix/service/slam/save_map`       → dump PCD + grid to disk

## Configuration (deploy manifest `config`)

- `map_dir`          where `save_map` writes (default `$HOME/.robonix/maps`)
- `publish_2d_grid`  bool (default true)
- `publish_scan_2d`  bool (default true)

## Notes

SLAM is a `service/` not a `primitive/` because it operates on primitive
data streams to produce a world model — scene-dependent, rebuilt per
environment. The 2D grid quality currently uses a ternary {unknown, free,
occupied} output; switching to the rtabmap-style log-odds-probability
output (continuous [0,100]) is planned in `pointcloud_to_grid.py`.
