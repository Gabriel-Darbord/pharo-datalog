# Development

## Load the tests

```smalltalk
Metacello new
	baseline: 'Datalog';
	repository: 'tonel:///path/to/pharo-datalog/src';
	load: 'Tests'
```

Then run the packages `Datalog-Tests`, `Datalog-Code-Tests`, `Datalog-Inspector-Tests` and `Datalog-Souffle-Tests`.

| Environment variable | What it is for |
| --- | --- |
| `DATALOG_SOUFFLE_TESTS` | the directory `tests/souffle` of the repository. Without it, the tests look from the working directory, and are skipped when they find nothing |
| `DATALOG_SOUFFLE_SHELL` | a command that runs a shell script where `souffle` is found, for example `sh`. Without it, the random comparison is skipped |
| `DATALOG_RANDOM_PROGRAMS` | how many random programs are compared: 200, unless it says more |

## What the tests check

- **Soufflé's own programs.** `DLSouffleTest` runs them and compares every relation, or the errors and their lines.
  `DLSouffleTest reportOn: aFile` writes [the list](souffle-tests.md).
- **Random programs.** `DLRandomProgram seed: 42` is always the same small program, with recursion, negation and
  aggregates. `DLRandomComparisonTest` gives such programs to Soufflé 2.5 and to the engine. It also asks that most of them
  have answers, because an empty answer proves nothing.
- **Changes.** `DLUpdateTest` adds and removes facts at random, and compares with a computation from nothing after each one.
- **Proofs.** `DLProofChecker` shares no code with the engine that finds the proofs. It must accept the proof of every
  answer of the random programs.
- **The image.** `DLCodeTest` compares the relations about code with what the image answers: `allSubclasses`, the senders,
  the implementors, and searches written by hand.
- **The comments.** `DLCommentTest` runs the examples in the class comments.

CI runs all of this on the versions of Pharo that the README names. Pharo 15 is still in development, so its job is in
`optional.yml`, and a merge does not wait for it.

## How a question is answered

1. `DLParser` reads a text, or `DLRule` keeps what a block answered. Both make the same objects: a rule, with atoms and
   terms.
2. `DLChecker` and `DLTyping` look for mistakes, and choose the types.
3. `DLLowering` writes each rule in a few simple forms, as a `DLClause`.
4. `DLMagic` rewrites the clauses for the values that the question names.
5. `DLLayers` groups the relations that need each other in a `DLComponent`, and orders the groups.
6. `DLPlanner` orders the parts of each clause, and makes a chain of `DLStep`. Each step finds values and calls the next.
7. The component runs the steps, round after round. Each round uses at least one fact that the round before found
   (*semi-naive*), so nothing is computed twice for the same reason.
8. `DLTable` keeps the facts in the order in which they came. A round is a range of positions, and `DLProver` uses the
   positions to find a proof that ends.

The comment of each class says more.

## Rules of the code

- `Datalog-Core` knows nothing about code. `Datalog-Code` only reads the image.
- The text of a method has only ASCII characters.
