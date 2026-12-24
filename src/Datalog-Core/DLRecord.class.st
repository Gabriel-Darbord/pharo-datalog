"
I am a record: several values seen as one, as `[1, ""a""]` in the text of a program.
	| program lists |
	program := DLProgram fromString: '
		.type List = [ head: number, tail: List ]
		.decl list(l: List)
		list([1, [2, nil]]).'.
	lists := program relationNamed: 'list'.
	lists add: { #( 3 nil ) }.
	lists asArray first first at: 1 ""1""
To put a record in a relation, an Array with its values is enough, or a Dictionary with a value for each name. What comes out is me: #at: gives one value, #asArray all of them, #asNestedArray those of the records in me too, and #into: gives them to a block that makes the object you want.
`nil` stands for no record, as in the text of a program.
I never change. Two records are equal when their values are, and I keep my hash: a long list is not read again each time that somebody looks for it. A program makes me with its #records.
"
Class {
	#name : 'DLRecord',
	#superclass : 'Object',
	#type : 'variable',
	#instVars : [
		'hash'
	],
	#category : 'Datalog-Core-Records',
	#package : 'Datalog-Core',
	#tag : 'Records'
}

{ #category : 'instance creation' }
DLRecord class >> withAll: someObjects [
	"Two of these are equal when their values are. A program makes its records with its #records, which keeps one of each."

	^ (self basicNew: someObjects size)
		  setValues: someObjects;
		  yourself
]

{ #category : 'comparing' }
DLRecord >> = anObject [
	"The hash first: it tells two long lists apart without reading them."

	^ self == anObject or: [ self class == anObject class and: [ hash = anObject hash and: [ self hasValuesOf: anObject ] ] ]
]

{ #category : 'accessing' }
DLRecord >> asArray [
	"My values. A record in me stays a record."

	^ (1 to: self size) collect: [ :each | self at: each ]
]

{ #category : 'converting' }
DLRecord >> asNestedArray [
	"My values, with an Array in the place of each record in me: `#( 1 #( 2 nil ) )`."

	^ self asArray collect: [ :each |
			  (each isKindOf: DLRecord)
				  ifTrue: [ each asNestedArray ]
				  ifFalse: [ each ] ]
]

{ #category : 'comparing' }
DLRecord >> hasValuesOf: aRecord [

	self size = aRecord size ifFalse: [ ^ false ].
	1 to: self size do: [ :each |
			| one other |
			one := self at: each.
			other := aRecord at: each.
			(one == other or: [ one = other ]) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'comparing' }
DLRecord >> hash [

	^ hash
]

{ #category : 'private' }
DLRecord >> hashFrom: anInteger [

	| mixed |
	mixed := anInteger.
	1 to: self size do: [ :each |
			| other |
			other := (self at: each) hash.
			mixed := mixed * 1664525 + (other bitXor: (other bitShift: -28)) + each.
			mixed := (mixed bitXor: (mixed bitShift: -17)) bitAnd: 16rFFFFFFF ].
	^ mixed
]

{ #category : 'converting' }
DLRecord >> into: aBlock [
	"Answer what the block makes of my values: `record into: [ :x :y | x @ y ]`."

	^ aBlock valueWithArguments: self asArray
]

{ #category : 'testing' }
DLRecord >> is: aStringOrNil size: anInteger [
	"Am I made by this branch, or by none, from so many values?"

	^ aStringOrNil isNil and: [ self size = anInteger ]
]

{ #category : 'testing' }
DLRecord >> isEmpty [

	^ self size = 0
]

{ #category : 'printing' }
DLRecord >> printOn: aStream [
	"As in the text of a program."

	aStream nextPut: $[.
	self printValuesOn: aStream.
	aStream nextPut: $]
]

{ #category : 'printing' }
DLRecord >> printValuesOn: aStream [

	self asArray do: [ :each | (DLConstant value: each) writeOn: aStream ] separatedBy: [ aStream nextPutAll: ', ' ]
]

{ #category : 'initialization' }
DLRecord >> setValues: someObjects [

	1 to: someObjects size do: [ :each | self at: each put: (someObjects at: each) ].
	hash := self hashFrom: 0
]

{ #category : 'accessing' }
DLRecord >> tag [
	"The name of the branch of a sum type. A plain record has none."

	^ nil
]
