"
I give the next number at each reading, for `autoinc()`.
"
Class {
	#name : 'DLCount',
	#superclass : 'DLExpression',
	#instVars : [
		'next'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLCount >> initialize [

	super initialize.
	next := 0
]

{ #category : 'evaluating' }
DLCount >> valueIn: aFrame [

	next := next + 1.
	^ next - 1
]
