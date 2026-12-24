# Records and sum types

A value can be made of other values: a pair, a list, a tree, the stack of the calls that lead to a method. A rule builds
such values, and takes them apart.

## Records

```smalltalk
| program |
program := DLProgram fromString: '
	.type Stack = [ top: symbol, below: Stack ]
	.decl calls(from: symbol, to: symbol)
	.decl run(method: symbol, stack: Stack)
	calls("main", "read"). calls("main", "write"). calls("read", "open"). calls("write", "open").
	run("main", nil).
	run(m, [caller, s]) :- run(caller, s), calls(caller, m).'.
program ask: 'run("open", [caller, _])' "read and write"
```

- `.type Stack = [ … ]` names the parts of the record, with their types. A record can contain records of its own type.
- `[caller, s]` in the head of a rule makes a record. In a condition, it takes one apart: `caller` and `s` get the parts.
- `nil` is no record. Every type of records has it, so it is the end of a list.
- Two records are equal when their parts are.

## Sum types

A sum type has several forms, each with a name and its own parts:

```smalltalk
| program |
program := DLProgram fromString: '
	.type Shape = Circle { radius: number } | Box { width: number, height: number } | Dot { }
	.decl shape(name: symbol, shape: Shape)
	.decl round(name: symbol, radius: number)
	shape("wheel", $Circle(3)). shape("door", $Box(1, 2)). shape("point", $Dot()).
	round(n, r) :- shape(n, $Circle(r)).'.
program ask: 'shape(n, $Box(w, h))'
```

`$Circle(r)` makes a value of this form, or takes it apart. A value of another form does not fit, and is left out.

## From Pharo and back

```smalltalk
| program lists list |
program := DLProgram fromString: '
	.type List = [ head: number, tail: List ]
	.decl list(l: List)'.
lists := program relationNamed: 'list'.
lists add: { #( 1 #( 2 nil ) ) }.

list := lists asArray first first.
list at: 1. "1"
list asNestedArray. "#( 1 #( 2 nil ) )"
list into: [ :head :tail | head -> tail ]
```

- To put a record in a relation, give an `Array` with its values, or a `Dictionary` with a value for each name. An `Array`
  for a part of the record works in the same way.
- What comes out is a `DLRecord`. `at:` gives a part, `asArray` all of them, and `asNestedArray` those of the records inside
  too. `into:` gives the parts to a block, which makes the object that you want. `tag` is the name of the form for a value
  of a sum type, and nil for a record.
- In a rule written in Pharo, `DLTerm record: { a. b }` is `[a, b]`, and `DLTerm branch: 'Circle' with: { r }` is
  `$Circle(r)`.
- The parts can be any object when the type says nothing about them, as in the columns of a relation without types.

In files, a record is written as in the text of a program: `[1, [2, nil]]` and `$Circle(3)`. A string in it has no quotes,
as in Soufflé: `[main(int), nil]`. So a string cannot be read back when it has a comma or the bracket that ends what
it is in, or when it begins with a space or a quote. In a file that you write yourself, put quotes around it:
`["a, b", nil]`.

In JSON, a record is a list, or an object with the names of the parts. Sum types have no form in JSON, in Soufflé either: an
error says so.

## A record that grows without end

A rule that puts its own result in a new record can go on for ever, for example a stack of calls when the calls have a
circle. The [limit](rules.md#a-program-that-does-not-end) stops it, and the error names the rule. A rule that only takes
records apart always ends, and has no limit.
