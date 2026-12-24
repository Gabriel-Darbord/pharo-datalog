"
I compare two terms: `=`, `!=`, `<`, `<=`, `>`, `>=`, `match` and `contains`.

`=` also gives a value to a variable that has none yet: `x = a + 1`.
"
Class {
	#name : 'DLComparison',
	#superclass : 'DLLiteral',
	#instVars : [
		'operator',
		'left',
		'right',
		'kind'
	],
	#category : 'Datalog-Core-Literals',
	#package : 'Datalog-Core',
	#tag : 'Literals'
}

{ #category : 'instance creation' }
DLComparison class >> left: aTerm operator: aString right: anotherTerm [

	^ self new setLeft: aTerm operator: aString right: anotherTerm
]

{ #category : 'visiting' }
DLComparison >> accept: aVisitor [

	^ aVisitor visitComparison: self
]

{ #category : 'accessing' }
DLComparison >> children [

	^ {
		  left.
		  right }
]

{ #category : 'testing' }
DLComparison >> isAboutText [

	^ #( 'match' '!match' 'contains' '!contains' ) includes: operator
]

{ #category : 'testing' }
DLComparison >> isComparison [

	^ true
]

{ #category : 'testing' }
DLComparison >> isEquality [

	^ operator = '='
]

{ #category : 'testing' }
DLComparison >> isOrder [

	^ #( '<' '<=' '>' '>=' ) includes: operator
]

{ #category : 'accessing' }
DLComparison >> kind [

	^ kind
]

{ #category : 'accessing' }
DLComparison >> kind: aSymbolOrNil [

	kind := aSymbolOrNil
]

{ #category : 'accessing' }
DLComparison >> left [

	^ left
]

{ #category : 'combining' }
DLComparison >> not [

	| opposites |
	opposites := Dictionary newFromPairs:
		             #( '=' '!=' '!=' '=' '<' '>=' '>=' '<' '>' '<=' '<=' '>' 'match' '!match' '!match' 'match' 'contains' '!contains'
		                '!contains' 'contains' ).
	^ self copy setLeft: left operator: (opposites at: operator) right: right
]

{ #category : 'accessing' }
DLComparison >> operator [

	^ operator
]

{ #category : 'accessing' }
DLComparison >> right [

	^ right
]

{ #category : 'initialization' }
DLComparison >> setLeft: aTerm operator: aString right: anotherTerm [

	left := aTerm.
	operator := aString.
	right := anotherTerm
]

{ #category : 'copying' }
DLComparison >> withChildren: someNodes [

	^ self copy setLeft: someNodes first operator: operator right: someNodes second
]

{ #category : 'printing' }
DLComparison >> writeOn: aStream [

	self isAboutText ifTrue: [
			aStream
				nextPutAll: operator;
				nextPut: $(.
			self
				writeAll: {
						left.
						right }
				on: aStream.
			^ aStream nextPut: $) ].
	left writeOn: aStream.
	aStream
		space;
		nextPutAll: operator;
		space.
	right writeOn: aStream
]
