# pharo-datalog

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-datalog/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-datalog/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

A [Datalog](https://en.wikipedia.org/wiki/Datalog) engine for Pharo. You say with rules what follows from facts, and you
ask questions. The facts can be the objects of your image. It is written in Pharo, and needs nothing else.

Use it when an answer calls itself again: which packages depend on each other in a circle, which methods can this one
reach, which classes inherit a method that sends a selector that I want to remove.

## Example

```smalltalk
| program sends reaches |
program := DLProgram new.
sends := program relation: 'sends' columns: #( from to ).
reaches := program relation: 'reaches' columns: #( from to ).

program rule: [ :a :b | reaches @ { a. b } if: sends @ { a. b } ].
program rule: [ :a :b :c | reaches @ { a. c } if: { reaches @ { a. b }. sends @ { b. c } } ].

sends addAll: #( #( start run ) #( run stop ) #( old stop ) ).

program ask: [ :x | reaches @ { #start. x } ]. "run and stop"
program why: 'reaches("start", "stop")'
```

The last line answers a proof:

```
reaches("start", "stop")
  by reaches(a, c) :- reaches(a, b), sends(b, c).
    reaches("start", "run")
      by reaches(a, b) :- sends(a, b).
        sends("start", "run"): given
    sends("run", "stop"): given
```

The same rules can be a text, in the syntax of [Soufflé](https://souffle-lang.github.io/):

```smalltalk
DLProgram fromString: '
	.decl sends(from: symbol, to: symbol)
	.decl reaches(from: symbol, to: symbol)
	reaches(a, b) :- sends(a, b).
	reaches(a, c) :- reaches(a, b), sends(b, c).'
```

And the code of the image is ready to be asked about:

```smalltalk
DLCode new packageCircles.
DLCode new methodsReachedFrom: OrderedCollection >> #removeFirst.
DLCode new ask: 'sends(m, "halt"), definedIn(m, p), package(p, name)'
```

## Install

```smalltalk
Metacello new
	baseline: 'Datalog';
	repository: 'github://Gabriel-Darbord/pharo-datalog:main/src';
	load.
```

This loads the engine, the relations about code and the panes of the inspector. The tests and their data are not loaded.
To load less, or more, name the groups with `load:`.

| Group | What it has |
| --- | --- |
| `Core` | the engine, and rules as text |
| `Code` | `Core`, and the relations about the code of the image |
| `Inspector` | `Core`, and the panes of the inspector |
| `default` | the three above |
| `Benchmarks` | the measures of [Performance](docs/performance.md) |
| `Tests` | everything |

## When something else is better

- **A plain loop**, when the answer does not call itself again. `select:` and `collect:` are shorter, and every reader
  knows them. A loop with a list of what is left to visit is also better for one simple search that must be as fast as
  possible: it often takes less time and less memory than the engine.
- **A Prolog**, when you want the first answer and not all of them, or when the search builds large structures, such as a
  plan or a parse tree. [Records](docs/records.md) can hold them here too, but every step of the search is a fact that
  stays. Look at [noha/Prolog](https://github.com/noha/Prolog), [SOUL](https://github.com/Ducasse/SOUL) and [SmallKanren](https://github.com/emdonahue/SmallKanren).
- **Soufflé itself**, for many millions of facts that are not in an image.

Datalog is good at the rest: rules that need each other, in any order, that always end and give each answer once. When a
rule computes new values, it may not end. Then [a limit](docs/rules.md#a-program-that-does-not-end) stops it, and the
error names the rule.

## What it does not cover

- These parts of Soufflé: functors in C++, lattices, files of SQLite, and the form `rfc4180` of CSV. A text that uses one is
  refused, with the name of the part.
- Facts that stay after the image is closed. A relation can read and write files of facts, but it is no database.
- Evaluation on several processors.

## Documentation

- [Rules](docs/rules.md): in Pharo and as text, negation, computed values, aggregates, the best facts,
  errors, and the limit.
- [Records and sum types](docs/records.md): values made of other values, in rules, in Pharo and in files.
- [Components and files](docs/components.md): a large program in parts, `.include`, and the preprocessor.
- [Facts from objects](docs/facts.md): relations made from collections and blocks, and what happens when an object changes.
- [Questions](docs/questions.md): what is computed for a question, and the plan.
- [Proofs](docs/proofs.md): why a fact is an answer.
- [Changes](docs/changes.md): adding and removing facts.
- [Code of the image](docs/code.md): the ready relations, and five questions.
- [Inspector](docs/inspector.md): programs, relations and proofs in the inspector.
- [Soufflé](docs/souffle.md): what is the same and what is different, and [its tests, one by one](docs/souffle-tests.md).
- [Performance](docs/performance.md): time and memory, beside a hand-written loop and Soufflé.
- [Development](docs/development.md): how the engine is made, and how it is tested.

[CHANGELOG.md](CHANGELOG.md) says what changed. The licence is [MIT](LICENSE). The programs in `tests/souffle` come from
Soufflé, and [keep their own licence](tests/souffle/README.md). So does [cclyzer++](tests/cclyzerpp/README.md), in
`tests/cclyzerpp`.
