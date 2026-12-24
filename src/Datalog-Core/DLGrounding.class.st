"
I find the variables that get a value from a body. An atom gives one to its variables, and an equality to its variable on one side when the other side is known.

A variable of a head, a negation or a comparison that is not among them could be anything: the rule is refused.
"
Class {
	#name : 'DLGrounding',
	#superclass : 'Object',
	#instVars : [
		'program',
		'literals',
		'names',
		'excluded'
	],
	#category : 'Datalog-Core-Analysis',
	#package : 'Datalog-Core',
	#tag : 'Analysis'
}

{ #category : 'instance creation' }
DLGrounding class >> in: aProgram literals: someLiterals [

	^ self
		  in: aProgram
		  literals: someLiterals
		  known: #(  )
		  excluded: nil
]

{ #category : 'instance creation' }
DLGrounding class >> in: aProgram literals: someLiterals known: someNames excluded: anAggregateOrNil [
	"The names already have a value. The excluded aggregate has none yet: it is the one that asks."

	^ self new
		  setProgram: aProgram
		  literals: someLiterals
		  known: someNames
		  excluded: anAggregateOrNil;
		  compute;
		  yourself
]

{ #category : 'computing' }
DLGrounding >> compute [

	| count |
	[
		count := names size.
		literals do: [ :each |
				each isAtom ifTrue: [ self groundAtom: each ].
				each isEquality ifTrue: [
						self ground: each left from: each right.
						self ground: each right from: each left ] ].
		names size > count ] whileTrue
]

{ #category : 'computing' }
DLGrounding >> ground: aTerm from: anotherTerm [

	| target |
	target := aTerm withoutCast.
	(target isVariable and: [ self grounds: anotherTerm ]) ifTrue: [ names add: target name ]
]

{ #category : 'computing' }
DLGrounding >> groundAtom: anAtom [

	| relation |
	relation := program relationNamed: anAtom relationName ifAbsent: [ nil ].
	(relation isNil or: [ relation isReadyWith: ((1 to: anAtom arity) select: [ :each | self grounds: (anAtom arguments at: each) ]) ])
		ifTrue: [ anAtom arguments do: [ :each | each withoutCast isVariable ifTrue: [ names add: each withoutCast name ] ] ]
]

{ #category : 'testing' }
DLGrounding >> grounds: aTerm [
	"Is the value of the term known? The one of an aggregate always is, whatever its body says."

	aTerm isAggregate ifTrue: [ ^ aTerm ~~ excluded ].
	aTerm isUnnamed ifTrue: [ ^ false ].
	aTerm isVariable ifTrue: [ ^ names includes: aTerm name ].
	^ aTerm children allSatisfy: [ :each | self grounds: each ]
]

{ #category : 'accessing' }
DLGrounding >> names [
	"The names of the variables that get a value."

	^ names
]

{ #category : 'initialization' }
DLGrounding >> setProgram: aProgram literals: someLiterals known: someNames excluded: anAggregateOrNil [

	program := aProgram.
	literals := someLiterals.
	names := someNames asSet.
	excluded := anAggregateOrNil
]
