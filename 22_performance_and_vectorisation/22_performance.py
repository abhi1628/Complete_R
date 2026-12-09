"""22 Performance: Python companion (NumPy vectorisation, timeit, cProfile, pandas, multiprocessing)."""
import cProfile
import io
import pstats
import sys
import time
from concurrent.futures import ThreadPoolExecutor

import numpy as np
import pandas as pd

rng = np.random.default_rng(1)
x = rng.random(1_000_000)


def time_it(label, fn):
    t0 = time.perf_counter()
    fn()
    print(f"{label:<38} {time.perf_counter() - t0:7.3f} s")


# ---- 1. Loop vs vectorised ----
def loop_sum_sq(v):
    s = 0.0
    for e in v:
        s += e * e
    return s


time_it("for loop over NumPy array", lambda: loop_sum_sq(x))
time_it("vectorised np.sum(x**2)", lambda: np.sum(x ** 2))
time_it("np.dot (BLAS)", lambda: x @ x)

# ---- 2. Growing vs preallocating: list.append is fine in Python, np.append is not ----
m = 20_000


def grow_numpy(n):
    arr = np.array([])
    for i in range(n):
        arr = np.append(arr, i * i)      # copies the whole array every time, like R's c()
    return arr


time_it("np.append in a loop", lambda: grow_numpy(m))
time_it("list.append then np.array", lambda: np.array([i * i for i in range(m)]))
time_it("vectorised np.arange(m)**2", lambda: np.arange(m) ** 2)

# ---- 3. Vectorised helpers ----
v = rng.integers(-5, 6, 20)
print(np.maximum(v, 0), np.cumsum(v), np.digitize([1.5, 3.2], [0, 1, 2, 3]), np.bincount([1, 2, 2, 5]))

# ---- 4. Fast tools ----
m1 = rng.random((10_000, 100))
time_it("np.apply_along_axis(mean)", lambda: np.apply_along_axis(np.mean, 0, m1))
time_it("m.mean(axis=0)", lambda: m1.mean(axis=0))

# ---- 6. Profiling ----
pr = cProfile.Profile()
pr.enable()
for _ in range(20):
    np.sort(rng.random(100_000))
pr.disable()
s = io.StringIO()
pstats.Stats(pr, stream=s).sort_stats("cumulative").print_stats(3)
print(s.getvalue().splitlines()[0])

# ---- 7. Memory ----
print(x.nbytes / 1e6, "MB", (x * 100).astype(np.int32).nbytes / 1e6, "MB", sys.getsizeof([0.0] * 1000), "bytes")

# ---- 8. pandas groupby (R: data.table / dplyr) ----
N = 2_000_000
df = pd.DataFrame({"id": rng.integers(1, 10_001, N), "grp": rng.choice(list("abcde"), N), "value": rng.normal(size=N)})
time_it("pandas groupby mean", lambda: df.groupby("grp")["value"].mean())
print(df[df.value > 2].groupby("grp").size())
df["z"] = df.groupby("grp")["value"].transform(lambda s: (s - s.mean()) / s.std()).round(3)
print(df.head(3))
# Polars and DuckDB are the Python counterparts of data.table for very large data.


# ---- 9. Parallel ----
def slow(i):
    time.sleep(0.05)
    return i * i


time_it("sequential, 8 tasks", lambda: [slow(i) for i in range(8)])
with ThreadPoolExecutor(2) as ex:   # ProcessPoolExecutor for CPU-bound work
    time_it("ThreadPoolExecutor, 2 workers", lambda: list(ex.map(slow, range(8))))
