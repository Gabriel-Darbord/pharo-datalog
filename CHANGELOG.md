# Changelog

## Unreleased

- The engine: relations, facts and rules, computed from the facts up. Each round uses what the round before found.
- Rules written in Pharo, and rules as text in the syntax of Soufflé. Errors have a place and say what is wrong.
- Negation in layers, comparisons, arithmetic, text functions, and `count`, `sum`, `min`, `max` and `mean`.
- A limit for programs that make new values without end. The error names the rules that were growing. Rules that surely end
  have no limit. Rules with `<=` whose facts replace each other in a circle are stopped too.
- An object that does not understand an operation, or a block that fails, stops the computation with an error that names
  the rule.
- Relations made from the objects of the image, and relations that blocks compute.
- Questions that compute only the part that they need, and `explain` to see the plan.
- Proofs: `why:` gives the rules and the facts behind an answer.
- Changes: facts are added and removed, and only what depends on them is computed again.
- Records, `nil` and sum types, in rules and in files. Records and `nil` also in JSON, which has no form for sum types.
  `DLRecord` takes them from Pharo objects and back.
- Components, with types as parameters, inheritance, `.override`, and components inside components.
- Rules with `<=` keep only the best facts. `choice-domain`, or `oneFactFor:`, keeps one fact for each key.
- `.include`, `.once` and the preprocessor, without a C compiler. An `.include` reads only in the folders of the program and
  in those that the user gives.
- Files of facts compressed with gzip.
- Facts are kept by columns, in less than half of the memory. The arrays that a relation answers are
  new ones each time.
- A `.plan` on a rule that does not need itself is refused, as in Soufflé.
- `DLCode`: relations about the classes, the methods and the packages of the image, and five questions.
- Panes of the inspector for a program, a relation and a proof.
