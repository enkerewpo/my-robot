# primitive/base/ranger_mini

AgileX Ranger Mini 4WD Mecanum chassis. Driver talks to the motor
controller over CAN, publishes wheel odometry, and accepts `Twist`
velocity commands.

## Exports

- `robonix/primitive/base/odom`
  - Topic: `/odom` (`nav_msgs/Odometry`)
  - Also publishes dynamic TF `odom → base_link` at ~50 Hz.

## Consumes (capability someone else calls on us)

- `robonix/primitive/base/cmd`
  - Topic: `/cmd_vel` (`geometry_msgs/Twist`)
  - Navigation stack or teleop writes here.

## Configuration

- `can_port`   e.g. `can0` (default)
- `base_frame` root frame in URDF (default `base_link`)

## Depends

- `com.robonix.primitive.description.ranger_mini` for URDF `base_link` and
  wheel TFs.
