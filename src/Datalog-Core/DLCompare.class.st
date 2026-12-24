"
I compare two values with `<`, `<=`, `>` or `>=`, and two floats also with `!=`.
"
Class {
	#name : 'DLCompare',
	#superclass : 'DLStep',
	#instVars : [
		'left',
		'right',
		'selector'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLCompare >> left: anExpression selector: aSymbol right: anotherExpression [

	left := anExpression.
	selector := aSymbol.
	right := anotherExpression
]

{ #category : 'evaluating' }
DLCompare >> run: aFrame [

	^ ((left valueIn: aFrame) perform: selector with: (right valueIn: aFrame)) and: [ next run: aFrame ]
]
