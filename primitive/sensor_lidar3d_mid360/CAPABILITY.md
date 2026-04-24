# primitive/sensor/lidar3d/mid360

Livox MID360 — 3D LiDAR with a built-in 6-axis IMU. Publishes point cloud
in Livox `CustomMsg` format (per-point timestamps + ring index, needed by
FASTLIO2) and the IMU stream as `sensor_msgs/Imu`.

## Exports

- `robonix/primitive/sensor/lidar3d`
  - Topic: `/scanner/cloud`
  - Type: `livox_ros_driver2/msg/CustomMsg`
  - Rate: 10 Hz (configurable)
- `robonix/primitive/sensor/imu`
  - Topic: `/livox/imu`
  - Type: `sensor_msgs/Imu`
  - Rate: 200 Hz

## Configuration

Managed via the deploy manifest `config:` block:
- `ip`       MID360 device IP (default `192.168.1.161`)
- `host_ip`  Host machine's static IP on the sensor LAN (default `192.168.1.50`)
- `mounted_frame` URDF link this sensor is attached to (default `livox_frame`)

On a fresh system call `scripts/nm-mid360-static-ip.sh` once to make the
USB-Ethernet IP persistent across NetworkManager cycles.

## Runtime

`bin/start.sh` sources the pre-built `livox_ros_driver2` workspace and
runs `msg_MID360_launch.py` with `xfer_format=1` (CustomMsg output).

## Depends

- `com.robonix.primitive.description.ranger_mini` — must be up first so the
  TF for `livox_frame` exists; without it downstream consumers (FASTLIO2,
  rviz) can't place the point cloud correctly.
