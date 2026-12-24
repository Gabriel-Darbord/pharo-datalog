# Changes

Facts can be added and removed at any time, before or after a question.

```smalltalk
| program sends |
program := DLProgram fromString: '
	.decl sends(from: symbol, to: symbol)
	.decl reaches(from: symbol, to: symbol)
	sends("start", "run"). sends("run", "stop").
	reaches(a, b) :- sends(a, b).
	reaches(a, c) :- reaches(a, b), sends(b, c).'.
sends := program relationNamed: 'sends'.
(program relationNamed: 'reaches') asArray.

sends remove: #( 'run' 'stop' ).
sends add: #( 'run' 'pause' ).
program ask: 'reaches("start", x)'
```

A change costs nothing by itself. The next question brings up to date only the relations that depend on what changed.

## What happens to a removed fact

1. Every answer that was made with the removed fact is taken out, and every answer made with those.
2. An answer that another rule or other facts still give is put back.
3. The rules go on from the facts that are new.

So a removed fact leaves no answer behind, not even one of two facts that only prove each other.

A relation is computed again from nothing in three cases: more than half of it was taken out, its rules count or sum over
what changed, or it keeps [only the best facts](rules.md#only-the-best-facts) or
[one fact for each key](rules.md#one-fact-for-each-key). In the last case, another fact can be chosen.

## What can be removed

Only a fact that was given. When a rule gives the fact too, it stays an answer. To remove a fact that was not given is no
error, and changes nothing.

The facts of a relation made [from objects or blocks](facts.md) come from there. Send `refresh` to the program when they
have changed.

`addRule:`, `rule:`, `addString:` and `removeRule:` can come after a question too. The next question then computes from
nothing.
