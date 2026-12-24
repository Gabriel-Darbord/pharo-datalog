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
| `DATALOG_SOUFFLE_TESTS` | the directory `tests/souffle` of the repository; `tests/cclyzerpp` is looked for beside it. Without it, the tests look from the working directory, and are skipped when they find nothing |
| `DATALOG_SOUFFLE_SHELL` | a command that runs a shell script where `souffle` is found, for example `sh`. Without it, the random comparison is skipped |
| `DATALOG_RANDOM_PROGRAMS` | how many random programs of each kind are compared: 200, unless it says more |

## What the tests check

- **Soufflé's own programs.** `DLSouffleTest` runs them and compares every relation, or the errors and their lines.
  `DLSouffleTest reportOn: aFile` writes [the list](souffle-tests.md).
- **A real program.** `DLPointerAnalysisTest` runs [cclyzer++](../tests/cclyzerpp/README.md), an analysis of pointers, on
  the facts of two small C++ programs, and compares its relations with those of Soufflé.
- **Random programs.** `DLRandomProgram seed: 42` is always the same small program, with recursion, negation and
  aggregates. `DLRandomRichProgram seed: 42` also has records, sum types, components and `<=`. `DLRandomComparisonTest`
  gives such programs to Soufflé 2.5 and to the engine. It also asks that most of them have answers, because an empty
  answer proves nothing.
- **Random programs with `<=`.** What goes away can depend on the round in which a fact comes. Soufflé rewrites rules before
  it runs them, and this moves facts to other rounds. So a program that differs runs again in Soufflé without two of these
  rewritings, and must then give the same. The test says how many may need it: one in a thousand.
- **Random programs with a choice.** `DLRandomRichProgram choiceSeed: 42` can have several right answers. The facts that the
  engine chose go to Soufflé, in a program without the choice. The test looks that the rules give each of them, that no two
  have the same key, and that no key is missing.
- **Changes.** `DLUpdateTest` adds and removes facts at random, and compares with a computation from nothing after each one.
- **Questions.** `DLQueryTest` asks with some values given, and compares with the whole relation.
- **Proofs.** `DLProofChecker` shares no code with the engine that finds the proofs. It must accept the proof of every
  answer of the random programs, of all the kinds.
- **The image.** `DLCodeTest` compares the relations about code with what the image answers: `allSubclasses`, the senders,
  the implementors, and searches written by hand.
- **The comments.** `DLCommentTest` runs the examples in the class comments.

CI runs all of this on the versions of Pharo that the README names. Pharo 15 is still in development, so its job is in
`optional.yml`, and a merge does not wait for it.

## How a question is answered

1. `DLSourceReader` gives the words of a text to `DLParser`: it follows `.include` and replaces the macros. Each word keeps
   its file and its line, for the errors.
2. `DLParser` makes rules, or `DLRule` keeps what a block answered. Both make the same objects: a rule, with atoms and
   terms.
3. `DLInstantiator` makes the relations and the rules of each `.init` from its component. It copies the objects, not
   the text.
4. `DLChecker` and `DLTyping` look for mistakes, and choose the types.
5. `DLLowering` writes each rule in a few simple forms, as a `DLClause`.
6. `DLMagic` rewrites the clauses for the values that the question names.
7. `DLLayers` groups the relations that need each other in a `DLComponent`, and orders the groups.
8. `DLPlanner` orders the parts of each clause, and makes a chain of `DLStep`. Each step finds values and calls the next.
9. The component runs the steps, round after round. Each round uses at least one fact that the round before found
   (*semi-naive*), so nothing is computed twice for the same reason. At the end of a round, `DLSubsumption` takes out the
   facts that a better one replaces.
10. `DLTable` keeps the facts in the order in which they came, one array of integers for each column. A round is a range of
    positions, and `DLProver` uses the positions to find a proof that ends. A `DLChoiceTable` also refuses a fact when its
    key is there already.

The comment of each class says more.

## Rules of the code

- `Datalog-Core` knows nothing about code. `Datalog-Code` only reads the image.
- The text of a method has only ASCII characters.
