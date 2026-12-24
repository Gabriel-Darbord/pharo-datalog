"
I test the store of facts: tables, their indexes, their rounds and their holes.
"
Class {
	#name : 'DLTableTest',
	#superclass : 'TestCase',
	#instVars : [
		'table'
	],
	#category : 'Datalog-Tests-Core',
	#package : 'Datalog-Tests',
	#tag : 'Core'
}

{ #category : 'running' }
DLTableTest >> setUp [

	super setUp.
	table := DLTable arity: 2
]

{ #category : 'tests' }
DLTableTest >> testAColumnTakesAnyObject [
	"The first values are small numbers, and the ones after them are not."

	| facts |
	facts := OrderedCollection new.
	1 to: 20 do: [ :each |
			facts add: {
					each.
					(16rFFFFFFFF - each) } ].
	facts addAll: {
			{ -1. 21 }.
			{ 22. 16r100000000 }.
			{ nil. 'a' }.
			{
				1.5.
				(2 raisedTo: 100) }.
			{ #b. 0 } }.
	table addAll: facts.
	self assert: table asArray equals: facts asArray.
	facts do: [ :each |
			self assert: (table includes: each).
			self deny: (table add: each) ].
	self assert: (table indexOn: #( 1 )) distinctCount > 15.
	self assert: (table remove: { nil. 'a' }).
	self deny: (table includes: { nil. 'a' }).
	self assert: table count equals: facts size - 1
]

{ #category : 'tests' }
DLTableTest >> testAFactIsThereOnce [

	self assert: (table add: #( 1 2 )).
	self deny: (table add: #( 1 2 )).
	self deny: (table add: #( 1.0 2 )).
	self assert: table asArray equals: #( #( 1 2 ) )
]

{ #category : 'tests' }
DLTableTest >> testATupleComesAndGoes [
	"Its holes do not stay in the way: a look for it would take longer each time."

	| index position met |
	index := table indexOn: #( 1 ).
	table add: #( 1 0 ).
	1000 timesRepeat: [
			table add: #( 1 2 ).
			table catchUp.
			table remove: #( 1 2 ) ].
	self assert: table asArray equals: #( #( 1 0 ) ).
	self assert: (index positionLike: #( 1 nil )) equals: 1.
	{
		index.
		(table indexOn: #( 1 2 )) } do: [ :each |
			met := 0.
			each heads do: [ :head |
					position := head.
					[ position = 0 ] whileFalse: [
							met := met + 1.
							position := each nexts at: position ] ].
			self assert: met equals: 1 ]
]

{ #category : 'tests' }
DLTableTest >> testATupleIsACopy [

	| given |
	given := { 1. 2 }.
	table add: given.
	given at: 1 put: 3.
	table asArray first at: 2 put: 4.
	self assert: table asArray equals: #( #( 1 2 ) )
]

{ #category : 'tests' }
DLTableTest >> testCompactKeepsFactsRoundsAndIndexes [

	| index |
	index := table indexOn: #( 2 ).
	1 to: 200 do: [ :each |
			table add: {
					each.
					(each \\ 5) }.
			each \\ 50 = 0 ifTrue: [ table mark ] ].
	1 to: 150 do: [ :each |
			table remove: {
					each.
					(each \\ 5) } ].
	self assert: table hasManyHoles.
	table compact.
	self assert: table size equals: 50.
	self assert: (table asArray collect: [ :each | each first ]) equals: (151 to: 200) asArray.
	self assert: (table roundOf: 1) equals: 4.
	self assert: (table indexOn: #( 2 )) identicalTo: index.
	self assert: (table includes: #( 151 1 ))
]

{ #category : 'tests' }
DLTableTest >> testManyFacts [

	1 to: 5000 do: [ :each |
			table add: {
					each.
					(each \\ 7) } ].
	self assert: table count equals: 5000.
	1 to: 5000 do: [ :each |
			self assert: (table includes: {
						 each.
						 (each \\ 7) }) ].
	self deny: (table includes: #( 1 2 ))
]

{ #category : 'tests' }
DLTableTest >> testMatchesAreEstimatedFromTheDifferentValues [

	1 to: 20000 do: [ :each |
			table add: {
					each.
					(each \\ 10) } ].
	self assert: (table matchesFor: #(  )) equals: 20000.
	self assert: (table matchesFor: #( 1 2 )) equals: 1.
	self assert: ((table matchesFor: #( 1 )) between: 0.5 and: 2).
	self assert: ((table matchesFor: #( 2 )) between: 1000 and: 4000)
]

{ #category : 'tests' }
DLTableTest >> testNoColumn [

	| nullary |
	nullary := DLTable arity: 0.
	self deny: (nullary includes: #(  )).
	self assert: (nullary add: #(  )).
	self deny: (nullary add: #(  )).
	self assert: nullary count equals: 1
]

{ #category : 'tests' }
DLTableTest >> testRemovedFactIsGone [

	table addAll: #( #( 1 2 ) #( 3 4 ) ).
	self assert: (table remove: #( 1 2 )).
	self deny: (table remove: #( 1 2 )).
	self deny: (table includes: #( 1 2 )).
	self assert: table asArray equals: #( #( 3 4 ) ).
	self assert: (table add: #( 1 2 )).
	self assert: table count equals: 2
]

{ #category : 'tests' }
DLTableTest >> testRounds [

	table
		add: #( 1 1 );
		mark;
		mark;
		add: #( 2 2 );
		add: #( 3 3 );
		mark.
	self assert: (#( 1 2 3 ) collect: [ :each | table roundOf: each ]) equals: #( 1 3 3 ).
	self assert: (#( 0 1 2 3 ) collect: [ :each | table endOfRound: each ]) equals: #( 0 1 1 3 )
]

{ #category : 'tests' }
DLTableTest >> testTheHolesOfAnIndex [
	"An index does not give a removed tuple, whether it was made before or after the removal."

	| before after |
	before := table indexOn: #( 1 ).
	table addAll: #( #( 1 2 ) #( 1 3 ) #( 2 4 ) ).
	table catchUp.
	table remove: #( 1 3 ).
	after := table indexOn: #( 2 ).
	self assert: (before positionLike: #( 1 0 )) equals: 1.
	self assert: (after positionLike: #( 0 3 )) equals: 0.
	table remove: #( 1 2 ).
	self assert: (before positionLike: #( 1 0 )) equals: 0.
	self assert: table asArray equals: #( #( 2 4 ) )
]

{ #category : 'tests' }
DLTableTest >> testTrimmedTableGrowsAgain [

	| index |
	index := table indexOn: #( 2 ).
	1 to: 100 do: [ :each |
			table add: {
					each.
					(each \\ 5) } ].
	table
		catchUp;
		trim.
	self assert: (table stores collect: [ :each | each size ]) equals: #( 128 128 ).
	101 to: 130 do: [ :each |
			table add: {
					each.
					(each \\ 5) } ].
	table
		catchUp;
		trim.
	self assert: (table stores collect: [ :each | each size ]) equals: #( 130 130 ).
	self assert: index nexts size equals: 130.
	131 to: 300 do: [ :each |
			table add: {
					each.
					(each \\ 5) } ].
	table catchUp.
	self assert: table count equals: 300.
	1 to: 300 do: [ :each |
			self
				assert: (table positionOf: {
							 each.
							 (each \\ 5) })
				equals: each ].
	self assert: (index positionLike: #( 0 3 )) equals: 298
]

{ #category : 'tests' }
DLTableTest >> testTuplesComeAndGoByChance [
	"The buckets of the second column are long: most holes are deep in them."

	| random index expected |
	random := Random seed: 5.
	index := table indexOn: #( 2 ).
	expected := Set new.
	5000 timesRepeat: [
			| tuple |
			tuple := {
				         (random nextInteger: 100).
				         (random nextInteger: 4) }.
			(random nextInteger: 5) > 2
				ifTrue: [
						table add: tuple.
						expected add: tuple ]
				ifFalse: [
						table remove: tuple.
						expected remove: tuple ifAbsent: [ ] ].
			(random nextInteger: 10) = 1 ifTrue: [ table catchUp ] ].
	table catchUp.
	self assert: table asArray asSet equals: expected.
	1 to: 4 do: [ :each |
			| found position |
			found := Set new.
			position := index positionLike: {
					            nil.
					            each }.
			[ position = 0 ] whileFalse: [
					(table tupleAt: position) ifNotNil: [ :tuple | tuple second = each ifTrue: [ found add: tuple ] ].
					position := index nexts at: position ].
			self assert: found equals: (expected select: [ :tuple | tuple second = each ]) ]
]
