# Facts from objects

A value in a fact can be any object. Answers are then the objects themselves, not a text about them. Two values are the
same when `=` and `hash` say so, as in a `Set`.

A value can also be made of other values: see [Records and sum types](records.md).

There are four ways to give facts. The first is `add:` and `addAll:`, on a relation made with `relation:columns:`. The
others are below.

## One fact for each object

```smalltalk
| program method |
program := DLProgram new.
method := program
	relation: 'method'
	of: [ OrderedCollection methods ]
	columns: { #method -> #yourself. #selector. #size -> [ :each | each ast statements size ] }.
program ask: [ :m :size | { method @ { m. DLTerm any. size }. size > 8 } ]
```

A column is a name with a selector or a block, or a name that is the selector too. The collection can stand there itself,
or a block can answer it.

When one column is the object itself, with `#yourself`, no fact is copied: a rule reads the objects and asks each one for
what it needs. The facts and an index are made only when a rule looks for a value in another column.

## Several values for each object

```smalltalk
| program |
program := DLProgram new.
program
	relation: 'sends'
	of: [ OrderedCollection methods ]
	to: #messages
	columns: #( method selector ).
program ask: 'sends(m, "do:")'
```

The selector or the block answers a collection. An object is asked only when a rule needs it.

## A block that computes the facts

```smalltalk
| program parent above |
program := DLProgram new.
parent := program computedRelation: 'parent' columns: #( class parent ).
parent from: #( class ) by: [ :class |
	class superclass ifNil: [ #(  ) ] ifNotNil: [ :found | { found } ] ].
parent from: #( parent ) by: [ :class | class subclasses ].

above := program relation: 'above' columns: #( class parent ).
program rule: [ :a :b | above @ { a. b } if: parent @ { a. b } ].
program rule: [ :a :b :c | above @ { a. c } if: { above @ { a. b }. parent @ { b. c } } ].
program ask: [ :x | above @ { OrderedCollection. x } ]
```

`from: #( class ) by:` says: when the class is known, this block gives the parents. A relation can have several blocks,
one for each group of columns that is known first. A block answers a collection, with one value for each fact, or one
collection of values when several columns are missing. A block that takes all the columns answers a boolean.

The engine orders the parts of a rule so that a block has what it needs. When no order does, a rule waits for a question
that names the value, as `above` does here. The error for `above asArray` says which value is missing.

## Files

A program written for Soufflé can read its facts from files and write its answers, with `.input` and `.output`:

- `program readFactsFrom: aDirectory` reads `sends.facts` for `.input sends`.
- `program writeAnswersTo: aDirectory` writes `reaches.csv` for `.output reaches`.

A line is a fact, with a tab between the values. The directives take `filename`, `delimiter` and `headers`. With
`IO=jsonfile` the file is in JSON. A file compressed with gzip is read as it is, and `compress=true` writes one.

## Objects that change

The engine is not told when an object changes. Three things can happen.

- **What an object answers changes**, such as the size of a method. The engine asked once and keeps the answer, so that
  all the rules see the same. Send `refresh` to the program: at the next question it reads the collections again, and asks
  the objects and the blocks again.
- **The hash of an object changes** while it is in a fact, for example because somebody adds an element to an `Array` that
  is a value. The object is then lost, as in a `Set`: the relation still lists the fact, but a rule that looks for the
  value does not find it. `refresh` puts it in its place again. It is better to remove the fact first, change the object,
  and add the fact again.
- **Something else in the object changes**, and `=` and `hash` stay the same. Then the facts are still right.

A relation holds its objects strongly: they are not garbage while the program is there.
