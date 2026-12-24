"
I am `autoinc()`: a new number each time I am read, from 0.
"
Class {
	#name : 'DLCounter',
	#superclass : 'DLTerm',
	#category : 'Datalog-Core-Terms',
	#package : 'Datalog-Core',
	#tag : 'Terms'
}

{ #category : 'visiting' }
DLCounter >> accept: aVisitor [

	^ aVisitor visitCounter: self
]

{ #category : 'compiling' }
DLCounter >> expressionIn: aScope [

	^ aScope counter
]

{ #category : 'testing' }
DLCounter >> isCounter [

	^ true
]

{ #category : 'printing' }
DLCounter >> writeOn: aStream [

	aStream nextPutAll: 'autoinc()'
]
