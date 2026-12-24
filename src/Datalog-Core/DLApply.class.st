"
I send a message to a DLArithmetic, or to a block, with the values of my arguments.
"
Class {
	#name : 'DLApply',
	#superclass : 'DLExpression',
	#instVars : [
		'receiver',
		'selector',
		'arguments'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'instance creation' }
DLApply class >> receiver: anObject selector: aSymbol arguments: someExpressions gathered: aBoolean [

	| class |
	class := aBoolean
		         ifTrue: [ DLApplyGathered ]
		         ifFalse: [
				         someExpressions size = 2
					         ifTrue: [ DLApplyTwo ]
					         ifFalse: [ DLApply ] ].
	^ class new
		  setReceiver: anObject selector: aSymbol arguments: someExpressions asArray;
		  yourself
]

{ #category : 'initialization' }
DLApply >> setReceiver: anObject selector: aSymbol arguments: someExpressions [

	receiver := anObject.
	selector := aSymbol.
	arguments := someExpressions
]

{ #category : 'evaluating' }
DLApply >> valueIn: aFrame [

	^ receiver perform: selector withArguments: (arguments collect: [ :each | each valueIn: aFrame ])
]
