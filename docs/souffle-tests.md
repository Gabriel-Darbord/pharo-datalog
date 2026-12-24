# The tests of Souffle, one by one

`DLSouffleTest class >> reportOn:` writes this page. The programs are in [tests/souffle](../tests/souffle).
The word beside the programs that are left out is what they use and this engine does not have.

## tests/evaluation

- 153 programs give the same relations
- 0 programs are refused for the same reason
- 2 programs are left out
- 0 programs give something else

| Left out for | Programs |
| --- | --- |
| functor in C++ | `issue2508` |
| no expected answer | `math` |

## tests/semantic

- 137 programs give the same relations
- 80 programs are refused for the same reason
- 12 programs are left out
- 0 programs give something else

| Left out for | Programs |
| --- | --- |
| functor in C++ | `bad_functor_types`, `functor_fact`, `issue2373`, `pragma2`, `undeclared_udfs` |
| no expected answer | `divide_by_zero` |
| rfc4180 | `load11`, `load12`, `load13` |
| sqlite | `store3`, `store6`, `store_missing_dir2` |

