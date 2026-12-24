# Code of the image

`DLCode`, in the package `Datalog-Code`, is a program that knows the packages, the classes and the methods of the image. The
facts are these objects themselves. It only reads the image, and changes nothing in it.

```smalltalk
| code |
code := DLCode new.
code ask: 'sends(m, "halt"), definedIn(m, p), package(p, name)'
```

`DLCode onPackages: #( 'Kernel' 'Collections-Sequenceable' )` knows only some packages. It is faster, and it does not see
the callers that are elsewhere.

## Five questions

```smalltalk
| code |
code := DLCode new.
code packageCircles.
code methodsReachedFrom: OrderedCollection >> #removeFirst.
code classesInheritingASenderOf: #halt.
code incompleteClasses.
code unreachedMethodsOf: 'Datalog-Core'
```

| Message | What it answers |
| --- | --- |
| `packageCircles` | groups of packages where each depends on all the others |
| `methodsReachedFrom:` | the methods that can run when this one runs |
| `classesInheritingASenderOf:` | pairs of a class and an inherited method that sends the selector: look at them before you remove it |
| `incompleteClasses` | pairs of a class without subclasses and an abstract method that it still understands |
| `unreachedMethodsOf:` | the methods of a package that nothing outside calls, not even through its other methods |

Two things to know about the answers:

- Nobody knows the class of a receiver before the program runs. So a message counts as a call of every method with its
  selector. A symbol in a method counts too, because `collect: #name` sends it later. `methodsReachedFrom:` answers too many
  methods, never too few, with two exceptions: a selector that none of these methods names, because it is made at run time or
  comes from somewhere else, and what the virtual machine sends by itself, such as `doesNotUnderstand:`.
- `unreachedMethodsOf:` finds groups of methods that only call each other. A look for senders does not. A symbol counts as
  a call here too. But a method that is called from outside the image, or by a selector made at run time, is in the answer
  too: read before you delete.

## The relations

Facts:

| Relation | What it has |
| --- | --- |
| `package(package, name)` | |
| `class(class, name, package)` | classes and traits, the instance side and the class side |
| `superclass(class, parent)`, `trait(class, trait)` | |
| `method(method, class, selector)` | also the methods that a class gets from a trait |
| `definedIn(method, package)` | for an extension, the package of the extension |
| `abstract(method)`, `test(method)`, `pragma(method, selector)` | |
| `sends(method, selector)` | |
| `names(method, selector)` | the method sends the selector, or has it as a symbol |
| `refers(method, class)` | |

Rules, which you can read in `DLCode >> #ruleText`:

| Relation | What it means |
| --- | --- |
| `inherits(class, ancestor)` | |
| `defines(class, selector)`, `understands(class, selector, method)`, `inheritsMethod(class, method)` | |
| `overrides(method, overridden)`, `implemented(selector)` | |
| `calls(method, called)`, `reaches(method, reached)`, `reachesSelector(method, selector)` | a message, or a symbol, can call every method with its selector |
| `uses(package, used)`, `dependsOn(package, needed)`, `circle(package, other)` | by a class that is named, inherited or extended, or a trait |
| `lacks(class, selector)`, `incomplete(class, selector)` | |
| `wanted(package, method)`, `live(package, method)`, `unreached(package, method)` | called from outside; called at all; not called |

## Your own questions

Add relations and rules as in any program:

```smalltalk
| code |
code := DLCode onPackages: #( 'Datalog-Core' ).
code relation: 'big' columns: #( class ).
code addString: 'big(c) :- class(c, _, _), 40 < count : { method(_, c, _) }.'.
(code relationNamed: 'big') asArray
```

**Name a value** when you ask for `calls` or `reaches` over the whole image. `reaches(m, n)` without a value is every pair of
methods, and there are more of them than an image can hold.

Ask why, to see how one method can reach another:

```smalltalk
(DLCode new relationNamed: 'reaches') why: { OrderedCollection >> #removeFirst. Object >> #halt }
```

The image is read at the first question. Send `refresh` to the program after you changed code.
