"
I am `as(term, type)`: the same value, said to be of another type.
"
Class {
	#name : 'DLCast',
	#superclass : 'DLTerm',
	#instVars : [
		'term',
		'typeName'
	],
	#category : 'Datalog-Core-Terms',
	#package : 'Datalog-Core',
	#tag : 'Terms'
}

{ #category : 'instance creation' }
DLCast class >> term: aTerm typeName: aString [

	^ self new setTerm: aTerm typeName: aString
]

{ #category : 'visiting' }
DLCast >> accept: aVisitor [

	^ aVisitor visitCast: self
]

{ #category : 'accessing' }
DLCast >> children [

	^ { term }
]

{ #category : 'compiling' }
DLCast >> expressionIn: aScope [

	^ term expressionIn: aScope
]

{ #category : 'initialization' }
DLCast >> setTerm: aTerm typeName: aString [

	term := aTerm.
	typeName := aString
]

{ #category : 'copying' }
DLCast >> takeNamesFrom: aRenaming [

	typeName := aRenaming typeInRule: typeName
]

{ #category : 'accessing' }
DLCast >> term [

	^ term
]

{ #category : 'accessing' }
DLCast >> typeName [

	^ typeName
]

{ #category : 'copying' }
DLCast >> withChildren: someNodes [

	^ self copy setTerm: someNodes first typeName: typeName
]

{ #category : 'testing' }
DLCast >> withoutCast [

	^ term withoutCast
]

{ #category : 'printing' }
DLCast >> writeOn: aStream [

	aStream nextPutAll: 'as('.
	term writeOn: aStream.
	aStream
		nextPutAll: ', ';
		nextPutAll: typeName;
		nextPut: $)
]
