# Rules

A program has relations, facts and rules. A relation has a name and columns. A fact is one row of a relation. A rule says
which facts follow from others.

## In Pharo

```smalltalk
| program parent ancestor |
program := DLProgram new.
parent := program relation: 'parent' columns: #( child parent ).
ancestor := program relation: 'ancestor' columns: #( child ancestor ).
parent addAll: #( #( 'Bart' 'Homer' ) #( 'Homer' 'Abe' ) ).

program rule: [ :c :p | ancestor @ { c. p } if: parent @ { c. p } ].
program rule: [ :c :p :a | ancestor @ { c. a } if: { parent @ { c. p }. ancestor @ { p. a } } ].
ancestor asArray
```

- The arguments of the block are the variables of the rule.
- `relation @ { … }` is an atom: the relation has a fact with these values. An argument is a variable, any object, or
  something computed. `DLTerm any` stands for any value, as `_` does in a text.
- After `if:` comes one condition, or a collection of conditions that must all be true.
- The order of the rules and of the conditions does not matter. The engine chooses its own.

| In Pharo | In a text | It is true when |
| --- | --- | --- |
| `(p @ { a }) not` | `!p(a)` | the fact is not there |
| `(p @ { a }) \| (q @ { a })` | `(p(a) ; q(a))` | one of the two is true |
| `a is: b`, `a isNot: b` | `a = b`, `a != b` | the values are equal, or different |
| `a < b`, and `<=`, `>`, `>=` | the same | the values are in this order |
| `a matches: 'x.*'` | `match("x.*", a)` | the whole text fits the regular expression |
| `a includesText: 'x'` | `contains("x", a)` | the text has this part |
| `a satisfies: [ :each \| … ]` | none | the block answers true |

`=` between two terms is the usual Pharo message, and makes no condition. Write `is:`.

## As text

The syntax is the one of Soufflé. [Soufflé](souffle.md) says what is the same and what is not.

```smalltalk
| program |
program := DLProgram fromString: '
	.decl parent(child: symbol, parent: symbol)
	.decl ancestor(child: symbol, ancestor: symbol)
	parent("Bart", "Homer").
	parent("Homer", "Abe").
	ancestor(c, p) :- parent(c, p).
	ancestor(c, a) :- parent(c, p), ancestor(p, a).'.
(program relationNamed: 'ancestor') asArray
```

`addString:` adds a text to a program that is there already, and `addFile:` a file. So a program can have relations made in
Pharo and rules in a text. In `.decl p(a, b)` the columns have no type, and take any object.

A type is `number`, `unsigned`, `float`, `symbol` (a string), or one that the program declares, such as a
[record](records.md). A large text can be cut in [components and files](components.md). In Pharo, a column with a
type is written `'age' -> 'number'`. With types, a mistake is found before anything is computed.

## Negation

```smalltalk
| program |
program := DLProgram fromString: '
	.decl method(name)
	.decl reached(name)
	.decl unreached(name)
	method("start"). method("old").
	reached("start").
	unreached(m) :- method(m), !reached(m).'.
program ask: 'unreached(m)'
```

A relation that is denied is computed first, completely. So a relation cannot depend on its own negation, and `check` or
the first question says so. Each variable of a negation needs a value from another condition.

## Computed values

| In Pharo | In a text |
| --- | --- |
| `a + b`, `-`, `*`, `/`, `\\`, `**` | `a + b`, `-`, `*`, `/`, `%`, `^` |
| `a min: b`, `a max: b` | `min(a, b)`, `max(a, b)` |
| `a , b` | `cat(a, b)` |
| `a textSize`, `a copyFrom: 0 size: 3` | `strlen(a)`, `substr(a, 0, 3)` |
| `a toNumber`, `a toFloat`, `a toText` | `to_number(a)`, `to_float(a)`, `to_string(a)` |
| `a is: ((DLTerm from: 1) to: n)`: each number from 1 to before `n` | `a = range(1, n)` |
| `a apply: [ :each \| … ]`, `a with: b apply: [ :x :y \| … ]` | none |

- `/` between two integers gives an integer, rounded towards zero, and `\\` has the sign of its receiver. Both are as in
  Soufflé, and not as in Pharo.
- Integers have no limit. `program wordSize: 32` makes them wrap around as in Soufflé.
- A block can take and give any object. It must answer the same thing each time for the same values, because the engine
  asks when it wants and as often as it wants.
- An error stops the computation with a `DLEvaluationError` that names the rule: a division by zero, a string that is not a
  number, an object that does not understand the operation, or a block that fails. For the last two, `cause` is the error
  of Pharo.

## Aggregates

```smalltalk
| program |
program := DLProgram fromString: '
	.decl sale(shop: symbol, item: symbol, price: number)
	.decl total(shop: symbol, sum: number)
	sale("a", "apple", 2). sale("a", "pear", 3). sale("b", "fig", 2).
	total(s, t) :- sale(s, _, _), t = sum p : { sale(s, _, p) }.'.
program ask: 'total(s, t)'
```

There are `count`, `sum`, `min`, `max` and `mean`. In Pharo they are `DLAggregate count: { … }` and
`DLAggregate sum: p over: { … }`, and so on. Without any solution, a count and a sum are 0. The others have no value, and
the rule gives nothing.

