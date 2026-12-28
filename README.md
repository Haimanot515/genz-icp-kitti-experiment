# GenZ-ICP: LiDAR Odometry on KITTI Sequence 00

Academic implementation and evaluation of GenZ-ICP, a LiDAR-only
odometry method, using KITTI Odometry Sequence 00.

## Original implementation

- Official repository: https://github.com/cocel-postech/genz-icp
- Dataset: KITTI Odometry Sequence 00
- Middleware: ROS 2 Foxy
- Input topic: /velodyne_points
- Output topic: /genz/odometry

## Runtime configuration

Resource-reduced settings were used:

- max_num_iterations: 20
- desired_num_voxelized_points: 1000
- visualize: false
- Playback rate: 0.5x

The CMake C++ standard was changed from C++20 to C++17
for compatibility with the available environment.

## Results

| Metric | Result |
|---|---:|
| Estimated poses | 4,500 |
| ATE RMSE | 4.0619 m |
| ATE mean | 3.6006 m |
| ATE median | 3.1693 m |
| ATE maximum | 17.4672 m |
| 1-second RPE translation RMSE | 0.1807 m |
| 1-second RPE rotation RMSE | 0.6145 degrees |
| Custom segment translation error | 0.9698% |
| Custom segment rotation error | 0.4264 degrees/100 m |

Note: Segment evaluation uses a custom KITTI-style evaluator,
not the official KITTI evaluation software. Results cover
Sequence 00 only and are not directly comparable to
multi-sequence paper results.

## Repository contents

- docs/: Experiment report
- results/: Trajectory comparison plot
- trajectories/: Estimated and ground-truth trajectories
- scripts/: Evaluation script
- config/: Experiment settings

## Limitations

- Only Sequence 00 was evaluated.
- Reduced runtime parameters were used.
- RViz visualization was disabled.
- Segment evaluation is custom.
- Dataset and ROS bag files are not included.

## Author

Haimanot Beka

GitHub: https://github.com/Haimanot515
