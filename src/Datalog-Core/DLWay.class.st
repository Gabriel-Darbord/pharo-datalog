"
I am one way to compute a relation: a block, and the columns whose values it takes. I keep what the block answered for each values, so it runs once for them.
"
Class {
	#name : 'DLWay',
	#superclass : 'Object',
	#instVars : [
		'relation',
		'columns',
		'others',
		'block',
		'answers'
	],
	#category : 'Datalog-Core-Relations',
	#package : 'Datalog-Core',
	#tag : 'Relations'
}

{ #category : 'instance creation' }
DLWay class >> of: aRelation from: someColumns by: aBlock [
	"The columns are numbers."

	^ self new setRelation: aRelation columns: someColumns block: aBlock
]

{ #category : 'accessing' }
DLWay >> averageSize [
	"The number of tuples for one key, as far as I know. All the facts at once are probably many."

	| sizes |
	sizes := answers size min: 100.
	sizes = 0 ifTrue: [
			^ columns isEmpty
				  ifTrue: [ 1000 ]
				  ifFalse: [ 10 ] ].
	^ ((answers values first: sizes) sum: [ :each | each size ]) / sizes
]

{ #category : 'accessing' }
DLWay >> columns [

	^ columns
]

{ #category : 'computing' }
DLWay >> computeFor: aKey [

	| found |
	found := block valueWithArguments: aKey.
	others isEmpty ifTrue: [
			^ found
				  ifTrue: [ { (relation tupleFrom: aKey) } ]
				  ifFalse: [ #(  ) ] ].
	^ (found
		   collect: [ :each |
				   relation tupleFrom: (self tupleOf: aKey with: (others size = 1
							     ifTrue: [ { each } ]
							     ifFalse: [ each ])) ]
		   as: Set) asArray
]

{ #category : 'accessing' }
DLWay >> forget [

	answers := Dictionary new
]

{ #category : 'evaluating' }
DLWay >> in: aRelation [
	"Answer the same way for a copy of my relation."

	^ self class of: aRelation from: columns by: block
]

{ #category : 'testing' }
DLWay >> makesValues [
	"What I answer without a key is one collection, and with all the columns only yes or no."

	^ columns isNotEmpty and: [ others isNotEmpty ]
]

{ #category : 'initialization' }
DLWay >> setRelation: aRelation columns: someColumns block: aBlock [

	relation := aRelation.
	columns := someColumns.
	others := (1 to: relation arity) reject: [ :each | columns includes: each ].
	block := aBlock.
	self forget
]

{ #category : 'computing' }
DLWay >> tupleOf: aKey with: someValues [

	| tuple |
	someValues size = others size ifFalse: [ relation refuseAnswer: someValues size: others size ].
	tuple := Array new: relation arity.
	columns withIndexDo: [ :each :index | tuple at: each put: (aKey at: index) ].
	others withIndexDo: [ :each :index | tuple at: each put: (someValues at: index) ].
	^ tuple
]

{ #category : 'accessing' }
DLWay >> tuplesFor: aKey [
	"The key has the values of my columns."

	^ answers at: aKey ifAbsent: [
			  | key |
			  key := aKey copy.
			  answers at: key put: (self computeFor: key) ]
]
