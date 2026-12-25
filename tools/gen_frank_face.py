#!/usr/bin/env python3
"""La cara de Frank: el recorte de su lámina (docs/estilo/referencias/frank_a.jpg), con los párpados cerrados pintados donde van
los ojos (los ojos son de verdad, en 3D, y parpadean). Uso: gen_frank_face.py -> game/assets/faces/frank_cara.png"""
import os
import cv2, numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
im = cv2.imread(f"{ROOT}/docs/estilo/referencias/frank_a.jpg")
hole = np.zeros(im.shape[:2], np.uint8)
for x, y in ((229, 188), (323, 188)):
    cv2.ellipse(hole, (x, y), (25, 21), 0, 0, 360, 255, -1)
cv2.fillPoly(hole, [np.array([[245, 104], [292, 104], [294, 150], [286, 166], [262, 166], [250, 140]])], 255)  # El rulo pintado: los de verdad van encima.
im = cv2.inpaint(im, hole, 6, cv2.INPAINT_TELEA)
# Bigotes y grano: el relleno liso se vería de goma.
grain = cv2.GaussianBlur(np.random.default_rng(3).normal(0, 9, im.shape[:2]).astype(np.float32), (0, 0), 0.8)
im = np.clip(im + (grain * (cv2.GaussianBlur(hole, (0, 0), 2) / 255.0))[..., None], 0, 255).astype(np.uint8)
cut = im[110:320, 150:402]  # Lo mismo que usa frank_fur.gdshader.
cv2.imwrite(f"{ROOT}/game/assets/faces/frank_cara.png", cv2.resize(cut, (512, 424), interpolation=cv2.INTER_CUBIC))
