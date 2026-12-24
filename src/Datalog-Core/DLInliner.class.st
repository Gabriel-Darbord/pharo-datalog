"
I put the rules of a relation in the place of its atoms, when it is declared `inline` and cannot be computed by itself:

	.decl near(a: number, b: number) inline
	near(a, b) :- a - b < 10, b - a < 10.
	pair(a, b) :- point(a), point(b), near(a, b).

Nothing in the rule of `near` gives a value to `a` and `b`. In the rule of `pair` they have one. I call such a relation open.

An inline relation that can be computed by itself is computed as any other.
"
Class {
	#name : 'DLInliner',
	#superclass : 'Object',
	#instVars : [
		'program',
		'clauses',
		'open',
		'count'
	],
	#category : 'Datalog-Core-Analysis',
	#package : 'Datalog-Core',
	#tag : 'Analysis'
}

{ #category : 'instance creation' }
DLInliner class >> on: aProgram [

	^ self new
		  setProgram: aProgram;
		  compute;
		  yourself
]

{ #category : 'computing' }
DLInliner >> bodyOf: aClause for: anAtom [
	"The variables of the head are what the atom has in their place, and the others get new names. What cannot be said so becomes an equality."

	| given equalities |
	count := count + 1.
	given := Dictionary new.
	equalities := OrderedCollection new.
	aClause head arguments with: anAtom arguments do: [ :mine :other |
			| value |
			value := other isUnnamed
				         ifTrue: [ self newVariableFor: '_' ]
				         ifFalse: [ other ].
			(mine isVariable and: [ (given includesKey: mine name) not ])
				ifTrue: [ given at: mine name put: value ]
				ifFalse: [ equalities add: mine -> value ] ].
	^ DLConjunction with: (aClause literals collect: [ :each | self rename: each given: given ])
		  , (equalities flatCollect: [ :each | self equate: (self rename: each key given: given) with: each value ])
]

{ #category : 'accessing' }
DLInliner >> clauses [
	"The clauses of the relations that are not open."

	^ clauses
]

{ #category : 'computing' }
DLInliner >> compute [

	| all inline |
	all := program clauses.
	inline := all select: [ :each | self isInline: each head relationName ].
	inline ifNotEmpty: [ self findOpenAmong: inline ].
	clauses := open isEmpty
		           ifTrue: [ all ]
		           ifFalse: [
		           (all reject: [ :each | open includesKey: each head relationName ]) flatCollect: [ :each | self expand: each ] ]
]

{ #category : 'private' }
DLInliner >> equate: aTerm with: anotherTerm [
	"Two records are the same when their values are. Said so, one of them can give values to the variables of the other, and the other way round at once."

	aTerm isRecord ifFalse: [ ^ { (aTerm is: anotherTerm) } ].
	anotherTerm isRecord ifFalse: [ ^ { (aTerm is: anotherTerm) } ].
	(aTerm fits: anotherTerm) ifFalse: [ ^ { (DLTruth value: false) } ].
	^ (1 to: aTerm arguments size) flatCollect: [ :index |
			  | one other |
			  one := aTerm arguments at: index.
			  other := anotherTerm arguments at: index.
			  (one isUnnamed or: [ other isUnnamed ])
				  ifTrue: [ #(  ) ]
				  ifFalse: [ self equate: one with: other ] ]
]

{ #category : 'computing' }
DLInliner >> expand: aClause [
	"Answer the clause for each choice of a rule for each open atom."

	| ways |
	ways := (DLConjunction with: (aClause literals collect: [ :each | self expandLiteral: each ])) ways.
	^ ways collect: [ :each | DLClause rule: aClause rule head: aClause head literals: each ]
]

{ #category : 'computing' }
DLInliner >> expandLiteral: aLiteral [

	| atom |
	aLiteral isNegation ifTrue: [
			^ (self isOpenAtom: aLiteral atom)
				  ifTrue: [ (self expandLiteral: aLiteral atom) not ]
				  ifFalse: [ aLiteral ] ].
	(aLiteral isAtom and: [ self isOpenAtom: aLiteral ]) ifFalse: [ ^ aLiteral ].
	atom := aLiteral.
	^ DLDisjunction with: ((open at: atom relationName) collect: [ :each | self bodyOf: each for: atom ])
]

{ #category : 'computing' }
DLInliner >> findOpenAmong: someClauses [
	"Each relation comes after those it uses. One that uses itself cannot be open."

	| layers |
	layers := DLLayers of: someClauses in: program.
	layers groups do: [ :group |
			| own |
			own := someClauses select: [ :each | group includes: each head relationName ].
			(own anySatisfy: [ :each | layers isRecursive: each ]) ifFalse: [
					| expanded |
					expanded := own flatCollect: [ :each | self expand: each ].
					(expanded anySatisfy: [ :each | self isOpen: each ]) ifTrue: [ open at: group first put: expanded ] ] ]
]

{ #category : 'testing' }
DLInliner >> isInline: aName [

	^ (program relationNamed: aName ifAbsent: [ ^ false ]) isInline
]

{ #category : 'testing' }
DLInliner >> isOpen: aClause [
	"Is there a variable that nothing in the clause gives a value to?"

	| known |
	known := (DLGrounding in: program literals: aClause literals) names.
	^ aClause outerVariableNames anySatisfy: [ :each | (known includes: each) not ]
]

{ #category : 'testing' }
DLInliner >> isOpenAtom: anAtom [
	"With a wrong number of arguments, here or in a head, there is nothing to put in its place."

	^ (open includesKey: anAtom relationName) and: [
			  (program relationNamed: anAtom relationName) arity = anAtom arity and: [
				  (open at: anAtom relationName) allSatisfy: [ :each | each head arity = anAtom arity ] ] ]
]

{ #category : 'computing' }
DLInliner >> newVariableFor: aName [
	"No name of a program has a quote in it."

	^ DLVariable named: (aName , '''' , count printString) asSymbol
]

{ #category : 'accessing' }
DLInliner >> openClauses [
	"The clauses of the open relations, as they were written."

	^ program clauses select: [ :each | open includesKey: each head relationName ]
]

{ #category : 'accessing' }
DLInliner >> openNames [

	^ open keys
]

{ #category : 'computing' }
DLInliner >> rename: aNode given: aDictionary [

	^ aNode transform: [ :each |
			  each isVariable
				  ifFalse: [ each ]
				  ifTrue: [
						  (aDictionary at: each name ifAbsentPut: [ self newVariableFor: each name ]) copy
							  place: each place;
							  yourself ] ]
]

{ #category : 'initialization' }
DLInliner >> setProgram: aProgram [

	program := aProgram.
	open := Dictionary new.
	count := 0
]
