"
I go on when a chain of steps finds nothing: a negation.
"
Class {
	#name : 'DLDeny',
	#superclass : 'DLStep',
	#instVars : [
		'test'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'evaluating' }
DLDeny >> prepare [

	test prepare.
	super prepare
]

{ #category : 'evaluating' }
DLDeny >> run: aFrame [

	^ (test run: aFrame)
		  ifTrue: [ false ]
		  ifFalse: [ next run: aFrame ]
]

{ #category : 'initialization' }
DLDeny >> test: aStep [

	test := aStep
]
