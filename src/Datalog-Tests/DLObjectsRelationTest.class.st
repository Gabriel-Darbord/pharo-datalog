"
I test the relations made from a collection of objects.
"
Class {
	#name : 'DLObjectsRelationTest',
	#superclass : 'DLTestCase',
	#category : 'Datalog-Tests-Relations',
	#package : 'Datalog-Tests',
	#tag : 'Relations'
}

{ #category : 'tests' }
DLObjectsRelationTest >> pointsFrom: aCollectionOrBlock [

	^ program relation: 'point' of: aCollectionOrBlock columns: {
			  (#point -> #yourself).
			  #x.
			  (#height -> #y) }
]

{ #category : 'tests' }
DLObjectsRelationTest >> testAnswersAreTheObjects [

	| points high |
	points := {
		          (1 @ 5).
		          (2 @ 9) }.
	high := program relation: 'high' columns: #( point ).
	self pointsFrom: points.
	program rule: [ :p :h |
			high @ { p } if: {
					((program relationNamed: 'point') @ {
						 p.
						 DLTerm any.
						 h }).
					(h > 6) } ].
	self assert: high asArray first first identicalTo: points second
]

{ #category : 'tests' }
DLObjectsRelationTest >> testChangeOfAnotherRelation [

	| point asked answer |
	point := self pointsFrom: ((1 to: 5) collect: [ :each | each @ each ]).
	asked := program relation: 'asked' columns: #( x ).
	answer := program relation: 'answer' columns: #( point ).
	program rule: [ :p :x |
			answer @ { p } if: {
					(asked @ { x }).
					(point @ {
						 p.
						 x.
						 DLTerm any }) } ].
	asked add: #( 2 ).
	self assert: 'answer' gives: { { (2 @ 2) } }.
	asked add: #( 3 ).
	self assert: 'answer' gives: {
			{ (2 @ 2) }.
			{ (3 @ 3) } }.
	asked remove: #( 2 ).
	self assert: 'answer' gives: { { (3 @ 3) } }
]

{ #category : 'tests' }
DLObjectsRelationTest >> testCopyOfTheProgram [

	| copy |
	self pointsFrom: { (1 @ 5) }.
	self assert: 'point' gives: { {
			(1 @ 5).
			1.
			5 } }.
	copy := program copyWithoutAnswers.
	self assert: (copy relationNamed: 'point') asArray equals: { {
			(1 @ 5).
			1.
			5 } }
]

{ #category : 'tests' }
DLObjectsRelationTest >> testKnownObject [

	| point asked answer |
	point := self pointsFrom: {
			         (1 @ 5).
			         (2 @ 9) }.
	asked := program relation: 'asked' columns: #( point ).
	answer := program relation: 'answer' columns: #( point height ).
	asked addAll: {
			{ (2 @ 9) }.
			{ (7 @ 7) } }.
	program rule: [ :p :h |
			answer @ {
				p.
				h } if: {
					(asked @ { p }).
					(point @ {
						 p.
						 DLTerm any.
						 h }) } ].
	self assert: 'answer' gives: { {
			(2 @ 9).
			9 } }
]

{ #category : 'tests' }
DLObjectsRelationTest >> testListsItsFacts [

	| point |
	point := self pointsFrom: {
			         (1 @ 5).
			         (2 @ 9) }.
	self assert: 'point' gives: {
			{
				(1 @ 5).
				1.
				5 }.
			{
				(2 @ 9).
				2.
				9 } }.
	self assert: point size equals: 2.
	self assert: (point includes: {
				 (1 @ 5).
				 1.
				 5 }).
	self deny: (point includes: {
				 (1 @ 5).
				 1.
				 6 })
]

{ #category : 'tests' }
DLObjectsRelationTest >> testLooksUpByValue [

	| point pair |
	point := self pointsFrom: ((1 to: 20) collect: [ :each | each @ (each \\ 10) ]).
	pair := program relation: 'pair' columns: #( a b ).
	program rule: [ :a :b :h |
			pair @ {
				a.
				b } if: {
					(point @ {
						 DLTerm any.
						 a.
						 h }).
					(point @ {
						 DLTerm any.
						 b.
						 h }).
					(a < b) } ].
	self assert: 'pair' gives: ((1 to: 10) collect: [ :each |
				 {
					 each.
					 (each + 10) } ])
]

{ #category : 'tests' }
DLObjectsRelationTest >> testNegation [

	| point asked answer |
	point := self pointsFrom: {
			         (1 @ 5).
			         (2 @ 9) }.
	asked := program relation: 'asked' columns: #( point ).
	answer := program relation: 'answer' columns: #( point ).
	asked addAll: {
			{ (2 @ 9) }.
			{ (7 @ 7) } }.
	program rule: [ :p |
			answer @ { p } if: {
					(asked @ { p }).
					(point @ {
						 p.
						 DLTerm any.
						 DLTerm any }) not } ].
	self assert: 'answer' gives: { { (7 @ 7) } }
]

{ #category : 'tests' }
DLObjectsRelationTest >> testNoRuleGivesAFact [

	| point |
	point := self pointsFrom: { (1 @ 5) }.
	program rule: [
			point @ {
				(2 @ 2).
				2.
				2 } ].
	self should: [ program check ] report: #( fixed )
]

{ #category : 'tests' }
DLObjectsRelationTest >> testNobodyAddsAFact [

	| point |
	point := self pointsFrom: { (1 @ 5) }.
	self
		should: [
				point add: {
						(2 @ 2).
						2.
						2 } ]
		raise: DLError.
	self
		should: [
				point remove: {
						(1 @ 5).
						1.
						5 } ]
		raise: DLError
]

{ #category : 'tests' }
DLObjectsRelationTest >> testObjectsWithTheSameValuesAreOneFact [

	program relation: 'length' of: #( 'one' 'two' 'three' ) columns: #( size ).
	self assert: 'length' gives: #( #( 3 ) #( 5 ) )
]

{ #category : 'tests' }
DLObjectsRelationTest >> testReadsWithoutCopy [
	"The objects are read where they are: the relation makes no fact."

	| source point wide |
	source := Set withAll: {
			          (1 @ 5).
			          (2 @ 9).
			          (3 @ 9) }.
	point := self pointsFrom: source.
	wide := program relation: 'wide' columns: #( point ).
	program rule: [ :p :w |
			wide @ { p } if: {
					(point @ {
						 p.
						 w.
						 DLTerm any }).
					(w >= 2) } ].
	self assert: 'wide' gives: {
			{ (2 @ 9) }.
			{ (3 @ 9) } }.
	self assert: point objects identicalTo: source.
	self assertEmpty: point table
]

{ #category : 'tests' }
DLObjectsRelationTest >> testRefreshAsksTheBlockAgain [

	| found many |
	found := #( 1 2 ).
	program relation: 'number' of: [ found ] columns: { (#n -> #yourself) }.
	many := program relation: 'big' columns: #( n ).
	program rule: [ :n |
			many @ { n } if: {
					((program relationNamed: 'number') @ { n }).
					(n > 1) } ].
	self assert: 'big' gives: #( #( 2 ) ).
	found := #( 1 2 3 ).
	self assert: 'big' gives: #( #( 2 ) ).
	program refresh.
	self assert: 'big' gives: #( #( 2 ) #( 3 ) )
]

{ #category : 'tests' }
DLObjectsRelationTest >> testRefreshFindsAnObjectThatChanged [
	"A string in a relation is found by the hash it had. After a change of the string, only a refresh finds it again."

	| name long |
	name := 'abc' copy.
	program relation: 'name' of: [ { name } ] columns: {
			(#name -> #yourself).
			#size }.
	long := program relation: 'answer' columns: #( name size ).
	program rule: [ :n :s |
			long @ {
				n.
				s } if: (program relationNamed: 'name') @ {
					n.
					s } ].
	self assert: 'answer' gives: #( #( 'abc' 3 ) ).
	name at: 1 put: $x.
	program refresh.
	self assert: (long includes: #( 'xbc' 3 )).
	self deny: (long includes: #( 'abc' 3 ))
]

{ #category : 'tests' }
DLObjectsRelationTest >> testSameValueInTwoColumns [

	| point answer |
	point := self pointsFrom: {
			         (1 @ 5).
			         (9 @ 9) }.
	answer := program relation: 'answer' columns: #( n ).
	program rule: [ :n |
			answer @ { n } if: point @ {
					DLTerm any.
					n.
					n } ].
	self assert: 'answer' gives: #( #( 9 ) )
]
