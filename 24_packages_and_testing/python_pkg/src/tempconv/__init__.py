"""Temperature conversion helpers (Python twin of the R package tempconv)."""
from __future__ import annotations

from dataclasses import dataclass

__all__ = ["c_to_f", "f_to_c", "to_kelvin", "classify_temp", "Temperature"]


def _check_numeric(x, name):
    if isinstance(x, bool) or not isinstance(x, (int, float)):
        raise TypeError(f"`{name}` must be numeric")


def c_to_f(c: float) -> float:
    """Convert Celsius to Fahrenheit."""
    _check_numeric(c, "c")
    return c * 9 / 5 + 32


def f_to_c(f: float) -> float:
    """Convert Fahrenheit to Celsius."""
    _check_numeric(f, "f")
    return (f - 32) * 5 / 9


def to_kelvin(x: float, unit: str = "C") -> float:
    """Convert Celsius or Fahrenheit to kelvin."""
    if unit not in ("C", "F"):
        raise ValueError("unit should be one of 'C', 'F'")
    k = (x if unit == "C" else f_to_c(x)) + 273.15
    if k < 0:
        raise ValueError("temperature below absolute zero")
    return k


def classify_temp(c: float) -> str:
    """Return freezing, cold, mild or hot."""
    for limit, label in ((0, "freezing"), (15, "cold"), (28, "mild")):
        if c < limit:
            return label
    return "hot"


@dataclass
class Temperature:
    value: float
    unit: str = "C"

    def __str__(self):
        return f"{self.value}°{self.unit}"
