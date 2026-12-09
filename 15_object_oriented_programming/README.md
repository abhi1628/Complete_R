# 15 Object-Oriented Programming

R has several object systems side by side. This topic builds the same bank-account idea in each so you can compare them, and maps each one to Python classes.

## Files

| File | What it is |
|------|------------|
| `15_oop.R` | S3 (constructors, generics, inheritance, operators), S4 (classes, validity, generics, multiple dispatch), Reference Classes, R6 |
| `15_oop.py` | Python classes, `dataclass`, `singledispatch`, properties |

## Theory

### Two styles of OOP

- **Functional OOP** (S3, S4): methods belong to *generic functions*, not to objects. You call `print(x)` and R picks `print.account()` based on the class of `x`. Objects are immutable values (copy-on-modify), so a method that changes an object returns a new one.
- **Encapsulated OOP** (Reference Classes, R6): methods belong to objects and you call `obj$method()`. Objects are mutable and passed by reference. This is the model Python, Java and C++ use.

### S3

- An S3 object is any object with a `class` attribute, usually a list built by `structure(list(...), class = "name")`.
- A generic is a function that calls `UseMethod("generic")`. R looks for `generic.class`, then the next class in the vector, then `generic.default`.
- Inheritance is just a longer class vector: `c("savings", "account")`. `NextMethod()` calls the parent's method.
- Good practice (from *Advanced R*): write a low-level constructor `new_x()`, a validator, and a user-friendly helper `x()`.
- Most of base R (`print`, `summary`, `plot`, `predict`) and the tidyverse use S3.

### S4

- Classes are declared with `setClass()` and typed **slots**, accessed with `@`.
- `validity =` functions check objects when they are created (`new()`) or when you call `validObject()`.
- Generics are created with `setGeneric()` and methods with `setMethod()`. `callNextMethod()` calls the parent method.
- S4 supports **multiple dispatch**: a method can be chosen by the classes of several arguments.
- Heavily used in Bioconductor and in packages that need strict interfaces (Matrix, DBI).

### Reference Classes (R5)

`setRefClass()` creates classes with fields and methods. Objects are mutable; inside methods, `<<-` modifies a field. Assignment does not copy (`b <- a` points to the same object); use `$copy()` for an independent copy.

### R6

The R6 package is a lighter, faster alternative to Reference Classes and is widely used (Shiny, plumber, many API clients). Features: `public` and `private` members, `active` bindings (computed fields, like Python properties), inheritance with `inherit =` and `super$method()`, and method chaining by returning `invisible(self)`.

### S7

S7 is a newer object system developed by the R Consortium as a successor that combines S3 simplicity with S4 formality. It is available as the `S7` package and worth knowing about, but S3 is still the default choice.

### Which to choose

| Need | Use |
|------|-----|
| Custom `print`/`summary`/`plot` for your result objects | S3 |
| Formal classes, validation, multiple dispatch, Bioconductor | S4 |
| Mutable state, encapsulation (simulation, GUI, API client) | R6 |

## R vs Python side by side

| Concept | R | Python |
|---------|---|--------|
| Define class | `structure(list(), class = "x")` (S3), `setClass()` (S4), `R6Class()` | `class X:` |
| Constructor | `new_x()` function, `new("X")`, `X$new()` | `__init__` |
| Field access | `obj$f` (S3/R6), `obj@f` (S4) | `obj.f` |
| Method call | `print(obj)` (S3/S4), `obj$m()` (R6) | `obj.m()` |
| Generic function | `UseMethod()`, `setGeneric()` | `functools.singledispatch` |
| String representation | `print.x`, `format.x`, `show` method | `__repr__`, `__str__` |
| Operator overloading | `"+.x" <- function(e1, e2)` | `__add__` |
| Inheritance | `class = c("child", "parent")`, `contains =`, `inherit =` | `class Child(Parent):` |
| Call parent | `NextMethod()`, `callNextMethod()`, `super$m()` | `super().m()` |
| Private members | R6 `private = list()` | `_name` convention |
| Computed field | R6 `active =` | `@property` |
| Validation | S4 `validity =` | `__post_init__`, pydantic |
| Type check | `inherits(x, "cls")`, `is(x, "cls")` | `isinstance(x, Cls)` |
| Mutability | S3/S4 copy, R5/R6 reference | always reference |

## Exercises

1. Write an S3 class `temperature` with a `print` method and a `+` method that adds degrees.
2. Create S4 classes `Shape`, `Circle` and `Rectangle` with an `area()` generic.
3. Build an R6 `Queue` class with `enqueue()`, `dequeue()` and an active field `size`.
