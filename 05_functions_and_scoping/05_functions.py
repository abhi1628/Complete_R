"""05 Functions and scoping: Python companion to 05_functions.R."""
import functools
import inspect
import statistics


# ---- 1. Defining and calling ----
def square(x):
    return x ** 2        # Python needs an explicit return (otherwise None)


print(square(4))
print([square(v) for v in range(1, 6)])   # not vectorised without NumPy


def safe_sqrt(x):
    if x < 0:
        return float("nan")
    return x ** 0.5


print(safe_sqrt(9), safe_sqrt(-1))


# ---- 2. Arguments ----
def greet(name, greeting="Hello", punct="!"):
    return f"{greeting}, {name}{punct}"


print(greet("Asha"), greet("Asha", greeting="Hi"), greet(punct="?", name="Ravi"))
print(inspect.signature(greet))           # R: args(greet)


def area(w, h=None):                      # R: missing(h)
    if h is None:
        h = w
    return w * h


print(area(3), area(3, 4))


# ---- 3. *args and **kwargs (R: ...) ----
def my_sum(*args, **kwargs):
    print("received", len(args) + len(kwargs), "arguments named", list(kwargs))
    return sum(args) + sum(kwargs.values())


print(my_sum(1, 2, 3), my_sum(a=1, b=2))


# ---- 4. Returning several values ----
def stats(x):
    return {"mean": statistics.mean(x), "sd": statistics.stdev(x), "n": len(x)}


print(stats([2, 4, 4, 4, 5, 5, 7, 9]))


# ---- 5. Evaluation is eager in Python ----
def lazy(a, b):
    print("only a is used:", a)


lazy(1, "an expression here is evaluated before the call, unlike R")


# Default values are evaluated once, at definition time: the mutable default trap
def append_bad(item, bucket=[]):          # noqa: B006
    bucket.append(item)
    return bucket


print(append_bad(1), append_bad(2))       # [1, 2] [1, 2]  surprise!


def append_good(item, bucket=None):
    bucket = [] if bucket is None else bucket
    bucket.append(item)
    return bucket


print(append_good(1), append_good(2))

# ---- 6. Scoping (LEGB: Local, Enclosing, Global, Built-in) ----
z = 10


def add_z(x):
    return x + z


def increment_global():
    global z                  # R: z <<- z + 1
    z += 1


print(add_z(5))
increment_global()
print(z)


# ---- 7. Closures ----
def make_counter():
    count = 0

    def counter():
        nonlocal count        # R: count <<- count + 1
        count += 1
        return count

    return counter


counter = make_counter()
counter()
counter()
print(counter())


def power_factory(exp):
    return lambda x: x ** exp


print(power_factory(3)(2))

# ---- 8. Lambdas and higher-order functions ----
print(list(map(lambda x: x * 10, range(1, 6))))


def compose(f, g):
    return lambda x: f(g(x))


print(compose(round, lambda v: v ** 0.5)(10))
print("-".join(["a", "b"]))                     # R: do.call(paste, ...)
from itertools import accumulate  # noqa: E402

print(list(accumulate(range(1, 6))))            # R: Reduce(`+`, 1:5, accumulate = TRUE)
print(functools.reduce(lambda a, b: a + b, range(1, 6)))


# ---- 9. Memoisation ----
@functools.cache
def fib(n):
    return 1 if n <= 2 else fib(n - 1) + fib(n - 2)


print(fib(50))


# ---- 10. Checking inputs ----
def bmi(weight, height):
    if not isinstance(weight, (int, float)) or height <= 0:
        raise TypeError("weight must be numeric and height positive")
    return weight / height ** 2


print(round(bmi(64, 1.67), 2))
try:
    bmi("64", 1.7)
except TypeError as e:
    print(e)


# ---- 11. Documenting: docstrings and type hints ----
def c_to_f(c: float) -> float:
    """Convert Celsius to Fahrenheit."""
    return c * 9 / 5 + 32


print([c_to_f(c) for c in (0, 37, 100)], c_to_f.__doc__)

# ---- 12. Functions are objects ----
fns = {"min": min, "max": max, "mean": statistics.mean}
print({k: f([3, 9, 1]) for k, f in fns.items()})
