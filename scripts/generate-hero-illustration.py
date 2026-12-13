"""GESHER public site hero: the Haifa pen illustration from the web mockup, cleaned and upscaled 2x.

Source: shared/brand/source/ChatGPT Image 6 июл. 2026 г., 11_41_56 (1).png, crop x 600-1400, y 70-362.
Steps: remove JPEG noise, Lanczos 2x, unsharp mask. Result 1600x584 WebP.
Usage: python3 scripts/generate-hero-illustration.py [output.webp]
Needs opencv-python and Pillow.
"""
import sys
from pathlib import Path

import cv2
from PIL import Image

sys.dont_write_bytecode = True

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / 'shared/brand/source/ChatGPT Image 6 июл. 2026 г., 11_41_56 (1).png'
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / 'apps/public_web/media/hero-haifa.webp'

src = cv2.imread(str(SRC))
crop = src[70:362, 600:1400]
clean = cv2.fastNlMeansDenoisingColored(crop, None, 3, 3, 7, 21)
up = cv2.resize(clean, None, fx=2, fy=2, interpolation=cv2.INTER_LANCZOS4)
blur = cv2.GaussianBlur(up, (0, 0), 1.4)
sharp = cv2.addWeighted(up, 1.7, blur, -0.7, 0)
img = Image.fromarray(cv2.cvtColor(sharp, cv2.COLOR_BGR2RGB))
OUT.parent.mkdir(parents=True, exist_ok=True)
img.save(OUT, quality=84, method=6)
print('saved', OUT, img.size)
