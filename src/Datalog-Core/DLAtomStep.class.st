"
I find the tuples of a view that match an atom, and put the values of the new variables in the frame.

- #columns and #registers say which value goes where.
- #pairs are the columns that must be equal, for an atom as `edge(x, x)`.
- #single: none of my new values is used, so the first tuple is as good as all.
- #once: nothing after me changes the result, so the first success is as good as all.
"
Class {
	#name : 'DLAtomStep',
	#superclass : 'DLStep',
	#instVars : [
		'view',
		'single',
		'once',
		'columns',
		'registers',
		'pairs'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLAtomStep >> columns: someColumns registers: someRegisters pairs: somePairs [
	"The new values are in the columns, and go to the registers. Each pair is an association between two columns that must have the same value."

	columns := someColumns.
	registers := someRegisters.
	pairs := somePairs
]

{ #category : 'initialization' }
DLAtomStep >> initialize [

	super initialize.
	single := false.
	once := false.
	pairs := #(  )
]

{ #category : 'accessing' }
DLAtomStep >> once: aBoolean [

	once := aBoolean
]

{ #category : 'accessing' }
DLAtomStep >> single: aBoolean [

	single := aBoolean
]

{ #category : 'evaluating' }
DLAtomStep >> take: aTuple into: aFrame [
	"Put the new values in the frame. Answer false when the tuple does not match."

	1 to: pairs size do: [ :each |
			| pair one other |
			pair := pairs at: each.
			one := aTuple at: pair key.
			other := aTuple at: pair value.
			(one == other or: [ one = other ]) ifFalse: [ ^ false ] ].
	1 to: columns size do: [ :each | aFrame at: (registers at: each) put: (aTuple at: (columns at: each)) ].
	^ true
]

{ #category : 'initialization' }
DLAtomStep >> view: aView [

	view := aView
]
