"""Execute every R notebook in the repository with the IRkernel and report failures.

Usage (from the repository root): python tools/run_notebooks.py [--write]
--write saves the executed outputs back into the notebooks.
"""
import sys
from pathlib import Path

import nbformat
from nbclient import NotebookClient

root = Path(__file__).resolve().parent.parent
write = "--write" in sys.argv
failed = []
for path in sorted(root.glob("[0-9][0-9]_*/*.ipynb")):
    nb = nbformat.read(path, as_version=4)
    try:
        NotebookClient(nb, timeout=300, kernel_name="ir", resources={"metadata": {"path": str(path.parent)}}).execute()
        print(f"ok    {path.relative_to(root)}")
        if write:
            nbformat.write(nb, path)
    except Exception as e:  # noqa: BLE001
        failed.append(path)
        print(f"FAIL  {path.relative_to(root)}: {str(e).splitlines()[0]}")
sys.exit(1 if failed else 0)
