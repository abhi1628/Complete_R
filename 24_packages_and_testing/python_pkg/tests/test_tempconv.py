import math

import pytest

from tempconv import Temperature, c_to_f, classify_temp, f_to_c, to_kelvin


def test_known_conversions():
    assert c_to_f(0) == 32
    assert c_to_f(100) == 212
    assert f_to_c(-40) == -40
    assert to_kelvin(0) == pytest.approx(273.15)
    assert to_kelvin(32, unit="F") == pytest.approx(273.15)


@pytest.mark.parametrize("x", [-10, 0, 37.5, 100])
def test_round_trip(x):
    assert f_to_c(c_to_f(x)) == pytest.approx(x)


def test_errors():
    with pytest.raises(TypeError, match="must be numeric"):
        c_to_f("hot")
    with pytest.raises(ValueError, match="absolute zero"):
        to_kelvin(-300)
    with pytest.raises(ValueError, match="should be one of"):
        to_kelvin(1, unit="K")


def test_nan_passes_through():
    assert math.isnan(c_to_f(float("nan")))


def test_classify_and_print():
    assert [classify_temp(v) for v in (-5, 0, 14.9, 15, 30)] == ["freezing", "cold", "cold", "mild", "hot"]
    assert str(Temperature(21.5)) == "21.5°C"
