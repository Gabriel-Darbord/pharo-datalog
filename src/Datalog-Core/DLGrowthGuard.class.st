"
I find the clauses of a component that may give new values without end: `growthLimit:` of the program counts only their facts.
Rules that only move values from fact to fact give only so many facts, since there are only so many with these values. So they end, unless a rule with `<=` takes facts away again and again: DLSubsumption looks for that. I leave out these too, although they compute:
- the value comes only from relations that are complete before: `p(x, z) :- p(x, y), q(w), z = w + 1.`
- the value has a bound: `n(x + 1) :- n(x), x < 5000000.` Every step goes the same way, and a comparison with a value that is known before stops it.
- there are only so many results: `n((x * 3) % 100) :- n(x).`
For the others I cannot tell. They may end, and the limit may then be too low for them.
"
Class {
	#name : 'DLGrowthGuard',
	#superclass : 'Object',
	#instVars : [
		'component',
		'settled',
		'own'
	],
	#category : 'Datalog-Core-Evaluation',
	#package : 'Datalog-Core',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
DLGrowthGuard class >> on: aComponent [

	^ self new setComponent: aComponent
]

{ #category : 'private' }
DLGrowthGuard >> directionOf: aName from: aTerm in: aClause [

	| step |
	(self isOld: aTerm) ifTrue: [ ^ #none ].
	aTerm isCall ifFalse: [ ^ #unknown ].
	(self hasFewResults: aTerm) ifTrue: [ ^ #none ].
	step := self stepOf: aTerm.
	step > 0 ifTrue: [
			^ (self
				   isBounded: {
						   aName.
						   aTerm arguments first name }
				   by: #( '<' '<=' )
				   in: aClause)
				  ifTrue: [ #up ]
				  ifFalse: [ #unknown ] ].
	step < 0 ifTrue: [
			^ (self
				   isBounded: {
						   aName.
						   aTerm arguments first name }
				   by: #( '>' '>=' )
				   in: aClause)
				  ifTrue: [ #down ]
				  ifFalse: [ #unknown ] ].
	^ #unknown
]

{ #category : 'private' }
DLGrowthGuard >> directionsOf: aClause [
	"Which ways the values of the head go from those of the facts: up, down, or unknown. With no way, the head has only so many values."

	| found |
	self readVariablesOf: aClause.
	found := Set new.
	(self madeNamesOf: aClause) do: [ :name |
			| ways |
			ways := OrderedCollection new.
			self
				equalitiesOf: aClause
				do: [ :other :term | other = name ifTrue: [ ways add: (self directionOf: name from: term in: aClause) ] ].
			(ways includes: #none) ifFalse: [ found add: (ways detect: [ :each | each ~= #unknown ] ifNone: [ #unknown ]) ] ].
	^ found
]

{ #category : 'private' }
DLGrowthGuard >> equalitiesOf: aClause do: aBlock [

	aClause literals do: [ :each |
			each isEquality ifTrue: [
					each left isVariable ifTrue: [ aBlock value: each left name value: each right ].
					each right isVariable ifTrue: [ aBlock value: each right name value: each left ] ] ]
]

{ #category : 'accessing' }
DLGrowthGuard >> growingClauses [
	"Steps that go up and steps that go down could follow each other without end: then the bounds prove nothing."

	| making directions |
	making := component clauses select: [ :each | (component ownPositionsIn: each) isNotEmpty and: [ self isMaking: each ] ].
	directions := making collect: [ :each | self directionsOf: each ] as: Array.
	(directions anySatisfy: [ :each | each includes: #unknown ]) ifFalse: [
		(directions inject: Set new into: [ :all :each | all , each ]) size < 2 ifTrue: [ ^ #(  ) ] ].
	^ making
]

{ #category : 'testing' }
DLGrowthGuard >> hasFewResults: aCall [
	"`x % 10` between integers, and `min(x, 10)`, which is one of its arguments."

	(#( 'min' 'max' ) includes: aCall functor name) ifTrue: [ ^ aCall arguments allSatisfy: [ :each | self isOld: each ] ].
	^ aCall functor name = '%' and: [ (#( number unsigned ) includes: aCall kind) and: [ self isSettled: aCall arguments last ] ]
]

{ #category : 'testing' }
DLGrowthGuard >> is: aTerm oneOf: someNames [

	^ aTerm isVariable and: [ someNames includes: aTerm name ]
]

{ #category : 'testing' }
DLGrowthGuard >> isBounded: someNames by: someOperators in: aClause [
	"Is one of the names compared with a value that is known before, in this way?"

	^ aClause literals anySatisfy: [ :each |
			  each isOrder and: [
					  (someOperators includes: each operator)
						  ifTrue: [ (self is: each left oneOf: someNames) and: [ self isSettled: each right ] ]
						  ifFalse: [ (self is: each right oneOf: someNames) and: [ self isSettled: each left ] ] ] ]
]

{ #category : 'testing' }
DLGrowthGuard >> isMaking: aClause [
	"Can the head have a value that was in no fact before?"

	self readVariablesOf: aClause.
	^ (self madeNamesOf: aClause) isNotEmpty
]

{ #category : 'testing' }
DLGrowthGuard >> isOld: aTerm [
	"Is every value of the term one that a fact has already, or one of those known before?"

	^ (self isSettled: aTerm) or: [ aTerm isVariable and: [ own includes: aTerm name ] ]
]

{ #category : 'testing' }
DLGrowthGuard >> isSettled: aTerm [

	aTerm nodesDo: [ :each | (each isCounter or: [ each isIteration ]) ifTrue: [ ^ false ] ].
	^ aTerm outerVariableNames allSatisfy: [ :each | settled includes: each ]
]

{ #category : 'private' }
DLGrowthGuard >> madeNamesOf: aClause [

	^ aClause head variableNames reject: [ :each | (settled includes: each) or: [ own includes: each ] ]
]

{ #category : 'private' }
DLGrowthGuard >> readPartsOf: aRecordTerm from: aName [

	{
		settled.
		own } do: [ :each | (each includes: aName) ifTrue: [ each addAll: aRecordTerm variableNames ] ]
]

{ #category : 'private' }
DLGrowthGuard >> readVariablesOf: aClause [
	"The settled variables take their values from what is complete before the first round, so there are only so many. My own ones take them from the facts of the component. What a record holds comes from the same place as the record."

	| before |
	settled := Set new.
	own := Set new.
	aClause literals do: [ :each |
			each isAtom ifTrue: [
					(component isOwn: each)
						ifTrue: [ own addAll: each variableNames ]
						ifFalse: [ (component makesValues: each) ifFalse: [ settled addAll: each variableNames ] ] ] ].
	[
		before := settled size + own size.
		self equalitiesOf: aClause do: [ :name :term |
				(self isSettled: term) ifTrue: [ settled add: name ].
				term isRecord ifTrue: [ self readPartsOf: term from: name ] ].
		settled size + own size > before ] whileTrue
]

{ #category : 'initialization' }
DLGrowthGuard >> setComponent: aComponent [

	component := aComponent
]

{ #category : 'private' }
DLGrowthGuard >> stepOf: aCall [
	"The integer that is added to a value of my own, or 0 for any other computation."

	| left right |
	((#( '+' '-' ) includes: aCall functor name) and: [ aCall arguments size = 2 ]) ifFalse: [ ^ 0 ].
	left := aCall arguments first.
	right := aCall arguments last.
	(left isVariable and: [ (own includes: left name) and: [ right isConstant and: [ right value isInteger ] ] ]) ifFalse: [ ^ 0 ].
	^ aCall functor name = '+'
		  ifTrue: [ right value ]
		  ifFalse: [ right value negated ]
]
