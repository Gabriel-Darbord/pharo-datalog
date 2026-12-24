"
I am `recursive_iteration_cnt()`: the number of the round that is computed, from 1. In a rule that does not depend on itself I am 0.
"
Class {
	#name : 'DLIteration',
	#superclass : 'DLTerm',
	#category : 'Datalog-Core-Terms',
	#package : 'Datalog-Core',
	#tag : 'Terms'
}

{ #category : 'visiting' }
DLIteration >> accept: aVisitor [

	^ aVisitor visitIteration: self
]

{ #category : 'compiling' }
DLIteration >> expressionIn: aScope [

	^ aScope round
]

{ #category : 'testing' }
DLIteration >> isIteration [

	^ true
]

{ #category : 'printing' }
DLIteration >> writeOn: aStream [

	aStream nextPutAll: 'recursive_iteration_cnt()'
]
