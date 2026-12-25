#!/usr/bin/env python3
"""Prepara la lámina de cuerpo entero de un personaje para vestirlo con ella (PaintedBody).

  python tools/gen_body.py kael        (necesita: opencv-python-headless, scipy, numpy)

Lee docs/estilo/referencias/<quien>_b.jpg y escribe game/assets/bodies/<quien>.jpg: el mismo dibujo, con el fondo tapado
por lo que tiene al lado, para que en los bordes del cuerpo no asome el gris del papel.
"""
import os, sys
import cv2, numpy as np
from scipy.ndimage import distance_transform_edt

# La capa se mueve sola (RibbonTail): va en su propio dibujo, recortada por su borde roto.
CAPES = {"varga": (1056, 158, 356, 672), "ilse": (1100, 150, 324, 368)}
# De quien no la lleva roja, el contorno a mano.
CAPE_LINE = {"ilse": [(1156, 195), (1200, 168), (1312, 166), (1370, 205), (1420, 342), (1372, 368), (1394, 494), (1262, 514), (1122, 498), (1158, 372), (1104, 337)]}
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.makedirs(f"{ROOT}/game/assets/bodies", exist_ok=True)
for who in sys.argv[1:]:
    img = cv2.imread(f"{ROOT}/docs/estilo/referencias/{who}_b.jpg")
    h, w = img.shape[:2]
    mask = np.zeros((h + 2, w + 2), np.uint8)
    soft = cv2.GaussianBlur(img, (0, 0), 0.7)
    grey = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY).astype(np.float32)
    rough = np.sqrt(np.maximum(cv2.blur(grey * grey, (15, 15)) - cv2.blur(grey, (15, 15)) ** 2, 0))
    for x in range(8, w - 8, 8):
        for y in range(8, h - 8, 8):
            # Solo se empieza en papel: claro, sin color y liso.
            px = soft[y, x].astype(int)
            if px.min() > 170 and np.ptp(px) < 16 and rough[y, x] < 1.3 and not mask[y + 1, x + 1]:
                cv2.floodFill(soft.copy(), mask, (x, y), 0, (2, 2, 2), (2, 2, 2), 4 | cv2.FLOODFILL_MASK_ONLY | (1 << 8))
    # Los huecos pequeños (entre los dedos), por el color del papel.
    paper = np.median(img[4:40, 4:40].reshape(-1, 3), axis=0)
    hole = (img.min(2) > 190) & (np.ptp(img.astype(int), axis=2) < 12) & (np.abs(img - paper).max(2) < 26)
    mask[1:-1, 1:-1] |= cv2.dilate(cv2.morphologyEx(hole.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3))), np.ones((5, 5)))
    figure = cv2.erode(1 - mask[1:-1, 1:-1], np.ones((7, 7)))
    at = distance_transform_edt(1 - figure, return_distances=False, return_indices=True)
    out = img[at[0], at[1]]
    out = np.where(figure[..., None] == 1, img, cv2.GaussianBlur(out, (0, 0), 1.5))
    cv2.imwrite(f"{ROOT}/game/assets/bodies/{who}.jpg", out, [cv2.IMWRITE_JPEG_QUALITY, 92])
    if who in CAPES:
        x, y, w_, h_ = CAPES[who]
        shape = cv2.erode((1 - mask[1:-1, 1:-1])[y:y + h_, x:x + w_], np.ones((3, 3)))
        # Lo que asoma y no es capa (hombros, piernas) no es rojo.
        b, g, r = [c.astype(int) for c in cv2.split(cv2.GaussianBlur(img, (0, 0), 1.2)[y:y + h_, x:x + w_])]
        if who in CAPE_LINE:
            line = np.zeros_like(mask[1:-1, 1:-1]); cv2.fillPoly(line, [np.array(CAPE_LINE[who], np.int32)], 1)
            shape &= line[y:y + h_, x:x + w_]
        else:
            shape &= cv2.morphologyEx(((r - b > 24) & (r > g * 1.35)).astype(np.uint8), cv2.MORPH_CLOSE, np.ones((9, 9)))
            shape &= 1 - cv2.dilate((img[y:y + h_, x:x + w_].min(2) > 105).astype(np.uint8), np.ones((5, 5)))  # El papel que se ve por los rotos.
        n, lb, st, _ = cv2.connectedComponentsWithStats(shape)
        shape = (lb == 1 + st[1:, 4].argmax()).astype(np.uint8)
        at = distance_transform_edt(1 - cv2.erode(shape, np.ones((3, 3))), return_distances=False, return_indices=True)
        cloth = img[y:y + h_, x:x + w_][at[0], at[1]]
        cv2.imwrite(f"{ROOT}/game/assets/bodies/{who}_cape.png", np.dstack([cloth, shape * 255]))
    print(who, "fondo", round(float(mask[1:-1, 1:-1].mean()), 2))
