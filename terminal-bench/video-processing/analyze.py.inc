from collections import deque
import sys
import cv2
import numpy as np
import toml


GROUND_LEVELS = (.61, .625, .64, .647, .66, .675, .69)


def foot_contacts(frame, background, earlier, later):
    height, width = frame.shape[:2]
    difference = cv2.absdiff(frame, background).max(axis=2)
    difference[:round(.40 * height)] = 0
    difference[round(.73 * height):] = 0
    motion = np.maximum(cv2.absdiff(frame, earlier).max(axis=2),
                        cv2.absdiff(frame, later).max(axis=2))
    moving = cv2.dilate((motion > 20).astype(np.uint8), np.ones((17, 17), np.uint8))
    foreground = (difference > 33).astype(np.uint8) & moving
    foreground = cv2.morphologyEx(foreground, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    foreground = cv2.morphologyEx(foreground, cv2.MORPH_CLOSE, np.ones((13, 13), np.uint8))
    count, _, boxes, centers = cv2.connectedComponentsWithStats(foreground)
    candidates = sorted(
        (i for i in range(1, count) if boxes[i, cv2.CC_STAT_AREA] >= 0.0004 * width * height),
        key=lambda i: -boxes[i, cv2.CC_STAT_AREA],
    )
    bases = boxes[:, cv2.CC_STAT_TOP] + boxes[:, cv2.CC_STAT_HEIGHT]
    for ground in GROUND_LEVELS:
        index = next((i for i in candidates if bases[i] >= ground * height), None)
        yield None if index is None else float(centers[index][0])


def crossings(contacts, width, strict):
    hurdle = width * .51
    matches = []
    for i, ((takeoff, before), (land, after)) in enumerate(zip(contacts, contacts[1:])):
        duration = land - takeoff
        displacement = abs(after - before)
        if (not 4 <= duration <= 30 or displacement < .12 * width
                or not min(before, after) <= hurdle <= max(before, after)
                or displacement / duration > .10 * width):
            continue
        direction = 1 if after > before else -1
        left = contacts[max(0, i - 3):i]
        right = contacts[i + 2:i + 5]
        entering = sum(1 for n, x in left if takeoff - n <= 5 and (before - x) * direction > 1)
        leaving = sum(1 for n, x in right if n - land <= 5 and (x - after) * direction > 1)
        if strict and not (entering and leaving):
            continue
        matches.append((min(entering, leaving), entering + leaving, displacement, takeoff, land))
    return matches


def jump_frames(path):
    stream = cv2.VideoCapture(path)
    try:
        ok, background = stream.read()
        if not ok:
            raise ValueError("Could not read the first video frame")
        _, width = background.shape[:2]
        contacts = [[] for _ in GROUND_LEVELS]
        buffered = deque([background] * 4, maxlen=7)
        frame_index = -3
        while True:
            ok, frame = stream.read()
            if not ok:
                break
            buffered.append(frame)
            frame_index += 1
            if len(buffered) < 7:
                continue
            for found, center in zip(contacts, foot_contacts(buffered[3], background, buffered[0], buffered[-1])):
                if center is not None:
                    found.append((frame_index, center))
    finally:
        stream.release()

    nominal = contacts[GROUND_LEVELS.index(.66)]
    matches = crossings(nominal, width, strict=True)
    if not matches:
        matches = [match for series in contacts for match in crossings(series, width, strict=True)]
    if not matches:
        matches = [match for series in contacts for match in crossings(series, width, strict=False)]
    if not matches:
        raise ValueError("Could not find an airborne interval crossing the hurdle")
    _, _, _, takeoff, land = max(matches)
    return takeoff, land


def main():
    takeoff, land = jump_frames(sys.argv[1])
    with open("/app/output.toml", "w", encoding="utf-8") as output:
        toml.dump({
            "jump_takeoff_frame_number": takeoff,
            "jump_land_frame_number": land,
        }, output)


if __name__ == "__main__":
    main()
