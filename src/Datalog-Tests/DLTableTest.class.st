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
DLTableTest >> testAFactIsThereOnce [

	self assert: (table add: #( 1 2 )).
	self deny: (table add: #( 1 2 )).
	self deny: (table add: #( 1.0 2 )).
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
