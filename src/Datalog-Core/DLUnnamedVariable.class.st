"
I stand for a value that the rule does not use, written `_`. Each one of me is a variable of its own.
"
Class {
	#name : 'DLUnnamedVariable',
	#superclass : 'DLTerm',
	#category : 'Datalog-Core-Terms',
	#package : 'Datalog-Core',
	#tag : 'Terms'
}

{ #category : 'testing' }
DLUnnamedVariable >> isSimple [

	^ true
]

{ #category : 'testing' }
DLUnnamedVariable >> isUnnamed [

	^ true
]

{ #category : 'printing' }
DLUnnamedVariable >> writeOn: aStream [

	aStream nextPut: $_
]
