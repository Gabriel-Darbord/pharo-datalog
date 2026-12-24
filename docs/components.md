# Components and files

A large program has parts that are used many times, and parts in files of their own.

## Components

```smalltalk
| program |
program := DLProgram fromString: '
	.comp Graph<Node> {
		.decl edge(from: Node, to: Node)
		.decl path(from: Node, to: Node)
		path(a, b) :- edge(a, b).
		path(a, c) :- path(a, b), edge(b, c).
	}
	.init roads = Graph<symbol>
	.init links = Graph<number>
	roads.edge("Lille", "Paris"). roads.edge("Paris", "Lyon").
	links.edge(1, 2).'.
program ask: 'roads.path("Lille", x)'. "Paris and Lyon"
(program relationNamed: 'roads.path') size
```

- `.comp` describes the part. Nothing is computed for it.
- `.init roads = Graph<symbol>` makes an instance: relations, types and rules of its own, whose names begin with `roads.`.
- The names between `<` and `>` stand for types, and also for other components.
- A component can extend others: `.comp Weighted : Graph<symbol> { … }`. With `.override path`, it replaces the rules of
  `path`, when the first component declares it `overridable`.
- A component can contain instances and components.

Errors and proofs speak of the instance. The line is the one that you wrote:

```
roads.path("Lille", "Lyon")
  by roads.path(a, c) :- roads.path(a, b), roads.edge(b, c).
    roads.path("Lille", "Paris")
      by roads.path(a, b) :- roads.edge(a, b).
        roads.edge("Lille", "Paris"): given
    roads.edge("Paris", "Lyon"): given
```

A component that makes an instance of itself has no end. It is refused.

## Several files

```smalltalk
DLProgram fromFile: 'analysis/main.dl' asFileReference.
DLProgram fromFile: 'analysis/main.dl' asFileReference folders: { 'library' asFileReference }.
DLProgram new addString: '.include "main.dl"' folders: { 'analysis' asFileReference }
```

`.include "graph.dl"` puts the text of another file there. An `.include` reads only from the folder of the first file, the
folders that you give, and the folders inside them. A name that leads out of them is refused, also through `..`, a full
path or a symbolic link. With `fromString:` there is no folder, so nothing can be included.

A file with `.once` in it counts only the first time.

## The preprocessor

Soufflé gives the text of a program to the preprocessor of C first. The engine does this work itself, and starts no other
program.

```
#define BOTH(p) \
	p(a, b) :- p(b, a).
#include "options.dl"
#ifdef LARGE
.limitsize path(n=1000000)
#endif
```

- There are `#define`, with parameters, `...`, `#` and `##`; `#undef`; `#if`, `#ifdef`, `#ifndef`, `#elif`, `#else` and
  `#endif`; `#include` and `#error`. `__FILE__`, `__LINE__` and `RAM_DOMAIN_SIZE` are defined. `#line` and `#pragma` are
  dropped.
- The place of an error is the one in your file, where the macro is used.
- As in Soufflé, a macro counts in the first file and in the files of `#include`, and not in a file of `.include`. A
  `#define` in such a file is an error here. Soufflé drops it without a word.
- Macros that make more than 1,000,000 words, or files that include each other without end, are refused.
