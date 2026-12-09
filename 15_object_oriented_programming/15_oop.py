"""15 OOP: Python companion. Python has one class system that covers what R splits into S3, S4, R5 and R6."""
from dataclasses import dataclass, field
from functools import singledispatch


# ---- S3 equivalent: a class with dunder methods and a single-dispatch generic ----
class Account:
    def __init__(self, owner: str, balance: float = 0):
        self.owner, self.balance = owner, balance

    def __repr__(self):                       # R: print.account / format.account
        return f"<account> {self.owner}: balance {self.balance:.2f}"

    def __add__(self, other):                 # R: "+.account"
        return Account(f"{self.owner} & {other.owner}", self.balance + other.balance)

    def __eq__(self, other):                  # R: "==.account"
        return self.balance == other.balance

    def deposit(self, amount):
        if amount <= 0:
            raise ValueError("deposit must be positive")
        self.balance += amount                # mutates in place, unlike S3
        return self


class Savings(Account):                       # R: class(obj) <- c("savings", "account")
    def __init__(self, owner, balance=0, rate=0.04):
        super().__init__(owner, balance)
        self.rate = rate

    def __repr__(self):
        return super().__repr__() + f"\n  interest rate: {self.rate * 100:.1f}%"   # R: NextMethod()


a = Account("Asha", 100).deposit(50)
s = Savings("Ravi", 1000).deposit(200)
print(a, s, a + s, a == a, isinstance(s, Account), type(s).__mro__, sep="\n")


@singledispatch                               # R: UseMethod("describe")
def describe(obj):
    raise TypeError(f"don't know how to describe {type(obj).__name__}")


@describe.register
def _(obj: Account):
    return f"account of {obj.owner}"


print(describe(s))


# ---- S4 equivalent: dataclass with types and validation ----
@dataclass
class Person:
    name: str
    age: float

    def __post_init__(self):                  # R: validity =
        if self.age < 0:
            raise ValueError("age must be >= 0")

    def describe(self):
        return f"{self.name} is {self.age}"


@dataclass
class Employee(Person):                       # R: contains = "Person"
    company: str = ""

    def describe(self):
        return super().describe() + f"\n  works at {self.company}"   # R: callNextMethod()


print(Person("Meera", 31).describe())
print(Employee("Kiran", 40, "Acme").describe())
try:
    Person("X", -1)
except ValueError as e:
    print("validity check failed:", e)


# ---- R5 / R6 equivalent: ordinary Python objects are already mutable references ----
@dataclass
class Stack:
    items: list = field(default_factory=list)

    def push(self, x):
        self.items.append(x)

    def pop(self):
        if not self.items:
            raise IndexError("stack is empty")
        return self.items.pop()


st = Stack()
for x in (1, "two", 3):
    st.push(x)
print(st.pop(), len(st.items))
st2 = st                                      # same object, like R5/R6
st2.push("shared")
print(len(st.items))


class BankAccount:
    def __init__(self, owner, balance=0):
        self.owner = owner
        self._balance = balance               # "private" by convention (R6: private list)

    @property
    def current_balance(self):                # R6: active binding
        return self._balance

    def deposit(self, amount):
        self._balance += amount
        return self                           # chaining

    def withdraw(self, amount):
        if amount > self._balance:
            raise ValueError("insufficient funds")
        self._balance -= amount
        return self


class SavingsAccount(BankAccount):
    rate = 0.05

    def add_interest(self):
        return self.deposit(self.current_balance * self.rate)


acct = BankAccount("Zoya", 500).deposit(250).withdraw(100)
print(acct.current_balance)
print(SavingsAccount("Dev", 1000).add_interest().current_balance)
