"
I am a constant.
"
Class {
	#name : 'DLValue',
	#superclass : 'DLExpression',
	#instVars : [
		'value'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'accessing' }
DLValue >> value: anObject [

	value := anObject
]

{ #category : 'evaluating' }
DLValue >> valueIn: aFrame [

	^ value
]
