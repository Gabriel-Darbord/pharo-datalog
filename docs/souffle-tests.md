# The tests of Souffle, one by one

`DLSouffleTest class >> reportOn:` writes this page. The programs are in [tests/souffle](../tests/souffle).
The word beside the programs that are left out is what they use and this engine does not have.

## tests/evaluation

- 118 programs give the same relations
- 0 programs are refused for the same reason
- 37 programs are left out
- 0 programs give something else

| Left out for | Programs |
| --- | --- |
| choice | `choice_advisor`, `choice_colourable`, `choice_highest_mark`, `choice_total_order` |
| component | `comp-override1`, `comp-override2`, `comp-override3`, `components`, `components1`, `components2`, `components3`, `empty_relations`, `magic_components`, `magic_dfa`, `magic_dominance`, `magic_strategies` |
| functor in C++ | `issue2508` |
| magic sets | `magic_samegen` |
| no expected answer | `math` |
| preprocessor | `components_generic` |
| record | `aliases`, `count`, `inline_nqueens`, `inline_records`, `magic_nqueens`, `magic_records4`, `magic_string_substr`, `rec_lists`, `rec_lists2`, `rec_underscore`, `subsumption`, `unpacking` |
| subsumption | `issue2322`, `issue2323`, `issue2551` |
| sum type | `adt-binary-constraint`, `adt-enum` |

## tests/semantic

- 75 programs give the same relations
- 51 programs are refused for the same reason
- 103 programs are left out
- 0 programs give something else

| Left out for | Programs |
| --- | --- |
| choice | `choice1`, `keys`, `keys1`, `keys2` |
| component | `comp_clauses`, `comp_infinite_recursion`, `comp_inner_types`, `comp_name_resolution`, `comp_nonexistent_type`, `comp_opt`, `comp_override`, `comp_params`, `comp_params_inheritance`, `comp_relation`, `comp_types`, `comp_types2`, `compose_components`, `disjoint_names`, `disjoint_names2`, `inherit_argument`, `inherit_argument_override`, `inherit_instance`, `inherit_instance_override`, `instantiate_from_inherited`, `instantiate_from_inherited_override`, `iteration_counter`, `suppress_warnings`, `types_components` |
| compressed file | `load6`, `store`, `store_missing_dir3` |
| functor in C++ | `bad_functor_types`, `functor_fact`, `pragma2`, `undeclared_udfs` |
| no expected answer | `divide_by_zero` |
| preprocessor | `bitwise`, `comparison`, `string_minmax` |
| record | `extended_subtypes2`, `func_in_rec`, `issue2482`, `json`, `jsonfile`, `leq`, `load_record_delimiter`, `load_record_invalid_parenthesis`, `load_record_large`, `load_record_large2`, `load_simple_record`, `load_simple_record2`, `load_symbol_in_record`, `not_copy`, `record_alias`, `record_null`, `records0`, `records1`, `records2`, `records3`, `records4`, `records5`, `records6`, `records7`, `records8`, `records9`, `rel_redundant`, `store_record_large`, `store_record_multilevel`, `store_record_one_level`, `type_as3`, `type_system1`, `type_system13`, `type_system15`, `type_system2`, `type_system_records`, `type_system_records2`, `type_udef`, `underscore4` |
| rfc4180 | `load11`, `load12`, `load13` |
| sqlite | `store3`, `store6`, `store_missing_dir2` |
| subsumption | `execution_plan`, `interval`, `subsumption`, `subsumption_multiple_rules` |
| sum type | `adt_access`, `adt_alias`, `adt_invalid_arity`, `adt_invalid_branch`, `issue2373`, `load_adt`, `load_adt2`, `load_adt3`, `store_adt`, `store_adt2`, `store_adt3`, `type_system16`, `type_system_sum_types`, `type_system_sum_types2`, `underscore5` |

