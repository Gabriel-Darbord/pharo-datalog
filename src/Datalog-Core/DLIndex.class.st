"
I find the positions of the tuples of a table that have given values in some columns.

I am a hash table made of three arrays of integers. #heads gives for a bucket the last position put in it, and #nexts gives for a position the one before it in the same bucket, so a reader meets the newest tuples first. #hashes keeps the hash of each position: it saves most comparisons of values.

I know the tuples up to #covered. The index over all columns is brought up to date at each addition, since it tells whether a tuple is there already. The others are brought up to date between two rounds, by #catchUp.
"
Class {
	#name : 'DLIndex',
	#superclass : 'Object',
	#instVars : [
		'table',
		'columns',
		'heads',
		'nexts',
		'hashes',
		'mask',
		'covered'
	],
	#category : 'Datalog-Core-Storage',
	#package : 'Datalog-Core',
	#tag : 'Storage'
}

{ #category : 'instance creation' }
DLIndex class >> on: aTable columns: anArray [

	^ self new setTable: aTable columns: anArray
]

{ #category : 'accessing' }
DLIndex >> catchUp [
	"Learn the tuples added to the table since the last time."

	| tuples |
	tuples := table tuples.
	covered + 1 to: table size do: [ :position |
		(tuples at: position) ifNil: [ self skip: position ] ifNotNil: [ :tuple | self learn: position hash: (self hashOfTuple: tuple) ] ]
]

{ #category : 'accessing' }
DLIndex >> columns [

	^ columns
]

{ #category : 'statistics' }
DLIndex >> distinctCount [
	"About how many different keys I know: the buckets in use, corrected for the keys that share one."

	| used |
	used := heads count: [ :each | each ~= 0 ].
	used = 0 ifTrue: [ ^ 0 ].
	^ used = heads size
		  ifTrue: [ covered ]
		  ifFalse: [ (heads size * (heads size / (heads size - used)) ln) rounded min: covered ]
]

{ #category : 'private' }
DLIndex >> growTo: aPosition [
	"Double the arrays, and put the positions in their new buckets. A step that reads the former arrays goes on with them: they still hold every position it may see."

	| capacity tuples |
	capacity := aPosition max: nexts size * 2.
	capacity isPowerOfTwo ifFalse: [ capacity := capacity asLargerPowerOfTwo ].
	nexts := WordArray new: capacity.
	hashes := (WordArray new: capacity)
		          replaceFrom: 1
		          to: covered
		          with: hashes
		          startingAt: 1;
		          yourself.
	heads := WordArray new: capacity.
	mask := capacity - 1.
	tuples := table tuples.
	1 to: covered do: [ :position |
			(tuples at: position) ifNotNil: [
					| bucket |
					bucket := ((hashes at: position) bitAnd: mask) + 1.
					nexts at: position put: (heads at: bucket).
					heads at: bucket put: position ] ]
]

{ #category : 'hashing' }
DLIndex >> hashOfKey: aKey [
	"The hash of values given in the order of my columns."

	| hash |
	hash := 0.
	1 to: aKey size do: [ :each | hash := self mix: hash with: (aKey at: each) hash ].
	^ hash
]

{ #category : 'hashing' }
DLIndex >> hashOfTuple: aTuple [

	| hash |
	hash := 0.
	1 to: columns size do: [ :each | hash := self mix: hash with: (aTuple at: (columns at: each)) hash ].
	^ hash
]

{ #category : 'accessing' }
DLIndex >> hashes [

	^ hashes
]

{ #category : 'accessing' }
DLIndex >> heads [

	^ heads
]

{ #category : 'private' }
DLIndex >> is: aTupleOrNil sameAs: aTuple [

	aTupleOrNil ifNil: [ ^ false ].
	1 to: aTuple size do: [ :each |
			| one other |
			one := aTupleOrNil at: each.
			other := aTuple at: each.
			(one == other or: [ one = other ]) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'private' }
DLIndex >> learn: aPosition hash: aHash [

	| bucket |
	aPosition > nexts size ifTrue: [ self growTo: aPosition ].
	hashes at: aPosition put: aHash.
	bucket := (aHash bitAnd: mask) + 1.
	nexts at: aPosition put: (heads at: bucket).
	heads at: bucket put: aPosition.
	covered := aPosition
]

{ #category : 'accessing' }
DLIndex >> mask [

	^ mask
]

{ #category : 'hashing' }
DLIndex >> mix: aHash with: anotherHash [
	"Both sides must be the same for keys and tuples. The high bits of the second one count too: large numbers often differ only there. The result has 28 bits."

	| mixed |
	mixed := aHash * 1664525 + (anotherHash bitXor: (anotherHash bitShift: -28)).
	^ (mixed bitXor: (mixed bitShift: -17)) bitAnd: 16rFFFFFFF
]

{ #category : 'accessing' }
DLIndex >> nexts [

	^ nexts
]

{ #category : 'reading' }
DLIndex >> positionLike: aTuple [
	"Answer the position of a tuple of my table with the same values as this one in my columns, or 0."

	| hash position tuples |
	hash := self hashOfTuple: aTuple.
	position := heads at: (hash bitAnd: mask) + 1.
	tuples := table tuples.
	[ position = 0 ] whileFalse: [
			(hashes at: position) = hash ifTrue: [
					(tuples at: position) ifNotNil: [ :tuple |
						(columns allSatisfy: [ :each | (tuple at: each) = (aTuple at: each) ]) ifTrue: [ ^ position ] ] ].
			position := nexts at: position ].
	^ 0
]

{ #category : 'accessing' }
DLIndex >> positionOf: aTuple hash: aHash [
	"Answer the position of the tuple of my table with the same values in every column, or 0. I must be the index over all the columns."

	| position tuples |
	position := heads at: (aHash bitAnd: mask) + 1.
	position = 0 ifTrue: [ ^ 0 ].
	tuples := table tuples.
	[
		((hashes at: position) = aHash and: [ self is: (tuples at: position) sameAs: aTuple ]) ifTrue: [ ^ position ].
		(position := nexts at: position) = 0 ] whileFalse.
	^ 0
]

{ #category : 'printing' }
DLIndex >> printOn: aStream [

	super printOn: aStream.
	aStream print: columns
]

{ #category : 'initialization' }
DLIndex >> reset [
	"Forget every position."

	mask := 15.
	heads := WordArray new: 16.
	nexts := WordArray new: 16.
	hashes := WordArray new: 16.
	covered := 0
]

{ #category : 'initialization' }
DLIndex >> setTable: aTable columns: anArray [

	table := aTable.
	columns := anArray.
	self reset
]

{ #category : 'private' }
DLIndex >> skip: aPosition [
	"The position is a hole."

	aPosition > nexts size ifTrue: [ self growTo: aPosition ].
	covered := aPosition
]
