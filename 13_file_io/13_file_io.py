"""13 File I/O: Python companion (open, csv, pandas, pickle, json, pathlib)."""
import json
import pickle
import shutil
import tempfile
from io import StringIO
from pathlib import Path

import pandas as pd
from sklearn.datasets import load_iris

work = Path(tempfile.mkdtemp())

# ---- 1. Plain text ----
(work / "notes.txt").write_text("first line\nsecond line\nthird line\n")
lines = (work / "notes.txt").read_text().splitlines()
print(lines, len(lines))
with open(work / "notes.txt", "a") as f:
    f.write("appended line\n")
with open(work / "notes.txt") as f:         # iterating a file reads line by line
    for line in f:
        print("->", line.rstrip())

# ---- 2-4. CSV ----
iris = load_iris(as_frame=True).frame
iris.to_csv(work / "iris.csv", index=False)               # R: write.csv(row.names = FALSE)
iris2 = pd.read_csv(work / "iris.csv")
iris2.info()
iris.head().to_csv(work / "iris.tsv", sep="\t", index=False)
print(pd.read_csv(work / "iris.tsv", sep="\t", nrows=2))
txt = "id,name,score\n1,Asha,91\n2,Ravi,NA\n3,Meera,85"
print(pd.read_csv(StringIO(txt)))                         # R: read.csv(text = txt)
print(pd.read_csv(StringIO("x\n1\n2\nthree"))["x"].tolist())   # no error, becomes strings
print(pd.to_numeric(pd.Series(["1", "2", "three"]), errors="coerce").tolist())

# ---- 5. Python's own formats ----
with open(work / "iris.pkl", "wb") as f:                   # R: saveRDS
    pickle.dump(iris, f)
with open(work / "iris.pkl", "rb") as f:
    print(pickle.load(f).equals(iris))
iris.to_pickle(work / "iris2.pkl")
print(repr({"a": [1, 2, 3], "b": "hello"}))               # R: dput

# ---- 6. JSON ----
people = pd.DataFrame({"name": ["Asha", "Ravi"], "age": [28, 34]})
people.to_json(work / "people.json", orient="records", indent=2)
print(pd.read_json(work / "people.json"))
nested = json.loads('{"user": {"id": 7, "tags": ["r", "python"]}, "active": true}')
print(nested["user"]["tags"], json.dumps({"a": 1, "b": {"c": "x"}}))

# ---- 7. Files and folders ----
print(sorted(p.name for p in work.iterdir()))
print(sorted(p.name for p in work.glob("*.csv")))
p = work / "notes.txt"
print(p.exists(), p.stat().st_size, p.name, p.suffix, p.stem)
shutil.copy(p, work / "notes_copy.txt")
(work / "notes_copy.txt").rename(work / "notes_moved.txt")
(work / "notes_moved.txt").unlink()

# ---- 8. Many files ----
iris["species"] = load_iris().target_names[iris["target"]]
for sp, part in iris.groupby("species"):
    part.to_csv(work / f"part_{sp}.csv", index=False)
combined = pd.concat(pd.read_csv(f) for f in sorted(work.glob("part_*.csv")))
print(combined["species"].value_counts())

# ---- 9. Other formats: pd.read_excel, pd.read_parquet, pd.read_sql, pd.read_stata, pd.read_spss
shutil.rmtree(work)
