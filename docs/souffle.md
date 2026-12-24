# Soufflé

The text of a program has the syntax of [Soufflé](https://souffle-lang.github.io/). A program that stays inside what this
page lists gives the same relations in both.

## What is there

- `.decl`, with `inline`, `eqrel`, and the other words for a relation, which have no effect on the answers.
- `.type` with subtypes and unions, `.input`, `.output`, `.printsize`, `.limitsize`. `.plan` is read and ignored.
- Rules with several heads, `,` and `;`, `!`, `true` and `false`, comparisons, `match` and `contains`.
- Numbers of the types `number`, `unsigned` and `float`; `symbol`; `as(x, type)`.
- `+ - * / % ^`, `band bor bxor bnot bshl bshr bshru`, `land lor lxor lnot`, `min`, `max`, `range`, `cat`, `strlen`, `substr`,
  `ord`, `to_number`, `to_unsigned`, `to_float`, `to_string`, `autoinc()`.
- `count`, `sum`, `min`, `max`, `mean`, also inside each other, and with a witness for `min` and `max`.

## What is not there

Components, records, sum types, functors in C++, choice, subsumption, lattices, `.include`, the preprocessor and
`recursive_iteration_cnt`. A program that uses one is refused, and the error names it.

## What is different

| | Soufflé | This engine |
| --- | --- | --- |
| Integers | 32 bits, or 64, and they wrap around | no limit; `wordSize: 32` wraps around |
| Floats | 32 bits, or 64 | 64 bits |
| `.decl p(a, b)` | an error: a column needs a type | the columns take any object |
| `strlen`, `substr` | count bytes | count characters |
| `ord` | a number that depends on the run | also, and another one |
| `autoinc()` | gives numbers in the order of the evaluation | also, in another order |
| A rule that makes new values without end | runs until the memory is full | is stopped, with [an error](rules.md#a-program-that-does-not-end) |

## How this is checked

- The programs of Soufflé's own tests run here, with the answers that Soufflé expects. [This list](souffle-tests.md) has the
  result of each one that is left out, with the reason.
- Programs made at random, with recursion, negation and aggregates, run in Soufflé 2.5 and here, and must give the same
  relations. [Development](development.md) says how to run them.
