"
I ask a Pharo block.
"
Class {
	#name : 'DLAsk',
	#superclass : 'DLStep',
	#instVars : [
		'block',
		'arguments',
		'expected'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLAsk >> block: aBlock arguments: someExpressions expected: aBoolean [

	block := aBlock.
	arguments := someExpressions.
	expected := aBoolean
]

{ #category : 'evaluating' }
DLAsk >> run: aFrame [

	^ (block valueWithArguments: (arguments collect: [ :each | each valueIn: aFrame ])) == expected and: [ next run: aFrame ]
]
