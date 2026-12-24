"
I am a relation made from a collection of objects: one fact for each, and what a selector or a block answers for it in each column.

	| program |
	program := DLProgram new.
	program
		relation: 'method'
		of: [ OrderedCollection methods ]
		columns: { #method -> #yourself. #selector. #class -> #methodClass. #size -> [ :each | each ast statements size ] }.
	program ask: [ :m | (program relationNamed: 'method') @ { m. #do:. DLTerm any. DLTerm any } ]

A column is a name with its selector or its block. A name alone is its own selector.

When a column is the object itself, with `#yourself`, I copy no fact: a rule reads the objects and takes what it uses. I make the facts, and an index, only when a rule looks for a value in another column, or when there is no column for the object. A Set is read as it is, and any other collection is put in a Set.

The collection can be a block, which `program refresh` asks again.
"
Class {
	#name : 'DLObjectsRelation',
	#superclass : 'DLFixedRelation',
	#instVars : [
		'source',
		'getters',
		'objects',
		'isFilled'
	],
	#category : 'Datalog-Core-Relations',
	#package : 'Datalog-Core',
	#tag : 'Relations'
}

{ #category : 'instance creation' }
DLObjectsRelation class >> named: aString of: aCollectionOrBlock columns: someColumns in: aProgram [
	"A column is a name, or an association between a name and a selector or a block."

	| pairs |
	pairs := someColumns collect: [ :each |
			         (each isKindOf: Association)
				         ifTrue: [ each ]
				         ifFalse: [ each -> each asSymbol ] ].
	^ (self named: aString columns: (pairs collect: [ :each | each key ]) in: aProgram)
		  setSource: aCollectionOrBlock
		  getters: (pairs collect: [ :each | each value ] as: Array)
]

{ #category : 'answers' }
DLObjectsRelation >> bringUpToDate [

	self fill
]

{ #category : 'planning' }
DLObjectsRelation >> canReadObjectsFor: someColumns [
	"Without a copy of the facts: when each object is another fact, and nothing is known but the object itself."

	^ isFilled not and: [ self objectColumn > 0 and: [ someColumns isEmpty or: [ someColumns includes: self objectColumn ] ] ]
]

{ #category : 'planning' }
DLObjectsRelation >> cardinality [

	^ isFilled
		  ifTrue: [ table count ]
		  ifFalse: [ self objects size ]
]

{ #category : 'copying' }
DLObjectsRelation >> copyIn: aProgram [

	^ (super copyIn: aProgram)
		  setSource: source getters: getters;
		  refresh;
		  yourself
]

{ #category : 'evaluation' }
DLObjectsRelation >> fill [
	"Make the facts, for a reader who needs them all or looks for one by its values."

	isFilled ifTrue: [ ^ self ].
	table reset.
	self objects do: [ :object | table add: ((1 to: self arity) collect: [ :each | self value: each of: object ] as: Array) ].
	table catchUp.
	isFilled := true
]

{ #category : 'planning' }
DLObjectsRelation >> matchesFor: someColumns [
	"The object itself has one fact. For other columns, look at some of the objects."

	| seen sample |
	isFilled ifTrue: [ ^ super matchesFor: someColumns ].
	someColumns isEmpty ifTrue: [ ^ self objects size ].
	(someColumns includes: self objectColumn) ifTrue: [ ^ 1 ].
	self objects isEmpty ifTrue: [ ^ 0 ].
	seen := Set new.
	sample := 0.
	self objects do: [ :object |
			sample := sample + 1.
			seen add: (someColumns collect: [ :each | self value: each of: object ]).
			sample >= 200 ifTrue: [ ^ sample / seen size ] ].
	^ sample / seen size
]

{ #category : 'accessing' }
DLObjectsRelation >> objectColumn [
	"The number of the column that has the object itself, or 0."

	^ getters indexOf: #yourself
]

{ #category : 'accessing' }
DLObjectsRelation >> objects [
	"Asked once, until the program is refreshed. A Set tells at once whether an object is there."

	^ objects ifNil: [
			  | found |
			  found := source isBlock
				           ifTrue: [ source value ]
				           ifFalse: [ source ].
			  objects := (self objectColumn = 0 or: [ found class == Set ])
				             ifTrue: [ found ]
				             ifFalse: [ found asSet ] ]
]

{ #category : 'explaining' }
DLObjectsRelation >> originOfFacts [

	^ 'from an object'
]

{ #category : 'private' }
DLObjectsRelation >> refresh [

	objects := nil.
	table reset.
	isFilled := false
]

{ #category : 'initialization' }
DLObjectsRelation >> setSource: aCollectionOrBlock getters: someGetters [

	source := aCollectionOrBlock.
	getters := someGetters.
	isFilled := false
]

{ #category : 'planning' }
DLObjectsRelation >> stepsOn: aViewOrNil known: someColumns keys: someExpressions once: aBoolean do: aBlock [

	| step |
	(self canReadObjectsFor: someColumns) ifFalse: [
			self fill.
			^ super
				  stepsOn: nil
				  known: someColumns
				  keys: someExpressions
				  once: aBoolean
				  do: aBlock ].
	step := DLReadObjects new
		        relation: self known: someColumns keys: someExpressions;
		        yourself.
	aBlock value: step.
	^ step
]

{ #category : 'accessing' }
DLObjectsRelation >> value: aColumn of: anObject [

	| getter value |
	getter := getters at: aColumn.
	value := getter == #yourself
		         ifTrue: [ anObject ]
		         ifFalse: [ getter value: anObject ].
	^ (program arithmeticFor: nil) stored: value ifNot: [ value ]
]
