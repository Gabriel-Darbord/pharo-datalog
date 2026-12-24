"
I ask a Pharo block about the values of my arguments. It answers a boolean.

	program rule: [ :m | (long @ { m }) if: { method @ { m }. m satisfies: [ :each | each linesOfCode > 50 ] } ]
"
Class {
	#name : 'DLTest',
	#superclass : 'DLLiteral',
	#instVars : [
		'arguments',
		'block',
		'expected'
	],
	#category : 'Datalog-Core-Literals',
	#package : 'Datalog-Core',
	#tag : 'Literals'
}

{ #category : 'instance creation' }
DLTest class >> block: aBlock arguments: someTerms [

	^ self new setBlock: aBlock arguments: someTerms expected: true
]

{ #category : 'accessing' }
DLTest >> arguments [

	^ arguments
]

{ #category : 'accessing' }
DLTest >> block [

	^ block
]

{ #category : 'accessing' }
DLTest >> children [

	^ arguments
]

{ #category : 'accessing' }
DLTest >> expected [
	"What the block must answer: true, or false once I was denied."

	^ expected
]

{ #category : 'testing' }
DLTest >> isTest [

	^ true
]

{ #category : 'combining' }
DLTest >> not [

	^ self copy setBlock: block arguments: arguments expected: expected not
]

{ #category : 'initialization' }
DLTest >> setBlock: aBlock arguments: someTerms expected: aBoolean [

	block := aBlock.
	arguments := someTerms asArray.
	expected := aBoolean
]

{ #category : 'copying' }
DLTest >> withChildren: someNodes [

	^ self copy setBlock: block arguments: someNodes expected: expected
]

{ #category : 'printing' }
DLTest >> writeOn: aStream [

	expected ifFalse: [ aStream nextPut: $! ].
	aStream nextPutAll: 'block('.
	self writeAll: arguments on: aStream.
	aStream nextPut: $)
]
