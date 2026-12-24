"
I compute with the type `float`. My numbers are the 64-bit floats of Pharo.
"
Class {
	#name : 'DLFloatArithmetic',
	#superclass : 'DLArithmetic',
	#category : 'Datalog-Core-Functors',
	#package : 'Datalog-Core',
	#tag : 'Functors'
}

{ #category : 'conversions' }
DLFloatArithmetic >> convert: aValue [

	aValue isString ifFalse: [ ^ aValue asFloat ].
	(self specialValueOf: aValue trimLeft) ifNotNil: [ :special | ^ special ].
	^ (Number readFrom: aValue trimLeft ifFail: [ self refuse: aValue printString , ' is not a number' ]) asFloat
]

{ #category : 'arithmetic' }
DLFloatArithmetic >> minus: a with: b [

	^ self settled: a - b
]

{ #category : 'arithmetic' }
DLFloatArithmetic >> over: a with: b [

	^ self divide: a by: b
]

{ #category : 'arithmetic' }
DLFloatArithmetic >> plus: a with: b [

	^ self settled: a + b
]

{ #category : 'conversions' }
DLFloatArithmetic >> specialValueOf: aString [
	"The names of the floats that have no digits, as C reads them. Nil for another text."

	| sign name |
	sign := (aString beginsWith: '-')
		        ifTrue: [ -1 ]
		        ifFalse: [ 1 ].
	name := (sign = -1 or: [ aString beginsWith: '+' ])
		        ifTrue: [ aString allButFirst asLowercase ]
		        ifFalse: [ aString asLowercase ].
	(#( 'inf' 'infinity' ) includes: name) ifTrue: [ ^ Float infinity * sign ].
	^ name = 'nan' ifTrue: [ Float nan ]
]

{ #category : 'conversions' }
DLFloatArithmetic >> stored: aValue ifNot: aBlock [

	^ aValue isNumber
		  ifTrue: [ self settled: aValue asFloat ]
		  ifFalse: aBlock
]

{ #category : 'arithmetic' }
DLFloatArithmetic >> times: a with: b [

	^ self settled: a * b
]
