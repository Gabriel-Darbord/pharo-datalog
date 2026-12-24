# Soufflé

The text of a program has the syntax of [Soufflé](https://souffle-lang.github.io/). A program that stays inside what this
page lists gives the same relations in both.

## What is there

- `.decl`, with `inline`, `eqrel`, `choice-domain`, and the other words for a relation, which have no effect on the answers.
- `.type` with subtypes, unions, [records and sum types](records.md).
- [Components](components.md): `.comp`, `.init`, `.override`, with types as parameters and with inheritance.
- [`.include`, `.once` and the preprocessor](components.md#several-files).
- `.input`, `.output`, `.printsize` and `.limitsize`; files with a delimiter, in JSON, or compressed with gzip.
- Rules with several heads, `,` and `;`, `!`, `true` and `false`, comparisons, `match` and `contains`.
- [Rules with `<=`](rules.md#only-the-best-facts), also called subsumption, and
  [`choice-domain`](rules.md#one-fact-for-each-key).
- Numbers of the types `number`, `unsigned` and `float`; `symbol`; `as(x, type)`.
- `+ - * / % ^`, `band bor bxor bnot bshl bshr bshru`, `land lor lxor lnot`, `min`, `max`, `range`, `cat`, `strlen`, `substr`,
  `ord`, `to_number`, `to_unsigned`, `to_float`, `to_string`, `autoinc()`, `recursive_iteration_cnt()`.
- `count`, `sum`, `min`, `max`, `mean`, also inside each other, and with a witness for `min` and `max`.

`.plan` is checked, and has no other effect: the engine chooses its own order.

## What is not there

Functors in C++, lattices, files of SQLite, and the form `rfc4180` of CSV. A program that uses one is refused, and the
error names it.

## What is different

| | Soufflé | This engine |
| --- | --- | --- |
| Integers | 32 bits, or 64, and they wrap around | no limit; `wordSize: 32` wraps around |
| Floats | 32 bits, or 64 | 64 bits |
| `0.0` and `-0.0` | two values | one value |
| `x = y` when both are NaN | false | true |
| `.decl p(a, b)` | an error: a column needs a type | the columns take any object |
| `strlen`, `substr` | count bytes | count characters |
| `ord` | a number that depends on the run | also, and another one |
| `autoinc()` | gives numbers in the order of the evaluation | also, in another order |
| `choice-domain` | keeps the fact that comes first | also, and it can be another one |
| `<=` when a fact that goes away was already used, and nothing better replaces what it gave | depends on the order of the evaluation | also, and it can be another order |
| `<=` when a better fact and what its condition needs come in the same round | can keep the worse fact | takes it out |
| `choice-domain` on an `inline` relation | the choice is forgotten | the choice counts |
| `<=` with a condition that has nothing in common with the two facts | the rule is dropped without a word | the rule counts |
| A record that must contain itself, as in `l = [x, l]` | the program aborts | it has no answer |
| `#define` in a file of `.include` | is dropped without a word | an error |
| A rule that makes new values without end | runs until the memory is full | is stopped, with [an error](rules.md#a-program-that-does-not-end) |
| `<=` with facts that replace each other in a circle | runs for ever | is stopped, with [an error](rules.md#facts-that-replace-each-other-in-a-circle) |
| A symbol with a `[` that nothing closes, in a file with `delimiter=","` | an error, or a crash | ends at the next comma |
| A sum type with a comma in it, in such a file | an error | is read |

## How this is checked

- The programs of Soufflé's own tests run here, with the answers that Soufflé expects. [This list](souffle-tests.md)
  names each one that is left out, with the reason.
- [cclyzer++](../tests/cclyzerpp/README.md), an analysis of pointers that people use, runs without a change and gives the
  relations of Soufflé.
- Programs made at random run in Soufflé 2.5 and here, and must give the same relations. They have recursion, negation and
  aggregates, and also records, sum types, components and `<=`. For `choice-domain`, Soufflé checks that the facts that the
  engine keeps fulfil the program. [Development](development.md) says how to run them.
