# Performance

Two questions, each answered from the same facts by a loop written by hand, by this engine, and by the interpreter of
Soufflé 2.5.

| Question | Computed by | Answers | Time | Memory |
| --- | --- | ---: | ---: | ---: |
| Paths of a graph: 1,000 nodes, 2,000 edges | Loop written by hand | 641,827 | 0.29 s | 7 MB |
| | This engine | 641,827 | 0.27 s | 15 MB |
| | Soufflé 2.5, interpreter | 641,827 | 0.21 s | 9 MB |
| Methods that one method reaches, in a whole image: 154,927 methods, 566,125 sends | Loop written by hand | 107,796 | 0.34 s | 35 MB |
| | This engine | 107,796 | 0.47 s | 30 MB |
| | Soufflé 2.5, interpreter | 107,796 | 0.17 s | 3 MB |

Measured in December 2026 on an arm64 laptop, with Pharo 14 (build 830) and Soufflé in an arm64 container. Another
machine gives other numbers; compare the lines, not the seconds.

- A time goes from the facts to the answers, and is the best of three. For Soufflé it is the time of the whole process,
  which reads the facts from files.
- The memory is what the answers keep, with the indexes. For Soufflé it is the difference between the most memory that the
  process used with the rules and without them.
- The loops are what one writes for the question: a `Set` of what is reached, and a list of what is left to visit. They are
  in `DLPathsBenchmark >> #loop` and `DLCallsBenchmark >> #loop`. A loop answers one question; the two rules also answer
  who reaches a node, and why.

## Where the memory goes

- A fact takes 4 bytes for each column, as long as the column has only integers from 0 to 2^32 - 1. The first other object
  makes the whole column take 8 bytes for each fact. The object itself is not counted.
- The index over all the columns takes 12 to 16 bytes for each fact. It finds the facts that are there already.
- Each other way in which the rules look the relation up takes an index of the same size. `explain` shows them.

## Measure again

Load the group `Benchmarks`, and evaluate:

```smalltalk
DLBenchmark reportIn: FileLocator temp / 'datalog-benchmarks'
```

It answers the table. The lines of Soufflé are there when the environment variable `DATALOG_SOUFFLE_SHELL` names a command
that runs a shell script where `souffle` and `python3` are found, for example `sh`.

## When a program is slow

- Name a value in the question. Then only [the needed part](questions.md#only-what-is-needed-is-computed) is computed.
- Read `explain`. A `read` of a large relation inside another `read` is a product of the two: a condition that links them
  is missing.
- Give the facts first and ask later. The plan comes from the sizes at the time of the question.
- Keep big structures out of facts. Each new value is compared with `=` and `hash`, so a slow `hash` is paid at every step.
