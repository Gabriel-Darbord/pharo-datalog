"
I read a variable in its place of the frame.
"
Class {
	#name : 'DLRead',
	#superclass : 'DLExpression',
	#instVars : [
		'register'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'accessing' }
DLRead >> register [

	^ register
]

{ #category : 'accessing' }
DLRead >> register: anIndex [

	register := anIndex
]

{ #category : 'evaluating' }
DLRead >> valueIn: aFrame [

	^ aFrame at: register
]
