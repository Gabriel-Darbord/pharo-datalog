# Proofs

`why:` answers why a fact is an answer: the rule that gives it, and a proof for each fact that this rule reads.

```smalltalk
| program |
program := DLProgram fromString: '
	.decl sends(from: symbol, to: symbol)
	.decl reaches(from: symbol, to: symbol)
	sends("start", "run"). sends("run", "stop").
	reaches(a, b) :- sends(a, b).
	reaches(a, c) :- reaches(a, b), sends(b, c).'.
program why: 'reaches("start", "stop")'
```

```
reaches("start", "stop")
  by reaches(a, c) :- reaches(a, b), sends(b, c).
    reaches("start", "run")
      by reaches(a, b) :- sends(a, b).
        sends("start", "run"): given
    sends("run", "stop"): given
```

The question can have variables, as in `why: 'reaches("start", x)'`: one of the facts that fit is proven. A relation
answers `why:` with the values: `(program relationNamed: 'reaches') why: #( 'start' 'stop' )`. This is the way for facts
about objects. A fact that is no answer has no proof, and the error says so.

## Reading a proof

- A leaf is a fact without a rule. It is `given`, `from an object`, or `from a block`.
- `see above` stands for a fact whose proof was already printed.
- A fact can have many proofs. This is one that needs few rounds of the evaluation, not always the shortest one. A fact is
  never used to prove itself.
- What a rule compares, denies or counts is a condition. It is shown and not proven, because it is about all the facts of a
  relation: to believe `!reaches("a", "b")` is to believe that the rules find everything.

- With [`<=`](rules.md#only-the-best-facts) or [a choice](rules.md#one-fact-for-each-key), only a fact that stayed has a
  proof. The proof can use a fact that went away later, because the answer was made from it.
- In an instance of a [component](components.md), the rule has the names of the instance.

## With code

A `DLProof` is a tree of objects: `relation`, `fact`, `rule`, `values`, `premises` and `conditions`. The proof is a picture
of one moment, and a later change of the program does not change it.

Only what the question needs is computed, as for any [question](questions.md).
