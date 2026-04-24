# primitive/description/ranger_mini

Publishes the robot's geometric description (URDF) and the static TF chain
for every rigid part — chassis, MID360 LiDAR mount, D435i RGBD mount,
wheels, etc. Every other primitive and service on this robot references
the frames defined here via the `mounted_frame` metadata field.

## Exports

- `robonix/primitive/description/urdf`
  - ROS 2 parameter `robot_description` (URDF XML string)
  - Consumers: rviz RobotModel display, any node that needs kinematic chain
- `robonix/primitive/description/tf_static`
  - ROS 2 topic `/tf_static` (latched `tf2_msgs/TFMessage`)
  - All rigid-part transforms in one burst on startup

## Runtime

`bin/start.sh` launches `robot_state_publisher` + `joint_state_publisher`
from the pre-built `ranger_description` colcon workspace. The URDF xacro
file used is selected via `config.urdf` in `robonix_manifest.yaml`.

## Notes

- This package **does not** publish dynamic TF (e.g. `odom → base_link`).
  That belongs to the base primitive (wheel odom) or SLAM service.
- Every mounted sensor primitive must declare its `mounted_frame` matching
  a URDF link name exported here (e.g. `livox_frame`, `camera_435i_link`).
