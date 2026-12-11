from pathlib import Path
import sys

path = Path("/tmp/desktop.ppm")
try:
    magic, resolution, maximum, pixels = path.read_bytes().split(b"\n", 3)
    width, height = map(int, resolution.split())
    if magic != b"P6" or maximum != b"255" or len(pixels) != 3 * width * height:
        sys.exit(1)
except (OSError, ValueError):
    sys.exit(1)

# Program Manager has a large white workspace. The boot prompt and modal
# startup dialog are too small to cover this interior rectangle.
def row_slice(x, y, size):
    index = (y * width + x) * 3
    return pixels[index:index + size * 3]

left, right = width // 5, width * 4 // 5
top, bottom = height // 4, height * 7 // 10
white = 0
count = 0
for y in range(top, bottom, 4):
    strip = row_slice(left, y, right - left)
    for i in range(0, len(strip), 12):
        white += strip[i:i + 3] == b"\xff\xff\xff"
        count += 1
sys.exit(0 if count and white * 100 > count * 72 else 1)
