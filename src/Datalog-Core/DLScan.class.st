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

	| tuples found |
	tuples := view table tuples.
	found := false.
	view first to: view last do: [ :position |
			(tuples at: position) ifNotNil: [ :tuple |
					(self take: tuple into: aFrame) ifTrue: [
							(next run: aFrame)
								ifTrue: [
										(once or: [ single ]) ifTrue: [ ^ true ].
										found := true ]
								ifFalse: [ single ifTrue: [ ^ false ] ] ] ] ].
	^ found
]

{ #category : 'printing' }
DLScan >> way [

	^ single
		  ifTrue: [ 'see that there is' ]
		  ifFalse: [ 'read' ]
]
