"
I am a program that knows the code of the image. My facts are the packages, the classes and the methods themselves. I only read them.

	| code |
	code := DLCode new.
	code methodsReachedFrom: OrderedCollection >> #removeFirst.
	code ask: 'sends(m, ""halt""), definedIn(m, p), package(p, name)'

I see the whole image, or some packages: `DLCode onPackages: #( 'Collections-Sequenceable' )`.

These relations are facts:

- package(package, name)
- class(class, name, package): classes and traits, the instance side and the class side.
- superclass(class, parent)
- trait(class, trait)
- method(method, class, selector): also the methods that a class gets from a trait.
- definedIn(method, package): for an extension, the package of the extension.
- abstract(method), test(method)
- pragma(method, selector)
- sends(method, selector)
- names(method, selector): the method sends the selector, or has it as a symbol.
- refers(method, class)

The others are rules, in #ruleText. Add yours in the same way:

	code relation: 'big' columns: #( class ).
	code addString: 'big(c) :- class(c, _, _), 100 < count : { method(_, c, _) }.'.
	(code relationNamed: 'big') asArray

What I read stays as it was at the first question. #refresh reads the image again.
"
Class {
	#name : 'DLCode',
	#superclass : 'DLProgram',
	#instVars : [
		'packages',
		'classes',
		'methods'
	],
	#category : 'Datalog-Code',
	#package : 'Datalog-Code'
}

