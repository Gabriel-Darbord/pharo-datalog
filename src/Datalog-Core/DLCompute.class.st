"
I ask a block for the tuples that have the known values.
"
Class {
	#name : 'DLCompute',
	#superclass : 'DLAtomStep',
	#instVars : [
		'source',
		'keys',
		'tests'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'evaluating' }
DLCompute >> run: aFrame [

	| found |
	found := false.
	(self tuplesFor: aFrame) do: [ :tuple |
			((tests allSatisfy: [ :each | (tuple at: each key) = (each value valueIn: aFrame) ]) and: [ self take: tuple into: aFrame ])
				ifTrue: [
						(next run: aFrame)
							ifTrue: [
									(once or: [ single ]) ifTrue: [ ^ true ].
									found := true ]
							ifFalse: [ single ifTrue: [ ^ false ] ] ] ].
	^ found
]

{ #category : 'evaluating' }
DLCompute >> take: aTuple into: aFrame [
	"Put the new values in the frame. Answer false when the tuple does not match."

	pairs do: [ :each | (aTuple at: each key) = (aTuple at: each value) ifFalse: [ ^ false ] ].
	1 to: columns size do: [ :each | aFrame at: (registers at: each) put: (aTuple at: (columns at: each)) ].
	^ true
]

{ #category : 'evaluating' }
DLCompute >> tuplesFor: aFrame [
	"The block can ask the program something else, which comes back here: so the key is made new each time."

	^ source tuplesFor: (keys collect: [ :each | each valueIn: aFrame ])
]

{ #category : 'printing' }
DLCompute >> way [

	^ String streamContents: [ :stream |
			  stream nextPutAll: 'compute '.
			  source columns ifNotEmpty: [ :known |
					  stream nextPutAll: 'from column '.
					  known do: [ :each | stream print: each ] separatedBy: [ stream nextPutAll: ' and ' ].
					  stream nextPut: $: ] ]
]

{ #category : 'initialization' }
DLCompute >> way: aWay known: someColumns keys: someExpressions [
	"The way takes some of the known values. The others are compared with what it answers."

	source := aWay.
	keys := source columns collect: [ :each | someExpressions at: (someColumns indexOf: each) ].
	tests := OrderedCollection new.
	someColumns withIndexDo: [ :each :index |
		(source columns includes: each) ifFalse: [ tests add: each -> (someExpressions at: index) ] ]
]
