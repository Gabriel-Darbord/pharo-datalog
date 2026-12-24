"
I ask a clause whether it gives a certain fact, from the facts that were there before a certain round. My answer has the values of the variables.
"
Class {
	#name : 'DLDerivation',
	#superclass : 'Object',
	#instVars : [
		'clause',
		'plan',
		'views',
		'end'
	],
	#category : 'Datalog-Core-Proofs',
	#package : 'Datalog-Core',
	#tag : 'Proofs'
}

{ #category : 'instance creation' }
DLDerivation class >> of: aClause in: aProgram [

	^ self new setClause: aClause program: aProgram
]

{ #category : 'accessing' }
DLDerivation >> clause [

	^ clause
]

{ #category : 'initialization' }
DLDerivation >> nameEverythingIn: aClause [

	| count |
	count := 0.
	^ DLClause
		  rule: aClause rule
		  head: aClause head
		  literals: (aClause literals reject: [ :each | each isEquality and: [ each right isCounter ] ] thenCollect: [ :literal |
					   literal isAtom
						   ifFalse: [ literal ]
						   ifTrue: [
								   literal withChildren: (literal arguments collect: [ :each |
											    each isUnnamed
												    ifFalse: [ each ]
												    ifTrue: [
														    count := count + 1.
														    DLVariable named: ('%_' , count printString) asSymbol ] ]) ] ])
]

{ #category : 'initialization' }
DLDerivation >> setClause: aClause program: aProgram [
	"Every column gets a name, to know the whole facts that were read. The number of a counter cannot be found again: it is known only when it is in the fact."

	| planner own |
	clause := self nameEverythingIn: aClause.
	own := (aProgram relationNamed: aClause head relationName) component relations.
	views := clause literals collect: [ :each |
			         each isAtom ifTrue: [
					         | relation |
					         relation := aProgram relationNamed: each relationName.
					         (own includes: relation) ifTrue: [ DLView on: relation table ] ] ].
	planner := DLPlanner on: aProgram.
	end := DLKeep new.
	end scope: planner scope.
	plan := planner planOneOf: clause views: views end: end
]

{ #category : 'evaluating' }
DLDerivation >> valuesFor: aTuple before: aRound [
	"Answer the values of the variables by name, or nil when the clause does not give the fact."

	views do: [ :each | each ifNotNil: [ each first: 1 last: (each table endOfRound: aRound - 1) ] ].
	^ ([ plan runWith: aTuple ]
		   on: DLEvaluationError
		   do: [ false ]) ifTrue: [ end values ]
]