{ #category : 'instance creation' }
DLCode class >> onPackages: someNamesOrPackages [
	"Know only the classes and the methods of these packages, with their extensions of other classes."

	^ self new
		  packages: (someNamesOrPackages collect: [ :each |
						   each isString
							   ifTrue: [ PackageOrganizer default packageNamed: each ifAbsent: [ DLError signal: 'There is no package ' , each ] ]
							   ifFalse: [ each ] ]);
		  yourself
]

{ #category : 'private' }
DLCode >> addSymbolsOf: aLiteral to: aSet [

	aLiteral isSymbol ifTrue: [ ^ aSet add: aLiteral ].
	aLiteral isArray ifTrue: [ aLiteral do: [ :each | self addSymbolsOf: each to: aSet ] ]
]

{ #category : 'accessing' }
DLCode >> classes [
	"The classes and the traits of the packages, both sides of each."

	^ classes ifNil: [
			  classes := Set new.
			  self packages do: [ :package |
					  package definedClasses do: [ :each |
							  classes
								  add: each instanceSide;
								  add: each classSide ] ].
			  classes ]
]

{ #category : 'questions' }
DLCode >> classesInheritingASenderOf: aSelector [
	"Which classes inherit a method that sends this selector? Ask it before you remove the selector. Answer pairs: the class and the method."

	^ self ask: [ :class :method |
			  {
				  ((self relationNamed: 'inheritsMethod') @ {
					   class.
					   method }).
				  ((self relationNamed: 'sends') @ {
					   method.
					   aSelector }) } ]
]

{ #category : 'private' }
DLCode >> classesNamedBy: aMethod [
	"The same as `aMethod referencedClasses`, which fails in Pharo 13 for a method with an Association in its literals, and warns for a deprecated name."

	| found |
	found := IdentitySet new.
	aMethod withAllNestedLiteralsDo: [ :each |
		((each isKindOf: GlobalVariable) and: [ each value isClass ]) ifTrue: [ found add: each value ] ].
	^ found
]

{ #category : 'initialization' }
DLCode >> declareFacts [

	self
		relation: 'package' of: [ self packages ] columns: {
				(#package -> #yourself).
				#name };
		relation: 'class' of: [ self classes ] columns: {
				(#class -> #yourself).
				#name.
				#package };
		relation: 'superclass' of: [ self classes reject: [ :each | each superclass isNil ] ] columns: {
				(#class -> #yourself).
				(#parent -> #superclass) };
		relation: 'trait'
		of: [ self classes select: [ :each | each hasTraitComposition ] ]
		to: [ :class | class traitComposition traits ]
		columns: #( class trait );
		relation: 'method' of: [ self methods ] columns: {
				(#method -> #yourself).
				(#class -> #methodClass).
				#selector };
		relation: 'definedIn' of: [ self methods ] columns: {
				(#method -> #yourself).
				#package };
		relation: 'abstract' of: [ self methods select: [ :each | each isAbstract ] ] columns: { (#method -> #yourself) };
		relation: 'test' of: [ self methods select: [ :each | each isTestMethod ] ] columns: { (#method -> #yourself) };
		relation: 'pragma'
		of: [ self methods select: [ :each | each hasPragmas ] ]
		to: [ :method | method pragmas collect: [ :each | each selector ] ]
		columns: #( method selector );
		relation: 'sends'
		of: [ self methods ]
		to: #messages
		columns: #( method selector );
		relation: 'names'
		of: [ self methods ]
		to: [ :method | self selectorsNamedBy: method ]
		columns: #( method selector );
		relation: 'refers'
		of: [ self methods ]
		to: [ :method | self classesNamedBy: method ]
		columns: #( method class )
]

{ #category : 'initialization' }
DLCode >> declareRules [

	self derived keysAndValuesDo: [ :name :columns | self relation: name columns: columns ].
	self addString: self ruleText
]

{ #category : 'initialization' }
DLCode >> derived [
	"The relations of my rules, with their columns."

	^ OrderedDictionary newFrom: {
			  ('inherits' -> #( class ancestor )).
			  ('defines' -> #( class selector )).
			  ('inheritsMethod' -> #( class method )).
			  ('understands' -> #( class selector method )).
			  ('overrides' -> #( method overridden )).
			  ('calls' -> #( method called )).
			  ('reachesSelector' -> #( method selector )).
			  ('reaches' -> #( method reached )).
			  ('implemented' -> #( selector )).
			  ('uses' -> #( package other )).
			  ('dependsOn' -> #( package other )).
			  ('circle' -> #( package other )).
			  ('lacks' -> #( class selector )).
			  ('incomplete' -> #( class selector )).
			  ('wanted' -> #( package method )).
			  ('live' -> #( package method )).
			  ('unreached' -> #( package method )) }
]

{ #category : 'questions' }
DLCode >> incompleteClasses [
	"Which classes have no subclass, and still understand an abstract method? Answer pairs: the class and the selector."

	^ self ask: 'incomplete(class, selector)'
]

{ #category : 'initialization' }
DLCode >> initialize [

	super initialize.
	self
		declareFacts;
		declareRules
]

{ #category : 'accessing' }
DLCode >> methods [

	^ methods ifNil: [
			  methods := DLObjectSet new.
			  self classes do: [ :each | methods addAll: each methods ].
			  packages ifNotNil: [
					  methods := methods select: [ :each | each isFromTrait or: [ packages includes: each package ] ].
					  packages do: [ :package | methods addAll: package extensionMethods ] ].
			  methods ]
]

{ #category : 'questions' }
DLCode >> methodsReachedFrom: aMethod [
	"Which methods can run when this one runs? A message, or a symbol such as the one in `collect: #name`, can call every method with its selector. So there are too many, never too few, but for a selector that none of these methods names, and what the virtual machine sends by itself."

	^ self ask: [ :m |
			  (self relationNamed: 'reaches') @ {
				  aMethod.
				  m } ]
]

{ #category : 'questions' }
DLCode >> packageCircles [
	"Which packages depend on each other in a circle? Answer the groups: in one, each package depends on all the others."

	| groups |
	groups := Dictionary new.
	(self ask: 'circle(package, other)') do: [ :each | (groups at: each first ifAbsentPut: [ Set new ]) add: each second ].
	^ groups values asSet asArray
]

{ #category : 'accessing' }
DLCode >> packages [

	^ packages ifNil: [ PackageOrganizer default packages ]
]

{ #category : 'accessing' }
DLCode >> packages: somePackages [

	packages := somePackages.
	self refresh
]

{ #category : 'evaluation' }
DLCode >> refresh [
	"Read the image again."

	classes := nil.
	methods := nil.
	super refresh
]

{ #category : 'rules' }
DLCode >> ruleText [

	^ '
// The classes.
inherits(c, a) :- superclass(c, a).
inherits(c, a) :- superclass(c, p), inherits(p, a).

defines(c, s) :- method(_, c, s).

// A class inherits the method that it finds first above it.
inheritsMethod(c, m) :- superclass(c, p), method(m, p, s), !defines(c, s).
inheritsMethod(c, m) :- superclass(c, p), inheritsMethod(p, m), method(m, _, s), !defines(c, s).

understands(c, s, m) :- method(m, c, s).
understands(c, s, m) :- inheritsMethod(c, m), method(m, _, s).

overrides(m, o) :- method(m, c, s), inherits(c, a), method(o, a, s).

implemented(s) :- method(_, _, s).

// The calls. Nobody knows the class of the receiver before the program runs. So a message can call every method with its selector. A symbol can do so too: `collect: #name` sends it later.
calls(m, n) :- names(m, s), method(n, _, s).

reachesSelector(m, s) :- names(m, s).
reachesSelector(m, s) :- reachesSelector(m, t), method(n, _, t), names(n, s).
reaches(m, n) :- reachesSelector(m, s), method(n, _, s).

// The packages. One uses another when it names a class of it, inherits from one, takes a trait, or extends a class.
uses(p, q) :- definedIn(m, p), refers(m, c), class(c, _, q), p != q.
uses(p, q) :- class(c, _, p), superclass(c, d), class(d, _, q), p != q.
uses(p, q) :- class(c, _, p), trait(c, t), class(t, _, q), p != q.
uses(p, q) :- definedIn(m, p), method(m, c, _), class(c, _, q), p != q.

dependsOn(p, q) :- uses(p, q).
dependsOn(p, r) :- dependsOn(p, q), uses(q, r).

circle(p, q) :- dependsOn(p, q), dependsOn(q, p).

// The abstract methods that a class without subclasses has still to define.
lacks(c, s) :- abstract(m), method(m, c, s).
lacks(c, s) :- lacks(p, s), superclass(c, p), !defines(c, s).
incomplete(c, s) :- lacks(c, s), !superclass(_, c).

// The methods of a package that something outside can call: another package names the selector or has a method to override, a pragma marks the method, or it is a test.
wanted(p, m) :- definedIn(m, p), method(m, _, s), names(n, s), definedIn(n, q), p != q.
wanted(p, m) :- definedIn(m, p), overrides(m, o), definedIn(o, q), p != q.
wanted(p, m) :- definedIn(m, p), pragma(m, _).
wanted(p, m) :- definedIn(m, p), test(m).

live(p, m) :- wanted(p, m).
live(p, m) :- live(p, n), names(n, s), method(m, _, s), definedIn(m, p).

unreached(p, m) :- definedIn(m, p), !live(p, m).
'
]

{ #category : 'private' }
DLCode >> selectorsNamedBy: aMethod [
	"The selectors that the method sends, and the symbols in it and in its pragmas."

	| found |
	found := aMethod messages asSet.
	aMethod withAllNestedLiteralsDo: [ :each | self addSymbolsOf: each to: found ].
	aMethod hasPragmas ifTrue: [ aMethod pragmas do: [ :each | self addSymbolsOf: each arguments to: found ] ].
	^ found
]

{ #category : 'questions' }
DLCode >> unreachedMethodsOf: aPackageOrName [
	"Which methods of the package does nothing outside call, not even through other methods of the package? Methods that only call each other are here too. A look for senders does not find these. I must know the packages that could call it: ask a program about the whole image."

	| package |
	package := aPackageOrName isString
		           ifTrue: [ PackageOrganizer default packageNamed: aPackageOrName ]
		           ifFalse: [ aPackageOrName ].
	^ self ask: [ :m |
			  (self relationNamed: 'unreached') @ {
				  package.
				  m } ]
]
