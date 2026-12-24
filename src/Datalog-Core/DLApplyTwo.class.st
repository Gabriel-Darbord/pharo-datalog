"
I am a DLApply for two arguments, the most frequent case, without the array.
"
Class {
	#name : 'DLApplyTwo',
	#superclass : 'DLApply',
	#instVars : [
		'left',
		'right'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLApplyTwo >> setReceiver: anObject selector: aSymbol arguments: someExpressions [

	super setReceiver: anObject selector: aSymbol arguments: someExpressions.
	left := someExpressions first.
	right := someExpressions second
]

{ #category : 'evaluating' }
DLApplyTwo >> valueIn: aFrame [

	^ receiver perform: selector with: (left valueIn: aFrame) with: (right valueIn: aFrame)
]
