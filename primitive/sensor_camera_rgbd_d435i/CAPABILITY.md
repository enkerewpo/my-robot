# primitive/sensor/camera_rgbd/d435i

Intel RealSense D435i — color + depth (+ optional onboard IMU). Standard
`realsense-ros` driver wrapper.

## Exports

- `robonix/primitive/sensor/rgb`
  - Topic: `/{camera_name}/color/image_raw` (`sensor_msgs/Image`)
- `robonix/primitive/sensor/depth`
  - Topic: `/{camera_name}/aligned_depth_to_color/image_raw` (`sensor_msgs/Image`, 16UC1, mm)
- `robonix/primitive/sensor/camera_info`
  - Topic: `/{camera_name}/color/camera_info` (`sensor_msgs/CameraInfo`)

## Configuration

- `camera_name`   ROS namespace prefix (default `camera_435i`)
- `rgb_profile`   `WxHxFPS` (default `640x360x30`)
- `enable_depth`  bool (default `true`)
- `enable_imu`    bool (default `false`)
- `mounted_frame` URDF link (default `camera_435i_link`)

## Depends

- `com.robonix.primitive.description.ranger_mini` — camera extrinsics live
  in the URDF; downstream consumers (perception, SLAM backup) need TF.
