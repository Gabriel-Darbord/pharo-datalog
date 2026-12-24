"
I am a term made ready for the evaluation: #valueIn: gives its value for a frame, the array that holds the values of the variables.
"
Class {
	#name : 'DLExpression',
	#superclass : 'Object',
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'evaluating' }
DLExpression >> prepare [
	"A new run of the plan begins."

	
]

{ #category : 'evaluating' }
DLExpression >> valueIn: aFrame [

	self subclassResponsibility
]
