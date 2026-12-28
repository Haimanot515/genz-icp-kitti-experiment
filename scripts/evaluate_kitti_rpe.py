import argparse
from pathlib import Path

import numpy as np


REPO_DIR = Path(__file__).resolve().parents[1]

parser = argparse.ArgumentParser(
    description="Custom KITTI-style segment RPE evaluation."
)
parser.add_argument(
    "--gt",
    default=REPO_DIR / "trajectories/genz_ground_truth_lidar.tum",
    help="Ground-truth trajectory in TUM format."
)
parser.add_argument(
    "--est",
    default=REPO_DIR / "trajectories/genz_trajectory.txt",
    help="Estimated trajectory in TUM format."
)
args = parser.parse_args()

gt = np.loadtxt(args.gt)
est = np.loadtxt(args.est)

assert gt.shape == est.shape, "Trajectory sizes differ"
assert np.allclose(gt[:, 0], est[:, 0], atol=1e-6), "Timestamps differ"


def pose_matrix(row):
    x, y, z, qx, qy, qz, qw = row[1:8]
    q = np.array([qx, qy, qz, qw], dtype=float)
    q /= np.linalg.norm(q)
    x, y, z, w = q

    R = np.array([
        [1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)],
        [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)],
        [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)]
    ])

    T = np.eye(4)
    T[:3, :3] = R
    T[:3, 3] = row[1:4]
    return T


G = [pose_matrix(row) for row in gt]
E = [pose_matrix(row) for row in est]

lengths = range(100, 801, 100)
step = 10
results = []

for length in lengths:
    trans_errors = []
    rot_errors = []

    for start in range(0, len(gt), step):
        distances = np.linalg.norm(
            gt[start+1:, 1:4] - gt[start:-1, 1:4], axis=1
        )
        cumulative = np.concatenate(([0.0], np.cumsum(distances)))

        candidates = np.where(cumulative >= length)[0]
        if len(candidates) == 0:
            continue

        end = start + candidates[0]
        if end >= len(gt):
            continue

        gt_relative = np.linalg.inv(G[start]) @ G[end]
        est_relative = np.linalg.inv(E[start]) @ E[end]

        error = np.linalg.inv(gt_relative) @ est_relative

        trans = np.linalg.norm(error[:3, 3]) / length * 100

        R = error[:3, :3]
        angle = np.arccos(np.clip((np.trace(R)-1)/2, -1, 1))
        rot = np.degrees(angle) / length * 100

        trans_errors.append(trans)
        rot_errors.append(rot)

    if trans_errors:
        results.append((
            length,
            len(trans_errors),
            np.mean(trans_errors),
            np.mean(rot_errors)
        ))

print("\n===== KITTI-STYLE SEGMENT EVALUATION =====")
print("Length(m)  Segments  Translation(%)  Rotation(deg/100m)")
for length, count, trans, rot in results:
    print(f"{length:8d}  {count:8d}  {trans:14.4f}  {rot:18.4f}")

if results:
    print("\nOverall mean across segment lengths:")
    print("Translation:", round(np.mean([r[2] for r in results]), 4), "%")
    print("Rotation:", round(np.mean([r[3] for r in results]), 4),
          "degrees/100m")
else:
    print("No valid segments found.")
