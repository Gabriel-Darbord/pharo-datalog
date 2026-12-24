"
I compute with the type `symbol`, which is any string. The first place of a string is 0, as in Soufflé.

	(DLTextArithmetic new partOf: 'Datalog' from: 4 size: 3) ""'log'""
"
Class {
	#name : 'DLTextArithmetic',
	#superclass : 'DLArithmetic',
	#category : 'Datalog-Core-Functors',
	#package : 'Datalog-Core',
	#tag : 'Functors'
}

{ #category : 'conversions' }
DLTextArithmetic >> convert: aValue [
	"A float has six decimals."

	aValue isString ifTrue: [ ^ aValue ].
	aValue isFloat ifFalse: [ ^ aValue asString ].
	aValue isNaN ifTrue: [ ^ 'nan' ].
	aValue isInfinite ifTrue: [
			^ aValue > 0
				  ifTrue: [ 'inf' ]
				  ifFalse: [ '-inf' ] ].
	^ aValue printShowingDecimalPlaces: 6
]

{ #category : 'text' }
DLTextArithmetic >> join: someStrings [

	^ self limited: (String streamContents: [ :stream | someStrings do: [ :each | stream nextPutAll: (self textOf: each) ] ])
]

{ #category : 'text' }
DLTextArithmetic >> lengthOf: aString [

	^ (self textOf: aString) size
]

{ #category : 'text' }
DLTextArithmetic >> partOf: aString from: anIndex size: anInteger [
	"A part that begins after the end, or before the start, is empty. A size that is negative or too large means the rest of the string."

	| text last |
	text := self textOf: aString.
	(anIndex between: 0 and: text size) ifFalse: [ ^ '' ].
	last := anInteger < 0
		        ifTrue: [ text size ]
		        ifFalse: [ text size min: anIndex + anInteger ].
	^ text copyFrom: anIndex + 1 to: last
]

{ #category : 'arithmetic' }
DLTextArithmetic >> plus: a with: b [

	^ self join: {
			  a.
			  b }
]

{ #category : 'conversions' }
DLTextArithmetic >> stored: aValue ifNot: aBlock [

	^ aValue isString
		  ifTrue: [ aValue ]
		  ifFalse: aBlock
]

{ #category : 'text' }
DLTextArithmetic >> textOf: aValue [

	^ aValue isString
		  ifTrue: [ aValue ]
		  ifFalse: [ self refuse: aValue printString , ' is not a string' ]
]
