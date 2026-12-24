"
I try several steps with the same end, for a view in several parts.
"
Class {
	#name : 'DLEither',
	#superclass : 'DLStep',
	#instVars : [
		'steps',
		'once'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'accessing' }
DLEither >> next: aStep [

	super next: aStep.
	steps do: [ :each | each next: aStep ]
]

{ #category : 'evaluating' }
DLEither >> run: aFrame [

	| found |
	found := false.
	steps do: [ :each |
			(each run: aFrame) ifTrue: [
					once ifTrue: [ ^ true ].
					found := true ] ].
	^ found
]

{ #category : 'initialization' }
DLEither >> steps: someSteps once: aBoolean [

	steps := someSteps.
	once := aBoolean
]

{ #category : 'printing' }
DLEither >> way [

	^ steps first way
]