The variables of what is summed belong to the aggregate: its body must give them a value, even when the rule has a variable
with the same name outside. To use a value from outside, name the result in the body: `sum z : { p(x), z = x * y }`.

Two facts that differ only in a `_` count as two when the body is one atom: `count : { sale(s, _, _) }` is the number of
sales. When the body is longer, or the atom has the same variable twice, a `_` only asks that there is a value. Soufflé
does the same. Give the column a name to be sure.

## Only the best facts

Often a relation needs only the best fact for each key, for example the shortest distance to a town. A rule with `<=` says
which facts are worse than others:

```smalltalk
| program |
program := DLProgram fromString: '
	.decl road(from: symbol, to: symbol, km: number)
	.decl distance(to: symbol, km: number)
	road("Lille", "Paris", 225). road("Paris", "Lyon", 465). road("Lille", "Lyon", 700).
	distance("Lille", 0).
	distance(b, d + km) :- distance(a, d), road(a, b, km).
	distance(town, long) <= distance(town, short) :- short < long.'.
program ask: 'distance("Lyon", km)' "690"
```

Read it as: a fact on the left goes away when there is one on the right, and the condition is true. The two facts are always
different ones. The rule works while the facts are computed, so this program ends also when the roads have a circle.

- The condition must be an order. When two facts are each worse than the other, the answer depends on which comes first.
- What was computed from a fact before it went away stays, unless a better fact replaces it. So better facts should give
  better results, as they do here. Otherwise the answer depends on the order of the evaluation, in Soufflé too.

In Pharo, the message is `subsumedBy:if:`:

```smalltalk
program rule: [ :town :long :short |
	distance @ { town. long } subsumedBy: distance @ { town. short } if: short < long ]
```

## One fact for each key

`choice-domain` keeps one fact for each value of some columns, the first that comes. This makes a tree out of a graph:

```smalltalk
| program |
program := DLProgram fromString: '
	.decl edge(from: symbol, to: symbol)
	.decl tree(parent: symbol, node: symbol) choice-domain node
	edge("a", "b"). edge("a", "c"). edge("b", "d"). edge("c", "d").
	tree("", "a").
	tree(p, n) :- tree(_, p), edge(p, n).'.
(program relationNamed: 'tree') asArray
```

Each node has one parent, and `d` has `b` or `c`. **Which one is not promised**: it can change when the program computes
again. In Pharo, the message is `tree oneFactFor: #( node )`. Several keys can be
named: then a fact needs a new value for each.

## Errors

Mistakes are found before anything is computed, all at once. `program check` looks for them, and so does the first
question. The error is a `DLProgramError`; its `problems` have a kind, a text and a place.

| Mistake | What the error says |
| --- | --- |
| a variable without a value | `line 1, column 39: Nothing gives a value to x` |
| a wrong number of arguments | `line 1, column 19: a has 1 columns, and here 2 arguments` |
| a negation that depends on itself | `line 1, column 52: a depends on itself through a negation or an aggregate of a` |
| types that do not fit | `line 1, column 31: x is used with types that exclude each other` |
| a relation that is not there | `line 1, column 27: There is no relation c` |

For a rule written in Pharo, the error shows the rule in the place of the line. In a program made of
[components and files](components.md), it also names the file and the instance.

## A program that does not end

Rules that only move values from fact to fact end, unless
[a rule with `<=` goes in a circle](#facts-that-replace-each-other-in-a-circle). A rule that computes a value and
uses its own result may not end. The value can also come from a [block](facts.md#a-block-that-computes-the-facts).

```
number(0).
number(n + 1) :- number(n).
```

When such rules have given 1,000,000 facts, the engine stops with a `DLGrowthError` that names them. The answers that were
half done are forgotten, and the program can be used again.

Of the new facts, only those of these rules count. Other rules can give any number of facts, because they end:

- the rules that only move values, such as the paths of a graph, or take [records](records.md) apart;
- a rule that computes from complete relations only;
- a rule with a bound, such as `number(n + 1) :- number(n), n < 5000000.` It adds or subtracts an integer, and compares
  with a value that is known before. All the rules that need each other must go the same way, up or down;
- a rule with `%` between integers, or with `min` and `max`, which have only so many results.

The engine cannot see for every rule that it ends. If yours does, and needs more facts, give it a higher limit:

```smalltalk
program growthLimit: 20000000
```

### Facts that replace each other in a circle

The condition of a rule with `<=` must be an order. Here 2 beats 1, 3 beats 2, and 1 beats 3:

```
beats(2, 1). beats(3, 2). beats(1, 3).
p(1).
p(y) :- p(x), beats(y, x).
p(x) <= p(y) :- beats(y, x).
```

`p(2)` replaces `p(1)`, `p(3)` replaces `p(2)`, `p(1)` replaces `p(3)`, and so on. Soufflé does not end here. The engine
stops with a `DLGrowthError` when more facts were replaced than the limit allows, and most of them more than once. With an
order, a fact that was replaced never stays again, so a program such as the shortest ways can replace any number of facts.
