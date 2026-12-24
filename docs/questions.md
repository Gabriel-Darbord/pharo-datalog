# Questions

```smalltalk
| program sends reaches |
program := DLProgram new.
sends := program relation: 'sends' columns: #( from to ).
reaches := program relation: 'reaches' columns: #( from to ).
program rule: [ :a :b | reaches @ { a. b } if: sends @ { a. b } ].
program rule: [ :a :b :c | reaches @ { a. c } if: { reaches @ { a. b }. sends @ { b. c } } ].
sends addAll: #( #( 'start' 'run' ) #( 'run' 'stop' ) ).

program ask: [ :x | reaches @ { 'start'. x } ].
program ask: 'reaches("start", x)'.
program ask: 'reaches(a, b), !sends(a, b)'.
program holds: 'reaches("stop", _)'
```

- A question is a block or a text, with one condition or several, as in the body of a rule.
- `ask:` answers a collection: the values of the variable, or an `Array` for each answer when there are several variables.
- `holds:` answers a boolean.
- Each answer is there once. **The order of the answers is not promised.** Use `sorted` when you need one.

A relation also answers `asArray`, `do:`, `collect:`, `includes:`, `size` and `isEmpty`. They need all its facts.

## Only what is needed is computed

Nothing is computed when a rule or a fact is added. The first question computes what it needs, and the answers are kept
for the next one.

When a question names a value, the engine computes only the part of a relation that has to do with this value. It rewrites
the rules for it; this is known as *magic sets*. `ask: 'reaches("start", x)'` follows the calls from `start`, and never
looks at the rest. `reaches size` computes every pair.

So name a value when a relation is large. It decides between a moment and an hour for `reaches` over the
[code of a whole image](code.md).

## The plan

`program explain` answers a text with the whole plan, and `program explain: aQuestion` the plan of one question. This one
is for `'reaches("start", x)'`, with some hundreds of facts in `sends`:

```
?reaches[1](from:symbol)
	?reaches[1]("start").

reaches[1](from:symbol, to:symbol): round after round, until nothing is new
	reaches[1](a, b) :- ?reaches[1](a), sends(a, b).
		read ?reaches[1](a)
		look up by column 1: sends(a, b)
	reaches[1](a, c) :- ?reaches[1](a), reaches[1](a, b), sends(b, c).
		with the news of reaches[1](a, b):
		check ?reaches[1](a)
		look up by column 1: sends(b, c)

?(x)
	?(x) :- reaches[1]("start", x).
		look up by column 1: reaches[1]("start", x)
```

- `reaches[1]` is the part of `reaches` for some values of its first column. `?reaches[1]` has these values.
- `read` goes through all the facts. `look up` uses an index. `check` only asks if the fact is there.
- *With the news of* a relation: this rule needs its own relation, and looks only at the facts that the last round found.

The engine makes an index for each group of columns that a plan looks up. It chooses the order of the parts of a rule from
the sizes of the relations at that moment, so the plan of a small program can change when facts are added. You do not have
to order anything yourself. The line `.plan` of Soufflé is checked, and has no effect.
