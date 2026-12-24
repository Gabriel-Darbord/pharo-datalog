"
I am a relation of two columns: an object of a collection, and each of the several values that a selector or a block answers for it.

	| program |
	program := DLProgram new.
	program
		relation: 'sends'
		of: [ OrderedCollection methods ]
		to: #messages
		columns: #( method selector ).
	program ask: 'sends(m, ""do:"")'

I ask an object for its values only when a rule needs them. The first rule that looks for a value makes an index of all the objects.

The collection can be a block, which `program refresh` asks again.
"
Class {
	#name : 'DLManyValuesRelation',
	#superclass : 'DLComputedRelation',
	#instVars : [
		'source',
		'getter',
		'objects',
		'index'
	],
	#category : 'Datalog-Core-Relations',
	#package : 'Datalog-Core',
	#tag : 'Relations'
}

{ #category : 'instance creation' }
DLManyValuesRelation class >> named: aString of: aCollectionOrBlock to: aSelectorOrBlock columns: someColumns in: aProgram [

	someColumns size = 2 ifFalse: [ DLError signal: aString , ' has two columns: the object and one of its values' ].
	^ (self named: aString columns: someColumns in: aProgram) setSource: aCollectionOrBlock getter: aSelectorOrBlock
]

{ #category : 'copying' }
DLManyValuesRelation >> copyIn: aProgram [

	^ (super copyIn: aProgram) setSource: source getter: getter
]

{ #category : 'private' }
DLManyValuesRelation >> facts [

	^ Array streamContents: [ :stream |
			  self objects do: [ :object |
					  (getter value: object) do: [ :value |
							  stream nextPut: {
									  object.
									  value } ] ] ]
]

{ #category : 'private' }
DLManyValuesRelation >> index [
	"The objects by value. An object that answers a value twice is there once."

	^ index ifNil: [
			  index := Dictionary new.
			  self objects do: [ :object |
				  (getter value: object) asSet do: [ :value | (index at: value ifAbsentPut: [ OrderedCollection new ]) add: object ] ].
			  index ]
]

{ #category : 'planning' }
DLManyValuesRelation >> matchesFor: someColumns [
	"Look at the values of some of the objects."

	| sample count values |
	sample := self sample.
	values := Set new.
	count := sample
		         sum: [ :each |
				         | found |
				         found := getter value: each.
				         values addAll: found.
				         found size ]
		         ifEmpty: [ 0 ].
	count = 0 ifTrue: [ ^ 0 ].
	someColumns size = 2 ifTrue: [ ^ 1 ].
	(someColumns includes: 1) ifTrue: [ ^ count / sample size ].
	(someColumns includes: 2) ifTrue: [
		^ index ifNil: [ count / values size ] ifNotNil: [ count / sample size * self objects size / (index size max: 1) ] ].
	^ count / sample size * self objects size
]

{ #category : 'private' }
DLManyValuesRelation >> objects [

	^ objects ifNil: [
			  objects := DLObjectSet from: (source isBlock
					              ifTrue: [ source value ]
					              ifFalse: [ source ]) ]
]

{ #category : 'explaining' }
DLManyValuesRelation >> originOfFacts [

	^ 'from an object'
]

{ #category : 'private' }
DLManyValuesRelation >> refresh [

	super refresh.
	objects := nil.
	index := nil
]

{ #category : 'planning' }
DLManyValuesRelation >> sample [

	| sample |
	sample := OrderedCollection new.
	self objects do: [ :each |
			sample size = 200 ifTrue: [ ^ sample ].
			sample add: each ].
	^ sample
]

{ #category : 'initialization' }
DLManyValuesRelation >> setSource: aCollectionOrBlock getter: aSelectorOrBlock [

	source := aCollectionOrBlock.
	getter := aSelectorOrBlock.
	ways := OrderedCollection new.
	self
		from: { columns first } by: [ :object | self valuesOf: object ];
		from: { columns second } by: [ :value | self index at: value ifAbsent: [ #(  ) ] ];
		from: #(  ) by: [ self facts ]
]

{ #category : 'private' }
DLManyValuesRelation >> valuesOf: anObject [

	^ (self objects includes: anObject)
		  ifTrue: [ getter value: anObject ]
		  ifFalse: [ #(  ) ]
]
