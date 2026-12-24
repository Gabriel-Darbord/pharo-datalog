"
I am the end of a rule: I give the tuple of the head to a sink, which is a table most of the time.
"
Class {
	#name : 'DLEmit',
	#superclass : 'DLStep',
	#instVars : [
		'expressions',
		'sink'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'evaluating' }
DLEmit >> run: aFrame [

	| tuple |
	tuple := Array new: expressions size.
	1 to: expressions size do: [ :each | tuple at: each put: ((expressions at: each) valueIn: aFrame) ].
	sink emit: tuple.
	^ true
]

{ #category : 'initialization' }
DLEmit >> setExpressions: someExpressions sink: aSink [

	expressions := someExpressions.
	sink := aSink
]

{ #category : 'accessing' }
DLEmit >> sink: aSink [

	sink := aSink
]

{ #category : 'printing' }
DLEmit >> way [

	^ 'give'
]
