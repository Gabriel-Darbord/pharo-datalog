# Inspector

Inspect a program, a relation or a proof to see these panes.

| Object | Panes |
| --- | --- |
| `DLProgram` | *Relations*, with their sizes; *Rules*; *Plan* |
| `DLRelation` | *Facts*; *Rules*, those that give its facts |
| `DLProof` | *Proof*, as a tree; *Text* |

Select a fact in the pane *Facts*, and its proof is below:

![The inspector on a relation, with the proof of the selected fact](images/inspector.png)

A click on the title of a column sorts the facts.

*Relations* and *Plan* compute nothing: a relation without answers yet is `not computed yet`. *Facts* computes the relation.
When a relation [waits for a value](facts.md#a-block-that-computes-the-facts), its pane says so in the place of the facts.
