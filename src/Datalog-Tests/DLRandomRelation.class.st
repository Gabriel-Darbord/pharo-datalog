"
I am a relation of a random program: my name, the types of my columns, and my layer. The relations that have only facts are in the layer 0. My key is the numbers of the columns after `choice-domain`, or nil.
"
Class {
	#name : 'DLRandomRelation',
	#superclass : 'Object',
	#instVars : [
		'name',
		'types',
		'layer',
		'key'
	],
	#category : 'Datalog-Tests-Random',
	#package : 'Datalog-Tests',
	#tag : 'Random'
}

{ #category : 'instance creation' }
DLRandomRelation class >> name: aString types: someNames layer: anInteger [

	^ self new setName: aString types: someNames layer: anInteger
]

{ #category : 'initialization' }
DLRandomRelation >> beginWithParameter [
	"The first column has the type that the component is given."

	types := { #K } , types allButFirst
]

{ #category : 'accessing' }
DLRandomRelation >> key [

	^ key
]

{ #category : 'accessing' }
DLRandomRelation >> key: someNumbers [

	key := someNumbers
]

{ #category : 'accessing' }
DLRandomRelation >> layer [

	^ layer
]

{ #category : 'accessing' }
DLRandomRelation >> name [

	^ name
]

{ #category : 'copying' }
DLRandomRelation >> named: aString argument: aType [
	"The relation of an instance. What is around the instance comes a layer before."

	^ self copy
		  setName: aString
		  types: (types collect: [ :each |
					   each = #K
						   ifTrue: [ aType ]
						   ifFalse: [ each ] ])
		  layer: layer + 1
]

{ #category : 'initialization' }
DLRandomRelation >> setName: aString types: someNames layer: anInteger [

	name := aString.
	types := someNames.
	layer := anInteger
]

{ #category : 'accessing' }
DLRandomRelation >> types [

	^ types
]
