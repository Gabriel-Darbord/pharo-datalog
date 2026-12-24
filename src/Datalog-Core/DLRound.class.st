"
I give the number of the round that is computed, for `recursive_iteration_cnt()`. The evaluation tells me the number.
"
Class {
	#name : 'DLRound',
	#superclass : 'DLExpression',
	#instVars : [
		'number'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLRound >> initialize [

	super initialize.
	number := 0
]

{ #category : 'accessing' }
DLRound >> number [

	^ number
]

{ #category : 'accessing' }
DLRound >> number: anInteger [

	number := anInteger
]

{ #category : 'evaluating' }
DLRound >> valueIn: aFrame [

	^ number
]
