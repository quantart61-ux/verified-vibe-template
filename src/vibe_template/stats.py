"""A small function worth testing: it must reject bad input, never return a wrong number."""

import math


def percentile(values, q):
    """Return the q-quantile of values, 0 <= q <= 1, with linear interpolation
    between closest ranks (numpy's default "linear" method).

    Raises ValueError for empty input, NaN/Inf in values, or q outside [0, 1].
    All input is validated before sorting: NaN breaks the ordering sort relies on.
    """
    q = float(q)
    if not math.isfinite(q) or q < 0.0 or q > 1.0:
        raise ValueError(f"q must be in [0, 1], got {q!r}")
    data = [float(v) for v in values]
    if not data:
        raise ValueError("values must not be empty")
    for v in data:
        if not math.isfinite(v):
            raise ValueError(f"non-finite value: {v!r}")
    data.sort()
    pos = q * (len(data) - 1)
    lo = math.floor(pos)
    hi = min(lo + 1, len(data) - 1)
    frac = pos - lo
    # (1 - f) * a + f * b cannot overflow for finite a, b (b - a can).
    return (1.0 - frac) * data[lo] + frac * data[hi]
