"
I have two methods that call only each other, for the question about methods that nothing reaches.
"
Class {
	#name : 'DLCodeSample',
	#superclass : 'Object',
	#category : 'Datalog-Code-Tests',
	#package : 'Datalog-Code-Tests'
}

{ #category : 'sample' }
DLCodeSample >> samplePing: anInteger [

	^ anInteger = 0
		  ifTrue: [ 0 ]
		  ifFalse: [ self samplePong: anInteger - 1 ]
]

{ #category : 'sample' }
DLCodeSample >> samplePong: anInteger [

	^ self samplePing: anInteger
]
