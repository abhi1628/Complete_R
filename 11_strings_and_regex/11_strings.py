"""11 Strings and regex: Python companion (str methods and the re module)."""
import re
import textwrap
from collections import Counter

s = "R is a Language for Statistical Computing"

# ---- 1. Basics ----
print(len(s), s.upper(), s.lower())
print(s[:6])                               # R: substr(s, 1, 6)
s = "r" + s[1:]                            # strings are immutable in both languages
print(s.split(" "))
print("-".join(["a", "b"]), "+".join(["x", "y"]))
print("   padded   ".strip())
print(f"{3.14159:05.1f}|{'left':<6}|{7:3d}")
print([f"{v:05d}" for v in (1, 10, 100)])
print("hello"[::-1])
print(s.startswith("r is"), s.endswith("Computing"))
print([f"Name: {n}, Score: {v}" for n, v in zip(["Asha", "Ravi"], [91, 78])])
print(int("ff", 16), "aabbcc".translate(str.maketrans("abc", "xyz")))
print(ord("A"), "".join(map(chr, [72, 105])))

# ---- 2. Finding and replacing ----
emails = ["asha@example.com", "ravi.kumar@mail.org", "not-an-email", "meera@site.in"]
pattern = re.compile(r"^[\w.-]+@[\w.-]+\.[a-z]{2,}$")
print([bool(pattern.match(e)) for e in emails])       # R: grepl
print([e for e in emails if pattern.match(e)])        # R: grep(value = TRUE)
print([re.sub(r"@.*", "", e) for e in emails])        # R: sub
print(re.sub("[aeiou]", "_", "regular expression"))   # R: gsub
print(re.sub(r"(\w+)@(\w+)", r"\2 at \1", "user@host"))
print("a.b.c".replace(".", "-"))                       # R: fixed = TRUE
print(re.sub(r"(?<=\d)(?=(\d{3})+$)", ",", "1234567"))
text = "Order 66 shipped 3 items costing 1250.50 rupees"
print([float(x) for x in re.findall(r"\d+(?:\.\d+)?", text)])
print([bool(re.fullmatch(r"\d{4}-\d{2}-\d{2}", d)) for d in ("2026-12-09", "09/12/2026")])

# ---- 4. stringr equivalents ----
fruits = ["apple pie", "banana split", "cherry tart", "date loaf"]
print([len(f) for f in fruits], [f.title() for f in fruits], [f[:3] for f in fruits])
print(["an" in f for f in fruits], [f for f in fruits if re.match("^[ab]", f)])
print([f.count("a") for f in fruits])
print([f.replace("a", "A", 1) for f in fruits], [f.replace("a", "A") for f in fruits])
print(re.search(r"\d+", text).group(), re.findall(r"\d+", text))
print(["7".zfill(4), "42".zfill(4)])
print(" ".join("  too    many   spaces  ".split()))
print(textwrap.shorten("A very long sentence indeed", 12, placeholder="..."))
print(f"{fruits[0]} has {len(fruits[0])} characters")          # R: str_glue
print(sorted(["b10", "b2", "a1"], key=lambda v: (v[0], int(v[1:]))))
print(re.match(r".*\+(\d+)-(\d+)-(\d+)", "Phone: +91-98765-43210").groups())
print(textwrap.fill("R makes text wrapping easy when printing long paragraphs to the console.", 30))

# ---- 5. Practical examples ----
para = "the cat sat on the mat and the dog sat on the log"
print(Counter(para.split()).most_common(3))
messy = ["  john SMITH ", "MARY-jane o'neil", "ravi   kumar"]
print([" ".join(m.split()).title() for m in messy])
print([bool(re.fullmatch(r"[1-9]\d{5}", p)) for p in ("411001", "011001", "41100")])
print(re.sub(r"\d(?=(?:\D*\d){4})", "*", "4111 1111 1111 1234"))
abc = "abcdefghijklmnopqrstuvwxyz"
print("hello world".translate(str.maketrans(abc, abc[3:] + abc[:3])))
