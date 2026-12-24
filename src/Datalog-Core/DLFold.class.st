"
I compute an aggregate: I run the steps of its body, let an accumulator take each solution, and give the result to a variable.

When nothing in the body comes from outside, the result is the same for the whole run of the plan, and I compute it once.
"
Class {
	#name : 'DLFold',
	#superclass : 'DLStep',
	#instVars : [
		'inner',
		'accumulator',
		'register',
		'fixed',
		'cached',
		'end',
		'known'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'enumerating' }
DLFold >> inner [

	^ inner
]

{ #category : 'initialization' }
DLFold >> inner: aStep end: anEnd accumulator: anAccumulator register: anIndex known: aBoolean fixed: anotherBoolean [
	"Fixed says that nothing in the body comes from outside."

	inner := aStep.
	end := anEnd.
	accumulator := anAccumulator.
	register := anIndex.
	known := aBoolean.
	fixed := anotherBoolean
]

{ #category : 'evaluating' }
DLFold >> prepare [

	cached := false.
	inner prepare.
	super prepare
]

{ #category : 'evaluating' }
DLFold >> run: aFrame [

	| value |
	(cached and: [ fixed ]) ifFalse: [
			end reset.
			inner run: aFrame.
			cached := true ].
	accumulator hasResult ifFalse: [ ^ false ].
	value := accumulator result.
	known
		ifTrue: [ (aFrame at: register) = value ifFalse: [ ^ false ] ]
		ifFalse: [ aFrame at: register put: value ].
	^ next run: aFrame
]

{ #category : 'printing' }
DLFold >> way [

	^ fixed
		  ifTrue: [ 'compute once' ]
		  ifFalse: [ 'compute' ]
]
