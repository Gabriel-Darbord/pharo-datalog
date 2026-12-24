"
I find the positions of the tuples of a table that have given values in some columns.

I am a hash table made of three arrays of integers. #heads gives for a bucket the last position put in it, and #nexts gives for a position the one before it in the same bucket, so a reader meets the newest tuples first. #hashes keeps the hash of each position: it saves most comparisons of values. The position of a removed tuple gets a hash that no tuple has, and leaves its bucket, at once or when it is near the front.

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
		'covered',
		'stores'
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

	table size > nexts size ifTrue: [ self growTo: table size ].
	covered + 1 to: table size do: [ :position |
			(table isHole: position)
				ifTrue: [ self skip: position ]
				ifFalse: [ self learn: position hash: (self hashAt: position) ] ]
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
DLIndex >> forget: aPosition [
	"The position is a hole now, with a hash that no key has."

	| bucket |
	aPosition <= covered ifFalse: [ ^ self ].
	bucket := ((hashes at: aPosition) bitAnd: mask) + 1.
	hashes at: aPosition put: 16rFFFFFFFF.
	self takeHolesFrom: bucket
]

{ #category : 'private' }
DLIndex >> growTo: aPosition [
	"Make room for the position. A step that reads the former arrays goes on with them: they still hold every position it may see."

	| size |
	aPosition <= heads size ifTrue: [ ^ self hold: heads size ].
	size := aPosition asLargerPowerOfTwo.
	self hold: size.
	heads := WordArray new: size.
	mask := size - 1.
	1 to: covered do: [ :position |
			(self isHole: position) ifFalse: [
					| bucket |
					bucket := ((hashes at: position) bitAnd: mask) + 1.
					nexts at: position put: (heads at: bucket).
					heads at: bucket put: position ] ]
]

{ #category : 'hashing' }
DLIndex >> hashAt: aPosition [
	"The hash of the tuple at the position, as #hashOfTuple: gives it."

	| hash |
	hash := 0.
	1 to: columns size do: [ :each | hash := self mix: hash with: ((stores at: (columns at: each)) at: aPosition) hash ].
	^ hash
]

{ #category : 'hashing' }
DLIndex >> hashOfKey: aKey [
	"The hash of values given in the order of my columns. This is #mix:with: for each of them, without the message, because every fact that a rule gives comes here."

	| hash |
	hash := 0.
	1 to: aKey size do: [ :each |
			| other mixed |
			other := (aKey at: each) hash.
			mixed := hash * 1664525 + (other bitXor: (other bitShift: -28)).
			hash := (mixed bitXor: (mixed bitShift: -17)) bitAnd: 16rFFFFFFF ].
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
DLIndex >> hold: anInteger [
	"Have places for so many positions."

	nexts := (WordArray new: anInteger)
		         replaceFrom: 1
		         to: covered
		         with: nexts
		         startingAt: 1;
		         yourself.
	hashes := (WordArray new: anInteger)
		          replaceFrom: 1
		          to: covered
		          with: hashes
		          startingAt: 1;
		          yourself
]

{ #category : 'private' }
DLIndex >> is: aPosition sameAs: aTuple [
	"Does the tuple at the position have the same values in every column?"

	1 to: aTuple size do: [ :each |
			| one other |
			one := (stores at: each) at: aPosition.
			other := aTuple at: each.
			(one == other or: [ one = other ]) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'testing' }
DLIndex >> isHole: aPosition [

	^ (hashes at: aPosition) = 16rFFFFFFFF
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

	| hash position |
	hash := self hashOfTuple: aTuple.
	position := heads at: (hash bitAnd: mask) + 1.
	[ position = 0 ] whileFalse: [
			((hashes at: position) = hash and: [ columns allSatisfy: [ :each | ((stores at: each) at: position) = (aTuple at: each) ] ])
				ifTrue: [ ^ position ].
			position := nexts at: position ].
	^ 0
]

{ #category : 'accessing' }
DLIndex >> positionOf: aTuple hash: aHash [
	"Answer the position of the tuple of my table with the same values in every column, or 0. I must be the index over all the columns."

	| position |
	position := heads at: (aHash bitAnd: mask) + 1.
	[ position = 0 ] whileFalse: [
			((hashes at: position) = aHash and: [ self is: position sameAs: aTuple ]) ifTrue: [ ^ position ].
			position := nexts at: position ].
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
	stores := aTable stores.
	columns := anArray.
	self reset
]

{ #category : 'private' }
DLIndex >> skip: aPosition [
	"The position is a hole. It goes into no bucket."

	aPosition > nexts size ifTrue: [ self growTo: aPosition ].
	covered := aPosition.
	hashes at: aPosition put: 16rFFFFFFFF
]

{ #category : 'private' }
DLIndex >> takeHolesFrom: aBucket [
	"A fact that comes and goes again and again leaves many holes, and every reader of the bucket would meet them. I look only at the first positions, because a bucket can be long. A hole that is deeper stays until most of those before it are gone. It keeps its own next position, for a reader that is there now."

	| kept position |
	kept := 0.
	position := heads at: aBucket.
	16 timesRepeat: [
			| next |
			position = 0 ifTrue: [ ^ self ].
			next := nexts at: position.
			(self isHole: position)
				ifFalse: [ kept := position ]
				ifTrue: [
						kept = 0
							ifTrue: [ heads at: aBucket put: next ]
							ifFalse: [ nexts at: kept put: next ] ].
			position := next ]
]

{ #category : 'private' }
DLIndex >> trim [
	"Give back the places that wait for more positions."

	nexts size - covered > (covered // 8 + 16) ifTrue: [ self hold: covered ]
]
