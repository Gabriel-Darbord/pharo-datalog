"
I am a type whose values are made from other values. No other type is my subtype, but for the other names that I have.
"
Class {
	#name : 'DLCompoundType',
	#superclass : 'DLType',
	#instVars : [
		'types'
	],
	#category : 'Datalog-Core-Types',
	#package : 'Datalog-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
DLCompoundType class >> named: aString in: aDLTypes [
	"The fields can be of types that are found later, me included."

	^ self new
		  name: aString asSymbol;
		  setTypes: aDLTypes;
		  yourself
]

{ #category : 'accessing' }
DLCompoundType >> fieldsOf: aTagOrNil [
	"The fields of the values made with this branch, or with none, or nil when no value of mine is made so."

	self subclassResponsibility
]

{ #category : 'testing' }
DLCompoundType >> hasNil [

	^ false
]

{ #category : 'testing' }
DLCompoundType >> isPrimitive [

	^ false
]

{ #category : 'converting' }
DLCompoundType >> open: anObject do: aBlock ifNot: anotherBlock [
	"Give the branch, the fields and the values that the object stands for."

	self subclassResponsibility
]

{ #category : 'accessing' }
DLCompoundType >> root [

	^ self
]

{ #category : 'initialization' }
DLCompoundType >> setTypes: aDLTypes [

	types := aDLTypes
]

{ #category : 'accessing' }
DLCompoundType >> typeAt: anIndex of: aTagOrNil [
	"The type of a field, or nil when there is no such field, or when it takes any object."

	^ (self fieldsOf: aTagOrNil) ifNotNil: [ :fields |
		  anIndex <= fields size ifTrue: [ types typeNamed: (fields at: anIndex) typeName ] ]
]

{ #category : 'converting' }
DLCompoundType >> valuesOf: anObject for: someFields ifNot: aBlock [

	| values |
	anObject isDictionary ifTrue: [
			anObject size = someFields size ifFalse: [ ^ aBlock value ].
			^ someFields collect: [ :each | anObject at: each name ifAbsent: [ ^ aBlock value ] ] ].
	((anObject isKindOf: DLRecord) or: [ anObject isCollection and: [ anObject isString not ] ]) ifFalse: [ ^ aBlock value ].
	values := anObject asArray.
	^ values size = someFields size
		  ifTrue: [ values ]
		  ifFalse: [ aBlock value ]
]
