"""21 Environments and metaprogramming: Python companion (namespaces, ast, eval, inspect)."""
import ast
import inspect
import types

# ---- 1. Namespaces are dictionaries (R environments) ----
ns = types.SimpleNamespace()
ns.x, ns.y = 10, 20
print(vars(ns), ns.x, hasattr(ns, "z"))
print(list(globals())[:5])

# ---- 2. Function scopes ----
def f():
    local_var = 1
    print(locals())


f()

# ---- 3. Mutable shared objects ----
counter = {"count": 0}


def modify(d):
    d["count"] += 1


for _ in range(3):
    modify(counter)
print(counter["count"])

# ---- 4. Caller information ----
def caller_name():
    return inspect.stack()[1].function


def who_called_me():
    return caller_name()


print(who_called_me())

# ---- 5. Code as data: ast and compile/eval (R: quote, eval, parse) ----
tree = ast.parse("x * 2 + y", mode="eval")
print(ast.dump(tree.body, indent=1)[:120], "...")
print(eval(compile(tree, "<expr>", "eval"), {"x": 5, "y": 1}))
print(ast.unparse(tree))                                     # R: deparse


class SwapOp(ast.NodeTransformer):                           # R: expr[[1]] <- as.name("-")
    def visit_BinOp(self, node):
        self.generic_visit(node)
        if isinstance(node.op, ast.Add):
            node.op = ast.Sub()
        return node


tree2 = ast.fix_missing_locations(SwapOp().visit(tree))
print(ast.unparse(tree2), eval(compile(tree2, "<expr>", "eval"), {"x": 5, "y": 1}))

# ---- 6. Python has no substitute(): arguments are evaluated before the call.
# f-strings with = give a similar debugging label:
value = 2 + 3 * 4
print(f"{value=}")

# ---- 7. "Non-standard evaluation" in pandas is done with strings ----
import pandas as pd  # noqa: E402

df = pd.DataFrame({"mpg": [21, 32.4, 33.9, 18.7], "hp": [110, 66, 65, 175]})
threshold = 30
print(df.query("mpg > @threshold and hp < 70"))              # @ reads a Python variable

# ---- 8. Building functions programmatically ----
def make_fn(arg_name, body):
    ns = {}
    exec(f"def fn({arg_name}):\n    return {body}", ns)       # demo only: never exec user input
    return ns["fn"]


triple = make_fn("n", "n * 3")
print(triple(7), inspect.signature(triple))
