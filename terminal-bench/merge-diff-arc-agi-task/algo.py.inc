def map(grid):
    palette = {}
    for i, row in enumerate(grid):
        for j, color in enumerate(row):
            if color:
                palette.setdefault((i + j) % PERIOD, color)
    return [[palette.get((i + j) % PERIOD, 0) for j in range(len(row))]
            for i, row in enumerate(grid)]
