Extension { #name : 'DLFixedRelation' }

{ #category : '*Datalog-Inspector' }
DLFixedRelation >> sizeNow [
	"An object or a block has them, and nobody counts them here."

	^ self originOfFacts
]
