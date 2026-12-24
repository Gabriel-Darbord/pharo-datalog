"
I check that two values are the same, or that they are not.
"
Class {
	#name : 'DLEqual',
	#superclass : 'DLStep',
	#instVars : [
		'left',
		'right',
		'expected'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLEqual >> left: anExpression right: anotherExpression expected: aBoolean [

	left := anExpression.
	right := anotherExpression.
	expected := aBoolean
]

{ #category : 'evaluating' }
DLEqual >> run: aFrame [

	| one other |
	one := left valueIn: aFrame.
	other := right valueIn: aFrame.
	^ (one == other or: [ one = other ]) == expected and: [ next run: aFrame ]
]
