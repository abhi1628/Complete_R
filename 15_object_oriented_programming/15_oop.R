# 15 Object-oriented programming: S3, S4, Reference Classes (R5) and R6
# Run: Rscript 15_object_oriented_programming/15_oop.R

# =====================================================================
# S3: informal, a list with a class attribute + generic functions
# =====================================================================

# ---- 1. Constructor, validator, helper ----
new_account <- function(owner, balance = 0) {
  stopifnot(is.character(owner), is.numeric(balance))
  structure(list(owner = owner, balance = balance), class = "account")
}

# ---- 2. Methods for existing generics ----
print.account <- function(x, ...) {
  cat(sprintf("<account> %s: balance %.2f\n", x$owner, x$balance))
  invisible(x)
}
format.account <- function(x, ...) sprintf("%s (%.0f)", x$owner, x$balance)
summary.account <- function(object, ...) {
  cat("Account summary for", object$owner, "\n")
  invisible(object)
}

# ---- 3. Your own generic ----
deposit <- function(acc, amount) UseMethod("deposit")
deposit.default <- function(acc, amount) stop("don't know how to deposit into ", class(acc)[1])
deposit.account <- function(acc, amount) {
  if (amount <= 0) stop("deposit must be positive")
  acc$balance <- acc$balance + amount
  acc                       # copy-on-modify: return the updated object
}

a <- new_account("Asha", 100)
a <- deposit(a, 50)
print(a)
summary(a)
print(format(a))
print(tryCatch(deposit(42, 1), error = conditionMessage))

# ---- 4. Inheritance and NextMethod() ----
new_savings <- function(owner, balance = 0, rate = 0.04) {
  obj <- new_account(owner, balance)
  obj$rate <- rate
  class(obj) <- c("savings", class(obj))     # savings inherits from account
  obj
}
print.savings <- function(x, ...) {
  NextMethod()                               # call print.account first
  cat(sprintf("  interest rate: %.1f%%\n", x$rate * 100))
  invisible(x)
}
s <- new_savings("Ravi", 1000)
s <- deposit(s, 200)                         # inherited method
print(s)
print(inherits(s, "account")); print(class(s))

# ---- 5. Operator overloading ----
"+.account" <- function(e1, e2) new_account(paste(e1$owner, "&", e2$owner), e1$balance + e2$balance)
"==.account" <- function(e1, e2) e1$balance == e2$balance
print(a + s)
print(a == a)
length.account <- function(x) 1L
print(methods(class = "account"))

# =====================================================================
# S4: formal classes with declared slots, validity and multiple dispatch
# =====================================================================
setClass("Person", representation(name = "character", age = "numeric"),
         validity = function(object) if (object@age < 0) "age must be >= 0" else TRUE)
setClass("Employee", contains = "Person", representation(company = "character"))

setGeneric("describe", function(obj, ...) standardGeneric("describe"))
setMethod("describe", "Person", function(obj, ...) cat(obj@name, "is", obj@age, "\n"))
setMethod("describe", "Employee", function(obj, ...) {
  callNextMethod()
  cat("  works at", obj@company, "\n")
})
setMethod("show", "Person", function(object) cat("<Person:", object@name, ">\n"))

p <- new("Person", name = "Meera", age = 31)
e <- new("Employee", name = "Kiran", age = 40, company = "Acme")
describe(p); describe(e)
p
print(is(e, "Person")); print(isVirtualClass("Person"))
p@age <- 32; print(p@age); print(slotNames("Employee"))
print(tryCatch(new("Person", name = "X", age = -1), error = function(err) "validity check failed"))

# Accessor generics are the S4 convention
setGeneric("age", function(x) standardGeneric("age"))
setGeneric("age<-", function(x, value) standardGeneric("age<-"))
setMethod("age", "Person", function(x) x@age)
setMethod("age<-", "Person", function(x, value) { x@age <- value; validObject(x); x })
age(p) <- 33; print(age(p))

# Multiple dispatch: method chosen by the classes of BOTH arguments
setGeneric("combine", function(x, y) standardGeneric("combine"))
setMethod("combine", signature("numeric", "character"), function(x, y) paste(x, y))
setMethod("combine", signature("character", "numeric"), function(x, y) paste(y, x, "(swapped)"))
print(combine(1, "a")); print(combine("a", 1))

# =====================================================================
# Reference Classes (R5): mutable objects, built into base R
# =====================================================================
Stack <- setRefClass("Stack",
  fields = list(items = "list"),
  methods = list(
    push = function(x) { items[[length(items) + 1]] <<- x },
    pop = function() {
      if (length(items) == 0) stop("stack is empty")
      top <- items[[length(items)]]
      items[[length(items)]] <<- NULL
      top
    },
    size = function() length(items),
    show = function() cat("<Stack of", length(items), "items>\n")
  )
)
st <- Stack$new()
st$push(1); st$push("two"); st$push(3)
st
print(st$pop()); print(st$size())
st2 <- st              # reference semantics: st2 IS st
st2$push("shared")
print(st$size())
st3 <- st$copy()       # an independent copy
st3$push("only in copy"); print(c(st$size(), st3$size()))

# =====================================================================
# R6: the popular package for classic mutable OOP (public/private, active fields)
# =====================================================================
library(R6)
BankAccount <- R6Class("BankAccount",
  public = list(
    owner = NULL,
    initialize = function(owner, balance = 0) {
      self$owner <- owner
      private$balance <- balance
    },
    deposit = function(amount) {
      private$balance <- private$balance + amount
      invisible(self)          # returning self allows method chaining
    },
    withdraw = function(amount) {
      if (amount > private$balance) stop("insufficient funds")
      private$balance <- private$balance - amount
      invisible(self)
    },
    print = function(...) {
      cat("<BankAccount>", self$owner, "balance:", private$balance, "\n")
      invisible(self)
    }
  ),
  private = list(balance = 0),
  active = list(
    current_balance = function(value) {
      if (missing(value)) private$balance else stop("balance is read-only")
    }
  )
)
acct <- BankAccount$new("Zoya", 500)
acct$deposit(250)$withdraw(100)        # chaining
print(acct)
print(acct$current_balance)
print(tryCatch(acct$withdraw(10000), error = conditionMessage))
print(is.null(acct$balance))           # private fields are hidden

SavingsAccount <- R6Class("SavingsAccount", inherit = BankAccount,
  public = list(
    rate = 0.05,
    add_interest = function() {
      self$deposit(self$current_balance * self$rate)
    },
    print = function(...) {
      super$print()
      cat("  rate:", self$rate, "\n")
    }
  )
)
sav <- SavingsAccount$new("Dev", 1000)
sav$add_interest()
print(sav)
print(class(sav))

# ---- Which system should I use? ----
# S3   most of base R and the tidyverse; simple, flexible: the default choice
# S4   Bioconductor, formal interfaces, multiple dispatch, strict validation
# R5   built-in mutable objects (used inside some base tools)
# R6   mutable objects with encapsulation: Shiny apps, API clients, simulations
# S7   the new official successor to S3/S4 (package S7, 2024+), worth watching
