"
I collect the facts that a rule with `<=` dominates. The rule gives me both facts in one Array, the dominated one first. A fact does not dominate itself.
"
Class {
	#name : 'DLDominated',
	#superclass : 'Object',
	#instVars : [
		'arity',
		'table'
	],
	#category : 'Datalog-Core-Evaluation',
	#package : 'Datalog-Core',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
DLDominated class >> arity: anInteger [

	^ self new setArity: anInteger
]

{ #category : 'evaluation' }
DLDominated >> emit: aPair [

	1 to: arity do: [ :each | (aPair at: each) = (aPair at: arity + each) ifFalse: [ ^ table add: (aPair first: arity) ] ]
]

{ #category : 'initialization' }
DLDominated >> setArity: anInteger [

	arity := anInteger.
	table := DLTable arity: arity
]

{ #category : 'evaluation' }
DLDominated >> takeDo: aBlock [
	"Give each fact, and forget it."

	table isEmpty ifTrue: [ ^ self ].
	table do: aBlock.
	table reset
]
