"
I check that a tuple is there: every value is known.
"
Class {
	#name : 'DLMember',
	#superclass : 'DLAtomStep',
	#instVars : [
		'keys',
		'key'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLMember >> keys: someExpressions [

	keys := someExpressions.
	key := Array new: keys size
]

{ #category : 'evaluating' }
DLMember >> run: aFrame [

	1 to: keys size do: [ :each | key at: each put: ((keys at: each) valueIn: aFrame) ].
	^ (view includes: key) and: [ next run: aFrame ]
]
