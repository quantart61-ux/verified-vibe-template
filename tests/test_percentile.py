import math

import pytest

from vibe_template import percentile


def test_exact_known_values():
    data = [1.0, 2.0, 3.0, 4.0]
    assert percentile(data, 0.0) == 1.0
    assert percentile(data, 0.25) == 1.75
    assert percentile(data, 0.5) == 2.5
    assert percentile(data, 1.0) == 4.0


def test_unsorted_input_and_input_not_modified():
    data = [3.0, 1.0, 2.0]
    assert percentile(data, 0.5) == 2.0
    assert data == [3.0, 1.0, 2.0]


def test_single_value():
    assert percentile([7.5], 0.3) == 7.5


def test_extremes_do_not_overflow():
    big = 1.7e308
    assert percentile([-big, big], 0.5) == 0.0


@pytest.mark.parametrize("bad", [math.nan, math.inf, -math.inf])
def test_rejects_non_finite_values(bad):
    with pytest.raises(ValueError, match="non-finite"):
        percentile([1.0, bad, 2.0], 0.5)


@pytest.mark.parametrize("q", [-0.01, 1.01, math.nan])
def test_rejects_q_out_of_range(q):
    with pytest.raises(ValueError, match="q must be"):
        percentile([1.0, 2.0], q)


def test_rejects_empty():
    with pytest.raises(ValueError, match="empty"):
        percentile([], 0.5)
