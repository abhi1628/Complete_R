"""24 Packages and testing: Python companion.

Uses the example package in ./python_pkg (src layout) and runs its pytest suite.
Run from the repository root: python 24_packages_and_testing/24_packages.py
"""
import importlib.metadata
import importlib.util
import subprocess
import sys
from pathlib import Path

here = Path(__file__).resolve().parent
pkg = here / "python_pkg"

# ---- 1. Using packages ----
# pip install pandas          (R: install.packages("dplyr"))
# pip install -e python_pkg   (editable install, R: devtools::load_all / install)
import json  # noqa: E402,F401  # R: library(jsonlite)

print(importlib.util.find_spec("numpy") is not None)       # R: requireNamespace()
print(importlib.metadata.version("numpy"))                 # R: packageVersion()
print(sys.path[:2])                                        # R: .libPaths()

# ---- 2. Use the example package without installing it ----
sys.path.insert(0, str(pkg / "src"))
import tempconv  # noqa: E402

print(tempconv.__all__)                                    # R: ls("package:tempconv")
print([tempconv.c_to_f(c) for c in (0, 37, 100)], tempconv.to_kelvin(98.6, unit="F"))
print([tempconv.classify_temp(c) for c in (-3, 10, 24, 40)], str(tempconv.Temperature(21.5)))
print(tempconv._check_numeric.__name__, "is private by convention (leading underscore)")

# ---- 3. Run the tests (R: testthat::test_dir / devtools::test) ----
result = subprocess.run([sys.executable, "-m", "pytest", "-q", str(pkg / "tests"), "-p", "no:cacheprovider"],
                        cwd=pkg, capture_output=True, text=True)
print(result.stdout.strip().splitlines()[-1])
sys.exit(result.returncode)
