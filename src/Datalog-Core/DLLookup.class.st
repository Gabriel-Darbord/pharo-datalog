"
I read the tuples that have known values in some columns, through an index.
"
Class {
	#name : 'DLLookup',
	#superclass : 'DLAtomStep',
	#instVars : [
		'index',
		'keys',
		'key'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLLookup >> index: anIndex keys: someExpressions [
	"The keys are in the order of the columns of the index."

	index := anIndex.
	keys := someExpressions.
	key := Array new: keys size
]

{ #category : 'evaluating' }
DLLookup >> matches: aTupleOrNil [

	| indexed |
	aTupleOrNil ifNil: [ ^ false ].
	indexed := index columns.
	1 to: indexed size do: [ :each |
			| one other |
			one := aTupleOrNil at: (indexed at: each).
			other := key at: each.
			(one == other or: [ one = other ]) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'evaluating' }
DLLookup >> run: aFrame [

	| hash position hashes nexts tuples first last found |
	1 to: keys size do: [ :each | key at: each put: ((keys at: each) valueIn: aFrame) ].
	hash := index hashOfKey: key.
	position := index heads at: (hash bitAnd: index mask) + 1.
	position = 0 ifTrue: [ ^ false ].
	hashes := index hashes.
	nexts := index nexts.
	tuples := view table tuples.
	first := view first.
	last := view last.
	found := false.
	[ position < first ] whileFalse: [
			((hashes at: position) = hash and: [ position <= last ]) ifTrue: [
					| tuple |
					tuple := tuples at: position.
					((self matches: tuple) and: [ self take: tuple into: aFrame ]) ifTrue: [
							(next run: aFrame)
								ifTrue: [
										(once or: [ single ]) ifTrue: [ ^ true ].
										found := true ]
								ifFalse: [ single ifTrue: [ ^ false ] ] ] ].
			position := nexts at: position ].
	^ found
]

{ #category : 'printing' }
DLLookup >> way [

	^ String streamContents: [ :stream |
			  stream nextPutAll: (single
					   ifTrue: [ 'see that there is, by column ' ]
					   ifFalse: [ 'look up by column ' ]).
			  index columns do: [ :each | stream print: each ] separatedBy: [ stream nextPutAll: ' and ' ].
			  stream nextPut: $: ]
]
