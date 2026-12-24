"
I test that adding and removing facts gives the same answers as computing from nothing.
"
Class {
	#name : 'DLUpdateTest',
	#superclass : 'DLTestCase',
	#category : 'Datalog-Tests-Core',
	#package : 'Datalog-Tests',
	#tag : 'Core'
}

{ #category : 'helpers' }
DLUpdateTest >> answersFromNothing [

	| other |
	other := program copyWithoutAnswers.
	^ self answersOf: other
]

{ #category : 'helpers' }
DLUpdateTest >> answersOf: aProgram [

	^ aProgram relations collect: [ :each | each name -> each asArray asSet ]
]

{ #category : 'asserting' }
DLUpdateTest >> assert: someFacts isOneFactFor: someColumns among: allFacts [

	| keys |
	keys := someFacts collect: [ :fact | someColumns collect: [ :each | fact at: each ] ] as: Set.
	self assert: keys size equals: someFacts size.
	self assertCollection: allFacts includesAll: someFacts.
	allFacts do: [ :fact | self assert: (keys includes: (someColumns collect: [ :each | fact at: each ])) ]
]

{ #category : 'asserting' }
DLUpdateTest >> assertRightChoicesOf: aRandomProgram [
	"A choice can have several right answers. The judge takes the chosen facts as given, and computes all the facts among which there was a choice."

	| judge |
	judge := DLProgram fromString: (DLRandomRichProgram judgeSeed: aRandomProgram seed) text.
	aRandomProgram given do: [ :each |
			| relation |
			relation := judge relationNamed: each name.
			relation removeAll: relation given asArray.
			relation addAll: (program relationNamed: each name) asArray ].
	aRandomProgram chosen do: [ :each | (judge relationNamed: each name) addAll: (program relationNamed: each name) asArray ].
	aRandomProgram derivedNames do: [ :each |
		self assertCollection: (program relationNamed: each) asArray hasSameElements: (judge relationNamed: each) asArray ].
	aRandomProgram chosen do: [ :each |
			self
				assert: (program relationNamed: each name) asArray
				isOneFactFor: each key
				among: (judge relationNamed: each name , '_all') asArray ]
]

{ #category : 'tests' }
DLUpdateTest >> assertSameAsFromNothing [

	(self answersOf: program)
		with: self answersFromNothing
		do: [ :now :fresh | self assertCollection: now value hasSameElements: fresh value ]
]

{ #category : 'helpers' }
DLUpdateTest >> change: aNumber times: anInteger [
	"Change the facts at random, and compare the answers with a computation from nothing after each change."

	| random |
	random := Random seed: aNumber.
	anInteger timesRepeat: [
			self changeOneFact: random.
			self assertSameAsFromNothing ]
]

{ #category : 'tests' }
DLUpdateTest >> changeAFactOf: aRandomProgram random: aRandom [

	| declared relation |
	declared := aRandomProgram given atRandom: aRandom.
	relation := program relationNamed: declared name.
	(relation given isEmpty or: [ (aRandom nextInteger: 2) = 1 ])
		ifTrue: [ relation add: (aRandomProgram factOf: declared) ]
		ifFalse: [ relation remove: (relation given asArray atRandom: aRandom) ]
]

{ #category : 'changing' }
DLUpdateTest >> changeAll: aRandomProgram thenDo: aBlock [
	"Change one to three facts, 5 times."

	| random |
	program := DLProgram fromString: aRandomProgram text.
	random := Random seed: aRandomProgram seed.
	program compute.
	5 timesRepeat: [
			(random nextInteger: 3) timesRepeat: [ self changeAFactOf: aRandomProgram random: random ].
			aBlock value: aRandomProgram ]
]

{ #category : 'helpers' }
DLUpdateTest >> changeOneFact: aRandom [
	"Mostly an edge, which everything depends on."

	| relation |
	relation := program relationNamed: (#( edge edge edge edge mark path same ) atRandom: aRandom).
	(relation given isEmpty or: [ (aRandom nextInteger: 2) = 1 ])
		ifTrue: [ relation add: (relation columns collect: [ :each | aRandom nextInteger: 9 ]) ]
		ifFalse: [ relation remove: (relation given asArray atRandom: aRandom) ]
]

{ #category : 'accessing' }
DLUpdateTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'helpers' }
DLUpdateTest >> rules [
	"Recursion, relations that need each other, negation, an aggregate and an equivalence, over `edge` and `mark`."

	| edge mark path even odd free degree same busy |
	edge := program relation: 'edge' columns: #( from to ).
	mark := program relation: 'mark' columns: #( n ).
	path := program relation: 'path' columns: #( from to ).
	even := program relation: 'even' columns: #( n ).
	odd := program relation: 'odd' columns: #( n ).
	free := program relation: 'free' columns: #( from to ).
	degree := program relation: 'degree' columns: #( n d ).
	busy := program relation: 'busy' columns: #( n ).
	same := program relation: 'same' columns: #( a b ).
	same qualifiers: #( 'eqrel' ).
	program rule: [ :a :b |
			path @ {
				a.
				b } if: edge @ {
					a.
					b } ].
	program rule: [ :a :b :c |
			path @ {
				a.
				c } if: {
					(path @ {
						 a.
						 b }).
					(path @ {
						 b.
						 c }).
					(mark @ { b }) not } ].
	program rule: [ :a | even @ { a } if: mark @ { a } ].
	program rule: [ :a :b |
			odd @ { b } if: {
					(even @ { a }).
					(edge @ {
						 a.
						 b }) } ].
	program rule: [ :a :b |
			even @ { b } if: {
					(odd @ { a }).
					(edge @ {
						 a.
						 b }) } ].
	program rule: [ :a :b |
			free @ {
				a.
				b } if: {
					(path @ {
						 a.
						 b }).
					(path @ {
						 b.
						 a }) not.
					(edge @ {
						 b.
						 DLTerm any }) not } ].
	program rule: [ :a :b :d |
			degree @ {
				a.
				d } if: {
					(edge @ {
						 a.
						 DLTerm any }).
					(d is: (DLAggregate count: { (path @ {
								   a.
								   b }) })) } ].
	program rule: [ :a :d |
			busy @ { a } if: {
					(degree @ {
						 a.
						 d }).
					(d > 3) } ].
	program rule: [ :a :b |
			same @ {
				a.
				b } if: {
					(edge @ {
						 a.
						 b }).
					(a < 4) } ]
]

{ #category : 'tests' }
DLUpdateTest >> testFactWithAnotherDerivationStays [

	| edge reached |
	edge := program relation: 'edge' columns: #( from to ).
	reached := program relation: 'reached' columns: #( n ).
	reached add: #( 0 ).
	program rule: [ :a :b |
			reached @ { b } if: {
					(reached @ { a }).
					(edge @ {
						 a.
						 b }) } ].
	edge addAll: #( #( 0 1 ) #( 0 2 ) #( 2 1 ) #( 1 3 ) ).
	self assert: reached size equals: 4.
	edge remove: #( 0 1 ).
	self assert: 'reached' gives: #( #( 0 ) #( 1 ) #( 2 ) #( 3 ) )
]

{ #category : 'tests' }
DLUpdateTest >> testGivenFactThatIsAlsoDerived [

	| p q |
	p := program relation: 'p' columns: #( n ).
	q := program relation: 'q' columns: #( n ).
	program rule: [ :a | q @ { a } if: p @ { a } ].
	p add: #( 1 ).
	q add: #( 1 ).
	self assert: 'q' gives: #( #( 1 ) ).
	q remove: #( 1 ).
	self assert: 'q' gives: #( #( 1 ) ).
	q add: #( 1 ).
	p remove: #( 1 ).
	self assert: 'q' gives: #( #( 1 ) ).
	q remove: #( 1 ).
	self assert: 'q' gives: #(  )
]

{ #category : 'tests' }
DLUpdateTest >> testOnlyWhatDependsOnTheChangeIsComputed [

	| p q r count |
	p := program relation: 'p' columns: #( n ).
	q := program relation: 'q' columns: #( n ).
	r := program relation: 'r' columns: #( n ).
	count := 0.
	program rule: [ :a |
			r @ { a } if: {
					(q @ { a }).
					(a satisfies: [ :value |
							 count := count + 1.
							 true ]) } ].
	q
		add: #( 1 );
		add: #( 2 ).
	self assert: r size equals: 2.
	self assert: count equals: 2.
	p add: #( 1 ).
	self assert: r size equals: 2.
	self assert: count equals: 2.
	q add: #( 3 ).
	self assert: r size equals: 3.
	self assert: count equals: 3
]

{ #category : 'tests' }
DLUpdateTest >> testRandomChanges [

	self rules.
	self change: 1 times: 1000
]

{ #category : 'tests' }
DLUpdateTest >> testRandomChangesOfProgramsWithChoice [

	1 to: 200 do: [ :seed |
	self changeAll: (DLRandomRichProgram choiceSeed: seed) thenDo: [ :written | self assertRightChoicesOf: written ] ]
]

{ #category : 'tests' }
DLUpdateTest >> testRandomChangesOfRandomPrograms [
	"300 programs, and 5 times one to three changes of the facts of each."

	1 to: 300 do: [ :seed | self changeAll: (DLRandomProgram seed: seed) thenDo: [ :written | self assertSameAsFromNothing ] ]
]

{ #category : 'tests' }
DLUpdateTest >> testRandomChangesOfRichPrograms [
	"With records, sum types, components, and rules with `<=`."

	1 to: 400 do: [ :seed | self changeAll: (DLRandomRichProgram seed: seed) thenDo: [ :written | self assertSameAsFromNothing ] ]
]

{ #category : 'tests' }
DLUpdateTest >> testRemovedFactLeavesNoAnswerOnACircle [
	"1 and 2 prove each other once the edge from 0 is gone. Neither may stay."

	| edge reached |
	edge := program relation: 'edge' columns: #( from to ).
	reached := program relation: 'reached' columns: #( n ).
	reached add: #( 0 ).
	program rule: [ :a :b |
			reached @ { b } if: {
					(reached @ { a }).
					(edge @ {
						 a.
						 b }) } ].
	edge addAll: #( #( 0 1 ) #( 1 2 ) #( 2 1 ) ).
	self assert: 'reached' gives: #( #( 0 ) #( 1 ) #( 2 ) ).
	edge remove: #( 0 1 ).
	self assert: 'reached' gives: #( #( 0 ) )
]

{ #category : 'tests' }
DLUpdateTest >> testRuleAddedAfterAnAnswer [

	| p q |
	p := program relation: 'p' columns: #( n ).
	q := program relation: 'q' columns: #( n ).
	p add: #( 1 ).
	self assert: 'q' gives: #(  ).
	program rule: [ :a | q @ { a } if: p @ { a } ].
	self assert: 'q' gives: #( #( 1 ) ).
	program removeRule: program rules first.
	self assert: 'q' gives: #(  )
]
