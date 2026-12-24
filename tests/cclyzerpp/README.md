# A real program: cclyzer++

[cclyzer++](https://github.com/GaloisInc/cclyzerpp) finds what each pointer of a C or C++ program can point to.
It reads the program after LLVM has compiled it. The analysis itself is written for Soufflé, with components, records,
macros, files that include others, and compressed files of facts.

It is here to show that a program that people use runs without a change, with the answers of Soufflé.

| Files | Where they come from |
| --- | --- |
| `datalog/`, `FactGenerator/include/predicates.inc` | The repository of cclyzer++, at commit [`d095a13`](https://github.com/GaloisInc/cclyzerpp/tree/d095a137891a999d2117fe751d6ac6dc7580f459). They are not changed. |
| `programs/*/*.c`, `programs/*/*.cpp` | Its directory `test/c`, at the same commit. They are not changed. |
| `programs/*/facts.zip` | What its fact generator writes for this program, compiled by Clang 14 with `-O0`. |
| `programs/*/*.csv` | What Soufflé 2.5 answers for `datalog/subset.project` and these facts. |

The licence of cclyzer++ is the BSD 3-Clause License, in [LICENSE](LICENSE).

The class `DLPointerAnalysisTest`, in the package `Datalog-Souffle-Tests`, runs the program.
Soufflé 2.5 refuses the other variant, `datalog/unification.project`, because of a `.plan` on a rule that is not
recursive. The test checks that it is refused here at the same line.

## Make the facts again

With the fact generator of cclyzer++ (`factgen-exe`) and Clang 14:

```sh
clang++-14 -c -emit-llvm -g -grecord-gcc-switches -O0 -fno-discard-value-names virtual.cpp -o virtual.bc
factgen-exe --context-sensitivity 2-callsite -o facts virtual.bc
souffle -F facts -D . datalog/subset.project
```

`malloc-context` uses `1-callsite`.
