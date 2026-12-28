# Experiment Settings

## Dataset
- Dataset: KITTI Odometry
- Sequence: 00
- Input: `/velodyne_points`
- Output: `/genz/odometry`

## Environment
- OS: Ubuntu 20.04.6 LTS
- ROS 2: Foxy
- Method: GenZ-ICP (LiDAR-only)

## Runtime Parameters
| Parameter | Value |
|---|---:|
| `max_num_iterations` | 20 |
| `desired_num_voxelized_points` | 1000 |
| `visualize` | false |
| ROS bag playback rate | 0.5x |

These settings were reduced to accommodate the available
hardware. They should not be interpreted as the paper's
default configuration.

## Build Compatibility
The GenZ-ICP ROS package's CMake C++ standard was changed
from C++20 to C++17 for compatibility with the installed
compiler and ROS 2 Foxy environment.

## Output
- Estimated poses: 4,500
- Recorded topic: `/genz/odometry`
- Evaluation script: `scripts/evaluate_kitti_rpe.py`
