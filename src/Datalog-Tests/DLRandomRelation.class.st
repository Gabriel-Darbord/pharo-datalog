"
I am a relation of a random program: my name, the types of my columns, and my layer. The relations that have only facts are in the layer 0.
"
Class {
	#name : 'DLRandomRelation',
	#superclass : 'Object',
	#instVars : [
		'name',
		'types',
		'layer'
	],
	#category : 'Datalog-Tests-Random',
	#package : 'Datalog-Tests',
	#tag : 'Random'
}

{ #category : 'instance creation' }
DLRandomRelation class >> name: aString types: someNames layer: anInteger [

	^ self new setName: aString types: someNames layer: anInteger
]

{ #category : 'accessing' }
DLRandomRelation >> layer [

	^ layer
]

{ #category : 'accessing' }
DLRandomRelation >> name [

	^ name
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
