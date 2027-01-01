"""Cut the supplied character sheet into transparent PNGs.

Requires Pillow, NumPy and OpenCV. Coordinates refer to the 1312 × 1199 sheet.
The original sheet remains the source of truth for the artwork.
"""
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
OUT = HERE.parents[1] / "assets" / "mascot"
sheet = np.asarray(Image.open(HERE / "mascot_sheet.png").convert("RGB"))

regions = {
    "signature": {"fashion_panther": (46, 29, 408, 450)},
    "expressions": {
        "normal": (388, 45, 535, 186), "happy": (548, 40, 695, 185),
        "wink": (707, 44, 854, 185), "angry": (861, 40, 1008, 185),
        "surprised": (1018, 39, 1155, 185),
        "sad": (388, 208, 537, 358), "shy": (550, 207, 705, 359),
        "confused": (712, 211, 856, 359), "cool": (868, 209, 1018, 358),
        "sleepy": (1029, 210, 1174, 359),
    },
    "outfits": {
        "casual": (12, 436, 169, 656), "streetwear": (152, 447, 303, 657),
        "sporty": (303, 428, 452, 657), "formal": (451, 425, 579, 656),
        "preppy": (582, 419, 715, 654), "techwear": (719, 412, 849, 653),
        "vintage": (852, 416, 977, 653), "hipster": (976, 422, 1096, 653),
        "summer": (1088, 417, 1197, 650), "winter": (1191, 416, 1312, 653),
        "luxury": (5, 678, 193, 881), "y2k": (185, 682, 329, 883),
        "minimalist": (336, 678, 473, 884), "anime": (479, 678, 617, 885),
        "gothic": (617, 678, 777, 885), "summer_vibes": (760, 678, 897, 885),
        "coquette": (897, 686, 1030, 886), "office": (1027, 687, 1163, 885),
        "relaxed": (1157, 687, 1312, 886),
    },
    "poses": {
        "headphones": (8, 939, 206, 1175), "jump": (205, 918, 371, 1181),
        "drink": (369, 918, 563, 1187), "rest": (561, 975, 794, 1165),
        "shopping": (758, 927, 985, 1186), "back": (965, 921, 1165, 1188),
    },
}

for category, items in regions.items():
    folder = OUT / category
    folder.mkdir(parents=True, exist_ok=True)
    for name, box in items.items():
        x1, y1, x2, y2 = box
        rgb = sheet[y1:y2, x1:x2].copy()
        gray = cv2.cvtColor(rgb, cv2.COLOR_RGB2GRAY)
        # Dark ink outlines identify the character against the pale sheet.
        ink = (gray < 110).astype("uint8") * 255
        ink = cv2.morphologyEx(ink, cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8))
        contours, _ = cv2.findContours(ink, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
        contours = sorted(contours, key=cv2.contourArea, reverse=True)
        if not contours:
            raise ValueError(f"No outline for {name}")
        largest = cv2.contourArea(contours[0])
        mask = np.zeros(gray.shape, dtype="uint8")
        for contour in contours:
            if cv2.contourArea(contour) >= largest * .08:
                cv2.drawContours(mask, [contour], -1, 255, cv2.FILLED)
        mask = cv2.GaussianBlur(mask, (3, 3), .55)
        rgba = np.dstack((rgb, mask))
        image = Image.fromarray(rgba, "RGBA")
        bounds = image.getbbox()
        if bounds:
            image = image.crop(bounds)
        image.save(folder / f"{name}.png", optimize=True)

# A contact sheet for browsing the exported assets.
font = ImageFont.truetype("C:/Windows/Fonts/arial.ttf", 18)
title_font = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 24)
cell_w, cell_h, columns = 180, 190, 6
height = sum(46 + ((len(items) + columns - 1) // columns) * cell_h
             for items in regions.values())
overview = Image.new("RGB", (columns * cell_w, height), "#f0edf9")
draw = ImageDraw.Draw(overview)
top = 0
for category, items in regions.items():
    draw.text((16, top + 8), category.title(), font=title_font, fill="#29223e")
    top += 46
    for index, name in enumerate(items):
        x, y = (index % columns) * cell_w, top + (index // columns) * cell_h
        image = Image.open(OUT / category / f"{name}.png").convert("RGBA")
        image.thumbnail((cell_w - 20, cell_h - 36), Image.Resampling.LANCZOS)
        overview.paste(image, (x + (cell_w - image.width) // 2, y), image)
        draw.text((x + 10, y + cell_h - 29), name, font=font, fill="#29223e")
    top += ((len(items) + columns - 1) // columns) * cell_h
overview.save(OUT / "overview.png", optimize=True)
