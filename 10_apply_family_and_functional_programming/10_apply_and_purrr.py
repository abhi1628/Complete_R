"""10 Functional programming: Python companion (comprehensions, map, functools, itertools)."""
import functools
import math
import operator
import statistics
from itertools import accumulate, starmap

import numpy as np
import pandas as pd

scores = {"maths": [90, 85, 70], "science": [88, 95, 60], "art": [75, 80, 85]}

# ---- 1-3. lapply / sapply / vapply ----
print({k: statistics.mean(v) for k, v in scores.items()})               # lapply
print(pd.Series({k: statistics.mean(v) for k, v in scores.items()}))    # sapply (named vector)
print(pd.DataFrame({k: [min(v), max(v)] for k, v in scores.items()}, index=["min", "max"]))

# ---- 4. apply over a matrix ----
m = np.arange(1, 7).reshape(2, 3, order="F")
print(m.sum(axis=1), m / m.sum(axis=0))

# ---- 5. mapply / Map ----
print(list(map(pow, range(1, 5), range(4, 0, -1))))
print(list(starmap(lambda x, times: [x] * times, zip([3, 2, 1], [1, 2, 3]))))
print([f"{k}: {statistics.mean(v):.1f}" for k, v in scores.items()])

# ---- 6. tapply -> groupby ----
cars = pd.DataFrame({"mpg": [21, 22.8, 18.7, 18.1, 14.3, 24.4], "cyl": [6, 4, 8, 6, 8, 4]})
print(cars.groupby("cyl")["mpg"].mean())

# ---- 7. outer, reduce, filter, find ----
print(np.add.outer(np.arange(1, 4), np.arange(1, 5)))
print(functools.reduce(operator.mul, range(1, 6)))
print(functools.reduce(lambda a, b: b + a, "stressed"))
print(list(accumulate(range(1, 6))))
print(list(filter(lambda x: x % 2 == 0, range(1, 11))))
vals = [1, 5, 2, 7]
print(next(x for x in vals if x > 3), next(i for i, x in enumerate(vals) if x > 3))
print(pd.concat([pd.DataFrame({"a": [i]}) for i in (1, 2, 3)], ignore_index=True))
frames = [pd.DataFrame({"id": [1, 2, 3], "a": [1, 2, 3]}), pd.DataFrame({"id": [1, 2, 3], "b": [4, 5, 6]}),
          pd.DataFrame({"id": [2, 3], "c": [7, 8]})]
print(functools.reduce(lambda x, y: x.merge(y, on="id"), frames))

# ---- 8. purrr-style helpers ----
print([chr(96 + i) for i in range(1, 4)])                       # map_chr
print({k: all(x > 65 for x in v) for k, v in scores.items()})   # map_lgl
print([x for x in range(1, 11) if x % 3 == 0])                  # keep
print([x for x in [1, None, 3] if x is not None])               # compact


def safely(f):
    def wrapped(*a):
        try:
            return {"result": f(*a), "error": None}
        except Exception as e:  # noqa: BLE001
            return {"result": None, "error": e}
    return wrapped


print([r["result"] for r in map(safely(math.log), [10, "a", 100])])

# ---- 9. Partial application and composition ----
add5 = functools.partial(operator.add, 5)
print(add5(10))


def compose(*fs):
    return functools.reduce(lambda f, g: lambda x: g(f(x)), fs)


print(compose(lambda x: [v ** 2 for v in x], sum)([1, 2, 3]))
