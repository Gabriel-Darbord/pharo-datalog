"
I am the end of the body of an aggregate. #keys are the variables of the body. When two solutions can have the same values for all of them, I remember what I have seen, since they count once.
"
Class {
	#name : 'DLAccumulate',
	#superclass : 'DLStep',
	#instVars : [
		'expression',
		'keys',
		'seen',
		'accumulator'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLAccumulate >> expression: anExpression keys: someRegistersOrNil accumulator: anAccumulator [
	"Without keys, every solution counts."

	expression := anExpression.
	keys := someRegistersOrNil.
	accumulator := anAccumulator
]

{ #category : 'evaluating' }
DLAccumulate >> reset [

	accumulator reset.
	keys ifNotNil: [ seen := DLTable arity: keys size ]
]

{ #category : 'evaluating' }
DLAccumulate >> run: aFrame [

	keys ifNotNil: [ (seen add: (keys collect: [ :each | aFrame at: each ])) ifFalse: [ ^ true ] ].
	accumulator add: (expression valueIn: aFrame).
	^ true
]
