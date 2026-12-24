"
I am the type of a column. A value can go from a rule to a column when its type is mine, or one of my subtypes.
"
Class {
	#name : 'DLType',
	#superclass : 'Object',
	#instVars : [
		'name'
	],
	#category : 'Datalog-Core-Types',
	#package : 'Datalog-Core',
	#tag : 'Types'
}

{ #category : 'accessing' }
DLType >> elements [
	"The types that I am the union of."

	^ { self }
]

{ #category : 'testing' }
DLType >> hasElementAbove: aType [

	^ false
]

{ #category : 'testing' }
DLType >> isEquivalentTo: aType [

	^ (self isSubtypeOf: aType) and: [ aType isSubtypeOf: self ]
]

{ #category : 'testing' }
DLType >> isPrimitive [
	"Am I made of numbers or strings?"

	^ true
]

{ #category : 'testing' }
DLType >> isRecord [

	^ false
]

{ #category : 'testing' }
DLType >> isRoot [

	^ false
]

{ #category : 'testing' }
DLType >> isSubtypeOf: aType [

	^ self == aType or: [ (self isUnder: aType) or: [ aType hasElementAbove: self ] ]
]

{ #category : 'testing' }
DLType >> isSum [

	^ false
]

{ #category : 'testing' }
DLType >> isUnder: aType [
	"Do the types that I am made from say that I am a subtype?"

	^ false
]

{ #category : 'testing' }
DLType >> isUnion [

	^ false
]

{ #category : 'accessing' }
DLType >> kind [
	"#number, #unsigned, #float, #symbol, or the name of a record or of a sum type."

	^ self root name
]

{ #category : 'accessing' }
DLType >> largestCommonWith: aType [
	"The largest types that are subtypes of both."

	| mine |
	(self isSubtypeOf: aType) ifTrue: [ ^ { self } ].
	(aType isSubtypeOf: self) ifTrue: [ ^ { aType } ].
	mine := self elements.
	^ aType elements select: [ :each | mine includes: each ]
]

{ #category : 'accessing' }
DLType >> name [

	^ name
]

{ #category : 'accessing' }
DLType >> name: aString [

	name := aString
]

{ #category : 'printing' }
DLType >> printOn: aStream [

	aStream nextPutAll: name
]

{ #category : 'accessing' }
DLType >> root [

	self subclassResponsibility
]
