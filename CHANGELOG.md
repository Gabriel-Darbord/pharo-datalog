# Changelog

## Unreleased

- The engine: relations, facts and rules, computed from the facts up. Each round uses what the round before found.
- Rules written in Pharo, and rules as text in the syntax of Soufflé. Errors have a place and say what is wrong.
- Negation in layers, comparisons, arithmetic, text functions, and `count`, `sum`, `min`, `max` and `mean`.
- A limit for programs that make new values without end. The error names the rules that were growing. Rules that surely end
  have no limit.
- An object that does not understand an operation, or a block that fails, stops the computation with an error that names
  the rule.
- Relations made from the objects of the image, and relations that blocks compute.
- Questions that compute only the part that they need, and `explain` to see the plan.
- Proofs: `why:` gives the rules and the facts behind an answer.
- Changes: facts are added and removed, and only what depends on them is computed again.
- `DLCode`: relations about the classes, the methods and the packages of the image, and five questions.
- Panes of the inspector for a program, a relation and a proof.
