"
I compute with the type `number`: integers, which wrap around when there is a word size.
"
Class {
	#name : 'DLSignedArithmetic',
	#superclass : 'DLArithmetic',
	#category : 'Datalog-Core-Functors',
	#package : 'Datalog-Core',
	#tag : 'Functors'
}

{ #category : 'conversions' }
DLSignedArithmetic >> convert: aValue [

	^ self keep: (self integerFrom: aValue)
]

{ #category : 'arithmetic' }
DLSignedArithmetic >> plus: a with: b [

	^ self keep: a + b
]
