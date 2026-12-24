"
I am a column of a relation: a name, and the name of a type. The type `any` takes all objects.
"
Class {
	#name : 'DLColumn',
	#superclass : 'Object',
	#instVars : [
		'name',
		'typeName',
		'place'
	],
	#category : 'Datalog-Core-Rules',
	#package : 'Datalog-Core',
	#tag : 'Rules'
}

{ #category : 'instance creation' }
DLColumn class >> from: anObject [
	"Answer a column for a name, or for an association between a name and the name of a type."

	^ anObject isString
		  ifTrue: [ self name: anObject typeName: 'any' ]
		  ifFalse: [ self name: anObject key typeName: anObject value ]
]

{ #category : 'instance creation' }
DLColumn class >> name: aString typeName: anotherString [

	^ self new setName: aString asString typeName: anotherString asString
]

{ #category : 'testing' }
DLColumn >> hasType [

	^ typeName ~= 'any'
]

{ #category : 'accessing' }
DLColumn >> name [

	^ name
]

{ #category : 'accessing' }
DLColumn >> place [

	^ place
]

{ #category : 'accessing' }
DLColumn >> place: aPlace [

	place := aPlace
]

{ #category : 'printing' }
DLColumn >> printOn: aStream [

	aStream nextPutAll: name.
	typeName = 'any' ifFalse: [
			aStream
				nextPut: $:;
				nextPutAll: typeName ]
]

{ #category : 'copying' }
DLColumn >> renamedBy: aRenaming [
	"Answer a copy of me for an instance of a component."

	^ (self class name: name typeName: (aRenaming type: typeName))
		  place: (aRenaming place: place);
		  yourself
]

{ #category : 'initialization' }
DLColumn >> setName: aString typeName: anotherString [

	name := aString.
	typeName := anotherString
]

{ #category : 'accessing' }
DLColumn >> typeName [

	^ typeName
]
