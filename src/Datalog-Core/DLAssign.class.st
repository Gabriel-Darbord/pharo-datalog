"
I give a computed value to a new variable.
"
Class {
	#name : 'DLAssign',
	#superclass : 'DLStep',
	#instVars : [
		'register',
		'expression'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLAssign >> register: anIndex expression: anExpression [

	register := anIndex.
	expression := anExpression
]

{ #category : 'evaluating' }
DLAssign >> run: aFrame [

	aFrame at: register put: (expression valueIn: aFrame).
	^ next run: aFrame
]

{ #category : 'printing' }
DLAssign >> way [

	^ 'compute'
]
