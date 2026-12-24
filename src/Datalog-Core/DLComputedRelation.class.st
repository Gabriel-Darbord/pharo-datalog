"
I am a relation that blocks compute, when the values of some columns are known.

	| program parent above |
	program := DLProgram new.
	parent := program computedRelation: 'parent' columns: #( class parent ).
	parent from: #( class ) by: [ :class | class superclass ifNil: [ #(  ) ] ifNotNil: [ :found | { found } ] ].
	parent from: #( parent ) by: [ :class | class subclasses ].
	above := program relation: 'above' columns: #( class parent ).
	program rule: [ :a :b | above @ { a. b } if: parent @ { a. b } ].
	program rule: [ :a :b :c | above @ { a. c } if: { above @ { a. b }. parent @ { b. c } } ].
	program ask: [ :x | above @ { OrderedCollection. x } ]

A block takes the known values. It answers a collection with the values of the other column, or with a collection of values for each fact when there are several others. When it takes all the columns, it answers a boolean.

A rule can use me only where the values that one of my blocks needs are known. The rules choose the order of their parts to make it so.
"
Class {
	#name : 'DLComputedRelation',
	#superclass : 'DLFixedRelation',
	#instVars : [
		'ways'
	],
	#category : 'Datalog-Core-Relations',
	#package : 'Datalog-Core',
	#tag : 'Relations'
}

{ #category : 'answers' }
DLComputedRelation >> bringUpToDate [

	| way tuples |
	way := self wayFor: #(  ) ifNone: [ DLError signal: self printString , ' cannot be listed: ' , self needs ].
	tuples := way tuplesFor: #(  ).
	table count = tuples size ifTrue: [ ^ self ].
	table reset.
	table addAll: tuples
]

{ #category : 'planning' }
DLComputedRelation >> cardinality [

	^ 0
]

{ #category : 'copying' }
DLComputedRelation >> copyIn: aProgram [

	^ (super copyIn: aProgram) copyWays: ways
]

{ #category : 'copying' }
DLComputedRelation >> copyWays: someWays [

	ways := someWays collect: [ :each | each in: self ]
]

{ #category : 'declaring' }
DLComputedRelation >> from: someNames by: aBlock [
	"The block has an argument for each named column, and answers the values of the others. Without a name, it answers all the facts."

	| numbers |
	numbers := someNames
		           collect: [ :label |
				           (1 to: columns size)
					           detect: [ :each | (columns at: each) name = label asString ]
					           ifNone: [ DLError signal: name , ' has no column ' , label asString ] ]
		           as: Array.
	ways add: (DLWay of: self from: numbers by: aBlock).
	program forgetAnswers
]

{ #category : 'answers' }
DLComputedRelation >> includes: aFact [

	| tuple way |
	tuple := self tupleFrom: aFact.
	way := self wayFor: (1 to: self arity) ifNone: [ self error: 'I have no block' ].
	^ (way tuplesFor: (way columns collect: [ :each | tuple at: each ])) includes: tuple
]

{ #category : 'initialization' }
DLComputedRelation >> initialize [

	super initialize.
	ways := OrderedCollection new
]

{ #category : 'testing' }
DLComputedRelation >> isListable [

	^ self isReadyWith: #(  )
]

{ #category : 'planning' }
DLComputedRelation >> isReadyWith: someColumns [

	self wayFor: someColumns ifNone: [ ^ false ].
	^ true
]

{ #category : 'testing' }
DLComputedRelation >> makesValues [

	^ ways anySatisfy: [ :each | each makesValues ]
]

{ #category : 'planning' }
DLComputedRelation >> matchesFor: someColumns [

	^ (self wayFor: someColumns ifNone: [ ^ 0 ]) averageSize
]

{ #category : 'planning' }
DLComputedRelation >> needs [
	"Say which values make me ready."

	^ String streamContents: [ :stream |
			  stream nextPutAll: 'it is computed from '.
			  ways
				  do: [ :way |
				  way columns do: [ :each | stream nextPutAll: (columns at: each) name ] separatedBy: [ stream nextPutAll: ' and ' ] ]
				  separatedBy: [ stream nextPutAll: ', or from ' ] ]
]

{ #category : 'explaining' }
DLComputedRelation >> originOfFacts [

	^ 'from a block'
]

{ #category : 'private' }
DLComputedRelation >> refresh [

	ways do: [ :each | each forget ].
	table reset
]

{ #category : 'accessing' }
DLComputedRelation >> refuseAnswer: someValues size: anInteger [

	DLError signal: (String streamContents: [ :stream |
				 stream
					 nextPutAll: 'A block of ';
					 print: self;
					 nextPutAll: ' answered ';
					 print: someValues;
					 nextPutAll: ', and ';
					 print: anInteger;
					 nextPutAll: ' values are missing' ])
]

{ #category : 'planning' }
DLComputedRelation >> stepsOn: aViewOrNil known: someColumns keys: someExpressions once: aBoolean do: aBlock [

	| step |
	step := DLCompute new
		        way: (self wayFor: someColumns ifNone: [ self error: 'The planner asked too early' ])
		        known: someColumns
		        keys: someExpressions;
		        yourself.
	aBlock value: step.
	^ step
]

{ #category : 'accessing' }
DLComputedRelation >> wayFor: someColumns ifNone: aBlock [
	"The one that uses the most of the known columns."

	| best |
	ways do: [ :each |
			((someColumns includesAll: each columns) and: [ best isNil or: [ each columns size > best columns size ] ]) ifTrue: [
				best := each ] ].
	^ best ifNil: aBlock
]
