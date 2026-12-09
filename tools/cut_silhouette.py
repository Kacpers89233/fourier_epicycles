"""
Cut one object out of a photo and save it as a black silhouette on a white
background, ready for picture_reader.m.

The object is located by a rough outline (a polygon) given by the caller,
for example by Claude after looking at the photo. The script then:
  1. refines the rough outline with GrabCut (OpenCV),
  2. finds the exact edge from the colours of the object and the background,
  3. smooths the outline with a low-pass filter on its Fourier series,
  4. adds a white margin so the outline is always closed,
  5. saves the silhouette and, optionally, a preview with the outline drawn
     on the photo.

Usage:
  python tools/cut_silhouette.py PHOTO
      prints the photo size (polygon coordinates are in these pixels)
  python tools/cut_silhouette.py PHOTO POLYGON OUT.png [--overlay PREVIEW.png]
                                 [--smooth S]

POLYGON is a JSON list of [x, y] points in photo pixels, origin in the top
left corner, given inline or as a path to a .json file. Points lying on the
photo edge (within 3 px) mean "the object continues past the photo" and are
moved outside of it.

A summary is printed as JSON. "agreement" is the overlap (IoU) of the result
with the given polygon: a low value means the polygon missed the object.
"""

import argparse
import json
import os
import sys

import cv2
import numpy as np

WORK_SIZE = 700    # longest side of the image the segmentation runs on
OUT_SCALE = 3      # the silhouette is saved OUT_SCALE times larger than WORK_SIZE
MARGIN = 90        # white margin around the silhouette, in output pixels
EDGE_TOL = 3       # polygon points this close to the photo edge are pushed out


def disk(r):
    return cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1, 2 * r + 1))


