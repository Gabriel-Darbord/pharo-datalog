"
I am a column of a relation: a name, and the name of a type. The type `any` takes all objects.
"
Class {
	#name : 'DLColumn',
	#superclass : 'Object',
	#instVars : [
		'name',
		'typeName'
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

{ #category : 'accessing' }
DLColumn >> name [

	^ name
]

{ #category : 'printing' }
DLColumn >> printOn: aStream [

	aStream nextPutAll: name.
	typeName = 'any' ifFalse: [
			aStream
				nextPut: $:;
				nextPutAll: typeName ]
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
