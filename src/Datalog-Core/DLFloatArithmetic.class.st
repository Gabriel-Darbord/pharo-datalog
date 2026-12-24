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
DLFloatArithmetic >> stored: aValue ifNot: aBlock [

	^ aValue isNumber
		  ifTrue: [ self settled: aValue asFloat ]
		  ifFalse: aBlock
]

{ #category : 'arithmetic' }
DLFloatArithmetic >> times: a with: b [

	^ self settled: a * b
]
