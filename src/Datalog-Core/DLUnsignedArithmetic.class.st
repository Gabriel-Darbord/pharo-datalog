"
I compute with the type `unsigned`: with a word size, integers from 0 that wrap around.
"
Class {
	#name : 'DLUnsignedArithmetic',
	#superclass : 'DLArithmetic',
	#category : 'Datalog-Core-Functors',
	#package : 'Datalog-Core',
	#tag : 'Functors'
}

{ #category : 'conversions' }
DLUnsignedArithmetic >> convert: aValue [

	(aValue isString and: [ aValue trimLeft beginsWith: '-' ]) ifTrue: [
		self refuse: aValue printString , ' is not an unsigned number' ].
	^ self keep: (self integerFrom: aValue)
]

{ #category : 'private' }
DLUnsignedArithmetic >> wrap: anInteger [

	^ anInteger bitAnd: (1 bitShift: wordSize) - 1
]
