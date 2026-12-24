"
I read all the tuples of the view, since no value is known.
"
Class {
	#name : 'DLScan',
	#superclass : 'DLAtomStep',
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'evaluating' }
DLScan >> run: aFrame [

	| table stores hasHoles found |
	table := view table.
	stores := table stores.
	hasHoles := table hasHoles.
	found := false.
	view first to: view last do: [ :position |
			((hasHoles and: [ table isHole: position ]) not and: [ self take: position from: stores into: aFrame ]) ifTrue: [
					(next run: aFrame)
						ifTrue: [
								(once or: [ single ]) ifTrue: [ ^ true ].
								found := true ]
						ifFalse: [ single ifTrue: [ ^ false ] ] ] ].
	^ found
]

{ #category : 'printing' }
DLScan >> way [

	^ single
		  ifTrue: [ 'see that there is' ]
		  ifFalse: [ 'read' ]
]