def largest_solid(mask):
    """Keep the largest connected part of the mask and fill its holes."""
    n, labels, stats, _ = cv2.connectedComponentsWithStats(mask)
    if n < 2:
        return np.zeros_like(mask)
    keep = 1 + np.argmax(stats[1:, cv2.CC_STAT_AREA])
    part = np.where(labels == keep, 255, 0).astype(np.uint8)
    contours, _ = cv2.findContours(part, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    solid = np.zeros_like(mask)
    cv2.drawContours(solid, contours, -1, 255, -1)
    return solid


def outer_contour(mask):
    contours, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    return max(contours, key=cv2.contourArea)[:, 0].astype(float)


def smooth_contour(points, sigma):
    """
    Resample the closed outline evenly and remove its high frequencies, the
    same way the epicycles drop the high harmonics. The (2 - G) factor keeps
    fingertips and other sharp ends from shrinking.
    """
    closed = np.r_[points, points[:1]]
    step = np.hypot(*np.diff(closed, axis=0).T)
    dist = np.r_[0, np.cumsum(step)]
    n = max(int(dist[-1]), 16)
    t = np.arange(n) * dist[-1] / n
    z = np.interp(t, dist, closed[:, 0]) + 1j * np.interp(t, dist, closed[:, 1])
    freq = np.fft.fftfreq(n)
    gauss = np.exp(-2 * (np.pi * freq * sigma) ** 2)
    z = np.fft.ifft(np.fft.fft(z) * gauss * (2 - gauss))
    return np.c_[z.real, z.imag]


def fill_contour(points, shape):
    """Fill the outline with anti-aliased, sub-pixel accurate edges."""
    mask = np.zeros(shape, np.uint8)
    cv2.fillPoly(mask, [np.round(points * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)
    return mask


def load_photo(path):
    photo = cv2.imread(path, cv2.IMREAD_COLOR)
    if photo is None:
        sys.exit(f"Cannot read the photo: {path}")
    return photo


def load_polygon(arg):
    text = open(arg, encoding="utf-8").read() if os.path.isfile(arg) else arg
    poly = np.array(json.loads(text), dtype=float)
    if poly.ndim != 2 or poly.shape[1] != 2 or len(poly) < 3:
        sys.exit("POLYGON must be a JSON list of at least 3 [x, y] points")
    return poly


def cut(photo, polygon, smooth):
    h0, w0 = photo.shape[:2]
    scale = WORK_SIZE / max(h0, w0)
    interp = cv2.INTER_AREA if scale < 1 else cv2.INTER_CUBIC
    img = cv2.resize(photo, (round(w0 * scale), round(h0 * scale)), interpolation=interp)
    h, w = img.shape[:2]
    # Photos often have a thin dark frame; it must not be mistaken for the object.
    img = cv2.copyMakeBorder(img[4:-4, 4:-4], 4, 4, 4, 4, cv2.BORDER_REPLICATE)

    # Rough mask from the polygon. Points on the photo edge go out of the photo,
    # so the object is not cut off one pixel before the edge.
    pad = 40
    poly = polygon.copy()
    poly[poly[:, 0] <= EDGE_TOL, 0] = -1e4
    poly[poly[:, 1] <= EDGE_TOL, 1] = -1e4
    poly[poly[:, 0] >= w0 - 1 - EDGE_TOL, 0] = 1e4
    poly[poly[:, 1] >= h0 - 1 - EDGE_TOL, 1] = 1e4
    poly = np.clip(poly * scale, -pad, [w + pad, h + pad])
    rough = np.zeros((h + 2 * pad, w + 2 * pad), np.uint8)
    cv2.fillPoly(rough, [np.round(poly + pad).astype(np.int32)], 255)
    crop = lambda m: m[pad:-pad, pad:-pad]
    # "Surely the object": the inside of the polygon, 11 px away from its edge.
    # Thin parts (pins, cables) are thinner than that, so they keep a narrower
    # core instead (60% of their half-width); otherwise they could vanish when
    # their colour is close to the background.
    dist = cv2.distanceTransform(rough, cv2.DIST_L2, 5)
    half_width = cv2.dilate(dist, disk(15))
    sure_fg = crop(np.where(dist >= np.minimum(11, 0.6 * half_width), 255, 0)
                   .astype(np.uint8) & rough)
    # The result may go at most 7 px past the polygon: enough to fit the real
    # edge, too little to swallow a shadow next to the object.
    maybe = crop(cv2.dilate(rough, disk(7)))
    rough = crop(rough)
    if not rough.any():
        sys.exit("The polygon does not cover any part of the photo")

    # 1. GrabCut on a 2x enlarged image, seeded by the polygon.
    big = cv2.resize(img, (2 * w, 2 * h), interpolation=cv2.INTER_CUBIC)
    up = lambda m: cv2.resize(m, (2 * w, 2 * h), interpolation=cv2.INTER_NEAREST)
    gc = np.full((2 * h, 2 * w), cv2.GC_BGD, np.uint8)
    gc[up(maybe) > 0] = cv2.GC_PR_BGD
    gc[up(rough) > 0] = cv2.GC_PR_FGD
    gc[up(sure_fg) > 0] = cv2.GC_FGD
    cv2.setRNGSeed(0)
    cv2.grabCut(big, gc, None, np.zeros((1, 65)), np.zeros((1, 65)), 8,
                cv2.GC_INIT_WITH_MASK)
    seg = np.where((gc == cv2.GC_FGD) | (gc == cv2.GC_PR_FGD), 255, 0).astype(np.uint8)
    seg = largest_solid(seg)
    if not seg.any():
        sys.exit("Nothing was found inside the polygon")
    seg = cv2.resize(seg, (w, h), interpolation=cv2.INTER_AREA)

    # 2. Soft edge from colour: compare every pixel near the edge with the local
    #    colour of the object and of the background (in Lab, lightness counts less
    #    so shadows and highlights matter less than the hue).
    lab = cv2.cvtColor(img.astype(np.float32) / 255, cv2.COLOR_BGR2LAB)
    inside = (seg > 127).astype(np.uint8)
    fg = cv2.erode(inside, disk(5)).astype(np.float32)
    bg = 1 - cv2.dilate(inside, disk(5)).astype(np.float32)

    def local_mean(weight):
        norm = cv2.GaussianBlur(weight, (0, 0), 12) + 1e-6
        return np.dstack([cv2.GaussianBlur(lab[..., i] * weight, (0, 0), 12) / norm
                          for i in range(3)])

    F, B = local_mean(fg), local_mean(bg)
    wts = np.array([0.35, 1, 1], np.float32)
    D = (F - B) * wts
    alpha = (((lab - B) * wts * D).sum(2) / ((D * D).sum(2) + 1e-3)).clip(0, 1)
    alpha[~(cv2.dilate(seg, disk(4)) > 127)] = 0
    alpha[cv2.erode(seg, disk(4), borderValue=255) > 127] = 1

    # Threshold at OUT_SCALE x resolution; replicate the border so the edge of the
    # photo does not round the object off.
    p, K = 60, OUT_SCALE
    a = cv2.copyMakeBorder(alpha.astype(np.float32), p, p, p, p, cv2.BORDER_REPLICATE)
    a = cv2.GaussianBlur(cv2.resize(a, None, fx=K, fy=K, interpolation=cv2.INTER_CUBIC),
                         (0, 0), 3)
    mask = largest_solid(np.where(a > 0.5, 255, 0).astype(np.uint8))
    mask = largest_solid(cv2.morphologyEx(mask, cv2.MORPH_OPEN, disk(7)))

    # 3. Smooth the outline, cut it back to the photo and add the white margin.
    mask = fill_contour(smooth_contour(outer_contour(mask), smooth), mask.shape)
    mask = mask[p * K:-p * K, p * K:-p * K]
    mask = cv2.copyMakeBorder(mask, MARGIN, MARGIN, MARGIN, MARGIN,
                              cv2.BORDER_CONSTANT, value=0)
    mask = largest_solid(np.where(mask > 127, 255, 0).astype(np.uint8))
    # A light second pass rounds the corners where the photo crops the object.
    outline = smooth_contour(outer_contour(mask), 5)
    silhouette = fill_contour(outline, mask.shape)

    # Agreement with the polygon, compared in work resolution.
    res = cv2.resize(silhouette[MARGIN:-MARGIN, MARGIN:-MARGIN], (w, h),
                     interpolation=cv2.INTER_AREA) > 127
    agreement = float((res & (rough > 0)).sum() / max((res | (rough > 0)).sum(), 1))

    # Preview: the outline (green) and the given polygon (red) on the photo.
    preview = cv2.resize(img, (w * K, h * K), interpolation=cv2.INTER_CUBIC)
    preview = cv2.copyMakeBorder(preview, MARGIN, MARGIN, MARGIN, MARGIN,
                                 cv2.BORDER_CONSTANT, value=(255, 255, 255))
    preview = cv2.convertScaleAbs(preview, alpha=1.3, beta=30)
    red = np.round((polygon * scale * K + MARGIN) * 16).astype(np.int32)
    cv2.polylines(preview, [red], True, (0, 0, 255), 2, cv2.LINE_AA, 4)
    cv2.polylines(preview, [np.round(outline * 16).astype(np.int32)], True,
                  (0, 200, 0), 3, cv2.LINE_AA, 4)

    return 255 - silhouette, preview, agreement


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("photo")
    ap.add_argument("polygon", nargs="?", help="JSON list of [x, y] points or a .json file")
    ap.add_argument("out", nargs="?", help="output PNG, e.g. contours/glove.png")
    ap.add_argument("--overlay", help="save a preview with the outline drawn on the photo")
    ap.add_argument("--smooth", type=float, default=22,
                    help="outline smoothing in output pixels (default 22, 0 = none)")
    args = ap.parse_args()

    photo = load_photo(args.photo)
    h0, w0 = photo.shape[:2]
    if args.polygon is None:
        print(json.dumps({"photo_size": [w0, h0]}))
        return
    if args.out is None:
        sys.exit("Give the output PNG path after the polygon")

    image, preview, agreement = cut(photo, load_polygon(args.polygon), args.smooth)

    os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
    # Saved as RGB, because picture_reader.m calls rgb2gray.
    cv2.imwrite(args.out, cv2.cvtColor(image, cv2.COLOR_GRAY2BGR))
    if args.overlay:
        os.makedirs(os.path.dirname(os.path.abspath(args.overlay)), exist_ok=True)
        cv2.imwrite(args.overlay, preview)

    black = image < 128
    print(json.dumps({
        "photo_size": [w0, h0],
        "output": args.out,
        "output_size": [image.shape[1], image.shape[0]],
        "overlay": args.overlay,
        "black_parts": cv2.connectedComponents(black.astype(np.uint8))[0] - 1,
        "agreement": round(agreement, 3),
        "warning": None if agreement >= 0.85 else
                   "the result differs a lot from the polygon, check the preview",
    }))


if __name__ == "__main__":
    main()
