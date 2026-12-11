from fractions import Fraction


def dotproduct(left, right):
    """Return the sum of pairwise products of equal-length numeric vectors."""
    if len(left) != len(right):
        raise ValueError("vectors must have the same length")
    result = sum((Fraction(a) * Fraction(b) for a, b in zip(left, right)), Fraction(0))
    if any(isinstance(x, float) for vec in (left, right) for x in vec):
        return float(result)
    return int(result)
