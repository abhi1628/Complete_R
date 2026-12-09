"""07 Lists: Python companion. R named lists map to dict, unnamed lists to list."""
import pandas as pd

# ---- 1. Creating ----
list1 = [21.3, "apple", [1, 2, 3]]
person = {"name": "Asha", "age": 28, "skills": ["R", "SQL"],
          "address": {"city": "Pune", "pin": 411001}}
print(list1, len(person), list(person))

# ---- 2. Access ----
print({k: person[k] for k in ("name",)})   # R: person["name"]  (sub-list)
print(person["name"])                      # R: person[["name"]]
print(person["address"]["city"])           # R: person$address$city
print(person["skills"][1])                 # R: person[["skills"]][2]
print(person.get("missing"))               # R: person$missing is NULL; dict["missing"] raises KeyError

# ---- 3. Modifying ----
person["age"] = 29
person["email"] = "asha@example.com"
person["skills"].append("Python")          # in place! R would make a copy
del person["address"]
person["nickname"] = None
print(person)

# ---- 4. Iterating ----
for k, v in person.items():
    print(k, ":", v)
nums = {"a": range(1, 6), "b": [10, 20], "c": [100]}
print({k: sum(v) for k, v in nums.items()})   # R: sapply(nums, sum)

# ---- 5. Flattening ----
def flatten(x):
    for item in x:
        if isinstance(item, list):
            yield from flatten(item)
        else:
            yield item


nested = [1, [2, [3, 4]], 5]
print(list(flatten(nested)), [v * 10 for v in flatten(nested)])

# ---- 6. List of records -> DataFrame ----
records = [{"id": 1, "name": "Asha", "score": 91},
           {"id": 2, "name": "Ravi", "score": 78},
           {"id": 3, "name": "Meera", "score": 85}]
print(pd.DataFrame(records))
print(len([r for r in records if r["score"] > 80]))

# ---- 7. Useful operations ----
print({**{"a": 1, "b": 2}, **{"b": 3, "c": 4}})      # R: modifyList
print({"a": 1, "b": 2} | {"b": 3})                    # Python 3.9+
split = {}
for i, key in zip(range(1, 11), ["odd", "even"] * 5):
    split.setdefault(key, []).append(i)
print(split)                                          # R: split()
print(list(map(lambda x, y: x + y, [1, 2, 3], [4, 5, 6])))   # R: Map()

# ---- 8. Functions in a dict ----
import operator  # noqa: E402

ops = {"add": operator.add, "mul": operator.mul}
print(ops["mul"](6, 7))
