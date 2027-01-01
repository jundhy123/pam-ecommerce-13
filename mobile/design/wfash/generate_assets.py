"""Separate the supplied WFASH logo into transparent animation layers.

Run with Python, Pillow, NumPy and OpenCV from this directory.
"""
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
SOURCE = HERE / "logo_original.png"
OUTPUT = HERE.parents[1] / "assets" / "wfash_splash"
OUTPUT.mkdir(parents=True, exist_ok=True)

rgb = np.asarray(Image.open(SOURCE).convert("RGB"))
gray = cv2.cvtColor(rgb, cv2.COLOR_RGB2GRAY)
count, labels, stats, _ = cv2.connectedComponentsWithStats(
    (gray > 90).astype("uint8")
)

# Component bounding boxes in the supplied 1254 px image.
layers = {
    "ribbon": [(224, 440)],
    "hanger": [(391, 233)],
    "sparkle": [(932, 327)],
    "wordmark": [(203, 826), (458, 826), (587, 830), (782, 824), (940, 826)],
}
boxes = {
    "ribbon": (220, 436, 1033, 764),
    "hanger": (387, 229, 870, 460),
    "sparkle": (928, 323, 1038, 434),
    "wordmark": (199, 820, 1047, 945),
}
for name, points in layers.items():
    ids = [
        i for i in range(1, count)
        if (int(stats[i, cv2.CC_STAT_LEFT]), int(stats[i, cv2.CC_STAT_TOP])) in points
    ]
    if len(ids) != len(points):
        raise ValueError(f"Unexpected logo geometry for {name}")
    mask = cv2.dilate(np.isin(labels, ids).astype("uint8"), np.ones((5, 5), np.uint8))
    alpha = np.clip((gray.astype(float) - 35) / 95, 0, 1) * mask
    rgba = np.dstack((rgb, np.rint(alpha * 255).astype("uint8")))
    Image.fromarray(rgba, "RGBA").crop(boxes[name]).save(OUTPUT / f"{name}.png")
