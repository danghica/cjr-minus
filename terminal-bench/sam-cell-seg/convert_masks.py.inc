import argparse
import json
from pathlib import Path

import cv2
import numpy as np
import pandas as pd
import torch
from mobile_sam import SamPredictor, sam_model_registry

def proposal(predictor, bbox):
    masks, confidence, _ = predictor.predict(box=bbox, multimask_output=True)
    return masks[int(np.argmax(confidence))]

def polygon_for(mask, claimed):
    available = np.ascontiguousarray(mask & ~claimed, dtype=np.uint8)
    contours, _ = cv2.findContours(available, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    for polygon in sorted(contours, key=cv2.contourArea, reverse=True):
        if len(polygon) < 3 or cv2.contourArea(polygon) == 0:
            continue
        rendered = np.zeros_like(available)
        cv2.fillPoly(rendered, [polygon], 1)
        rendered = rendered.astype(bool)
        if not np.any(rendered & claimed):
            return polygon.reshape(-1, 2), rendered
    raise ValueError("MobileSAM did not provide a contiguous nonoverlapping mask")

def main():
    parser = argparse.ArgumentParser()
    for arg in ("weights_path", "output_path", "rgb_path", "csv_path"):
        parser.add_argument("--" + arg, type=Path, required=True)
    args = parser.parse_args()
    rgb = cv2.imread(str(args.rgb_path), cv2.IMREAD_COLOR)
    if rgb is None:
        raise ValueError(f"Cannot read {args.rgb_path}")
    rgb = cv2.cvtColor(rgb, cv2.COLOR_BGR2RGB)
    metadata = pd.read_csv(args.csv_path)
    torch.set_num_threads(2)
    model = sam_model_registry["vit_t"](checkpoint=str(args.weights_path))
    model.eval().to("cpu")
    predictor = SamPredictor(model)
    with torch.inference_mode():
        predictor.set_image(rgb)
        claimed = np.zeros(rgb.shape[:2], dtype=bool)
        for i, row in metadata.iterrows():
            box = row[["xmin", "ymin", "xmax", "ymax"]].to_numpy(np.float32)
            mask = proposal(predictor, box)
            polygon, pixels = polygon_for(mask, claimed)
            claimed |= pixels
            xs, ys = polygon.T
            metadata.loc[i, ["xmin", "ymin", "xmax", "ymax"]] = (
                xs.min(), ys.min(), xs.max(), ys.max()
            )
            metadata.at[i, "coords_x"] = json.dumps(xs.tolist(), separators=(",", ":"))
            metadata.at[i, "coords_y"] = json.dumps(ys.tolist(), separators=(",", ":"))
    target = args.output_path
    if target.is_dir() or target.suffix.lower() != ".csv":
        target = target / args.csv_path.name
    target.parent.mkdir(parents=True, exist_ok=True)
    metadata.to_csv(target, index=False)

if __name__ == "__main__":
    main()
