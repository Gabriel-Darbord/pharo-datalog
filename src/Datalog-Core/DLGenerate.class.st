"
I give each value of a collection to a new variable, as for `x = range(0, 10)`. When the variable has a value already, I check that the collection has it.
"
Class {
	#name : 'DLGenerate',
	#superclass : 'DLStep',
	#instVars : [
		'expression',
		'register',
		'known',
		'once'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLGenerate >> expression: anExpression register: anIndex known: aBoolean once: anotherBoolean [

	expression := anExpression.
	register := anIndex.
	known := aBoolean.
	once := anotherBoolean
]

{ #category : 'evaluating' }
DLGenerate >> run: aFrame [

	| values found |
	values := expression valueIn: aFrame.
	known ifTrue: [ ^ (values includes: (aFrame at: register)) and: [ next run: aFrame ] ].
	found := false.
	values do: [ :each |
			aFrame at: register put: each.
			(next run: aFrame) ifTrue: [
					once ifTrue: [ ^ true ].
					found := true ] ].
	^ found
]

{ #category : 'printing' }
DLGenerate >> way [

	^ known
		  ifTrue: [ 'check' ]
		  ifFalse: [ 'count along' ]
]
