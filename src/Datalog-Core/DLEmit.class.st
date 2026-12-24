"
I am the end of a rule: I give the tuple of the head to a sink, which is a table most of the time.

I use one Array for all the tuples, so a sink keeps the values and not the Array.
"
Class {
	#name : 'DLEmit',
	#superclass : 'DLStep',
	#instVars : [
		'expressions',
		'sink',
		'tuple'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'evaluating' }
DLEmit >> run: aFrame [

	1 to: expressions size do: [ :each | tuple at: each put: ((expressions at: each) valueIn: aFrame) ].
	sink emit: tuple.
	^ true
]

{ #category : 'initialization' }
DLEmit >> setExpressions: someExpressions sink: aSink [

	expressions := someExpressions.
	sink := aSink.
	tuple := Array new: expressions size
]

{ #category : 'printing' }
DLEmit >> way [

	^ 'give'
]
