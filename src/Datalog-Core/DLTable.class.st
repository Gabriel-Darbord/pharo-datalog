"
I keep the tuples of a relation, each once, in the order in which they came.

A tuple has a position, which never changes while rules are evaluated. So a round of the evaluation is a range of positions: what the former round found lies after what was there before it, and nothing is copied to know it.

I do not keep the Array that brings a tuple. #stores has for each column a collection of its values by position. It is a WordArray, with 4 bytes for a value, as long as the column has only integers from 0 to 2^32 - 1. The first other object makes an Array of it. So I give a new Array for each tuple that I am asked for, and changing it does not change me.

A removed tuple leaves a hole, which every reader skips. #compact closes the holes, and is sent only between two evaluations.

Tuples are the same when their values are, as `=` and `hash` say. An object that changes its `hash` while it is in me is lost, as in a Set: remove it, change it, add it again.

	| table |
	table := DLTable arity: 2.
	table add: #( 1 2 ).
	table add: #( 1 2 ).
	table count ""1"".
	table includes: #( 1 2 ) ""true""

#marks holds the position reached by the end of each round. It tells which tuples a tuple can have been made from, and a proof needs it.
"
Class {
	#name : 'DLTable',
	#superclass : 'Object',
	#instVars : [
		'arity',
		'size',
		'holes',
		'keyIndex',
		'indexes',
		'marks',
		'stores',
		'capacity'
	],
	#category : 'Datalog-Core-Storage',
	#package : 'Datalog-Core',
	#tag : 'Storage'
}

{ #category : 'instance creation' }
DLTable class >> arity: anInteger [

	^ self new setArity: anInteger
]

{ #category : 'adding' }
DLTable >> add: aTuple [
	"Answer whether the tuple is new. I keep its values, and not the Array."

	| hash |
	hash := keyIndex hashOfKey: aTuple.
	(keyIndex positionOf: aTuple hash: hash) = 0 ifFalse: [ ^ false ].
	size = capacity ifTrue: [ self hold: size * 2 ].
	size := size + 1.
	1 to: arity do: [ :each |
			| store value |
			store := stores at: each.
			value := aTuple at: each.
			(store class == Array or: [ value class == SmallInteger and: [ value >= 0 and: [ value <= 16rFFFFFFFF ] ] ]) ifFalse: [
				store := self widen: each ].
			store at: size put: value ].
	keyIndex learn: size hash: hash.
	^ true
]

{ #category : 'adding' }
DLTable >> addAll: someTuples [

	someTuples do: [ :each | self add: each ]
]

{ #category : 'private' }
DLTable >> allIndexesDo: aBlock [

	aBlock value: keyIndex.
	indexes do: aBlock
]

{ #category : 'accessing' }
DLTable >> arity [

	^ arity
]

{ #category : 'converting' }
DLTable >> asArray [

	^ Array new: self count streamContents: [ :stream | self do: [ :each | stream nextPut: each ] ]
]

{ #category : 'indexes' }
DLTable >> catchUp [

	indexes do: [ :each | each catchUp ]
]

{ #category : 'removing' }
DLTable >> compact [
	"Close the holes. The positions change, so no rule may be reading me."

	| kept newMarks end |
	kept := OrderedCollection new: self count.
	newMarks := OrderedCollection new: marks size.
	end := 0.
	marks do: [ :mark |
			self positionsFrom: end + 1 to: mark do: [ :each | kept addLast: each ].
			end := mark.
			newMarks addLast: kept size ].
	self positionsFrom: end + 1 to: size do: [ :each | kept addLast: each ].
	self keepOnly: kept.
	marks := newMarks
]

{ #category : 'accessing' }
DLTable >> count [

	^ size - holes
]

{ #category : 'statistics' }
DLTable >> distinctFrom: found in: seen [
	"Seen tuples gave so many different values. Were there d values in all, the seen would give d * (1 - exp(-seen / d)): look for d."

	| low high |
	found = 0 ifTrue: [ ^ 1 ].
	low := found.
	high := self count.
	20 timesRepeat: [
			| middle |
			middle := low + high / 2.0.
			middle * (1 - (seen negated / middle) exp) < found
				ifTrue: [ low := middle ]
				ifFalse: [ high := middle ] ].
	^ high rounded
]

{ #category : 'statistics' }
DLTable >> distinctIn: aColumn [
	"About how many different values the column has. A large table is judged by 1000 of its tuples, taken here and there."

	| store values seen |
	store := stores at: aColumn.
	values := Set new.
	seen := 0.
	1 to: (size min: 1000) do: [ :each |
			| position |
			position := size <= 1000
				            ifTrue: [ each ]
				            ifFalse: [ each * 1299709 \\ size + 1 ].
			(self isHole: position) ifFalse: [
					seen := seen + 1.
					values add: (store at: position) ] ].
	^ size <= 1000
		  ifTrue: [ values size max: 1 ]
		  ifFalse: [ self distinctFrom: values size in: seen ]
]

{ #category : 'enumerating' }
DLTable >> do: aBlock [

	self from: 1 do: aBlock
]

{ #category : 'adding' }
DLTable >> emit: aTuple [
	"Take what a rule gives."

	self add: aTuple
]

{ #category : 'rounds' }
DLTable >> endOfRound: anInteger [
	"Answer the last position there was when the round ended."

	^ anInteger = 0
		  ifTrue: [ 0 ]
		  ifFalse: [ marks at: (anInteger min: marks size) ifAbsent: [ 0 ] ]
]

{ #category : 'enumerating' }
DLTable >> from: aPosition do: aBlock [

	aPosition to: size do: [ :position | (self tupleAt: position) ifNotNil: [ :tuple | aBlock value: tuple ] ]
]

{ #category : 'testing' }
DLTable >> hasHoles [

	^ holes > 0
]

{ #category : 'removing' }
DLTable >> hasManyHoles [

	^ holes > 64 and: [ holes * 2 > size ]
]

{ #category : 'private' }
DLTable >> hold: anInteger [
	"Have places for so many tuples. The index over all columns grows at the same time, by three arrays."

	self reserve: arity + 3 * 4 * anInteger.
	stores withIndexDo: [ :store :column |
			stores at: column put: ((store class new: anInteger)
					 replaceFrom: 1
					 to: size
					 with: store
					 startingAt: 1;
					 yourself) ].
	capacity := anInteger
]

{ #category : 'testing' }
DLTable >> includes: aTuple [

	^ (self positionOf: aTuple) ~= 0
]

{ #category : 'indexes' }
DLTable >> indexOn: someColumns [
	"Answer my index over the columns, an Array of numbers in ascending order. Make it when it is new."

	someColumns size = arity ifTrue: [ ^ keyIndex ].
	^ indexes detect: [ :each | each columns = someColumns ] ifNone: [
			  indexes add: ((DLIndex on: self columns: someColumns)
					   catchUp;
					   trim;
					   yourself) ]
]

{ #category : 'indexes' }
DLTable >> indexes [

	^ indexes
]

{ #category : 'testing' }
DLTable >> isEmpty [

	^ size = holes
]

{ #category : 'testing' }
DLTable >> isHole: aPosition [
	"Was the tuple of the position removed?"

	^ keyIndex isHole: aPosition
]

{ #category : 'testing' }
DLTable >> isNotEmpty [

	^ self isEmpty not
]

{ #category : 'private' }
DLTable >> keepOnly: somePositions [

	capacity := somePositions size max: 16.
	stores withIndexDo: [ :store :column |
			| kept |
			kept := store class new: capacity.
			somePositions withIndexDo: [ :old :new | kept at: new put: (store at: old) ].
			stores at: column put: kept ].
	size := somePositions size.
	holes := 0.
	self allIndexesDo: [ :each |
			each
				reset;
				catchUp ]
]

{ #category : 'rounds' }
DLTable >> mark [
	"A round is over."

	marks addLast: size.
	self catchUp
]

{ #category : 'accessing' }
DLTable >> marks [
	"The position reached by the end of each round."

	^ marks
]

{ #category : 'statistics' }
DLTable >> matchesFor: someColumns [
	"About how many tuples have given values in the columns. An index over them knows. Without it, look at a sample: the product of the different values of each column, taken as independent."

	| distinct |
	self isEmpty ifTrue: [ ^ 0 ].
	someColumns isEmpty ifTrue: [ ^ self count ].
	someColumns size = arity ifTrue: [ ^ 1 ].
	indexes detect: [ :each | each columns = someColumns ] ifFound: [ :index | ^ self count / (index distinctCount max: 1) ].
	distinct := someColumns inject: 1 into: [ :product :each | product * (self distinctIn: each) ].
	^ self count / (distinct min: self count)
]

{ #category : 'accessing' }
DLTable >> positionOf: aTuple [
	"Answer the position of the tuple, or 0."

	^ keyIndex positionOf: aTuple hash: (keyIndex hashOfKey: aTuple)
]

{ #category : 'private' }
DLTable >> positionsFrom: aPosition to: anotherPosition do: aBlock [
	"Give the positions between these two that are no holes."

	aPosition to: anotherPosition do: [ :each | (self isHole: each) ifFalse: [ aBlock value: each ] ]
]

{ #category : 'printing' }
DLTable >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: self count;
		nextPut: $)
]

{ #category : 'removing' }
DLTable >> remove: aTuple [
	"Leave a hole at the position of the tuple. Answer whether it was there."

	| position |
	(position := self positionOf: aTuple) = 0 ifTrue: [ ^ false ].
	stores do: [ :each | each at: position put: 0 ].
	self allIndexesDo: [ :each | each forget: position ].
	holes := holes + 1.
	^ true
]

{ #category : 'private' }
DLTable >> reserve: aNumberOfBytes [
	"An array of some megabytes that finds no place makes Pharo collect all the garbage first, each time. This took a third of the time of a large computation. So ask for the memory before, when little is free: parameter 54 is the number of free bytes."

	(aNumberOfBytes > 1000000 and: [ (Smalltalk vm parameterAt: 54) < (aNumberOfBytes * 2) ]) ifTrue: [
		Smalltalk growMemoryByAtLeast: aNumberOfBytes ]
]

{ #category : 'initialization' }
DLTable >> reset [
	"Forget the tuples, and keep the indexes: a plan holds them."

	capacity := 16.
	1 to: arity do: [ :each | stores at: each put: (WordArray new: capacity) ].
	size := 0.
	holes := 0.
	marks := OrderedCollection new.
	self allIndexesDo: [ :each | each reset ]
]

{ #category : 'rounds' }
DLTable >> roundOf: aPosition [
	"Answer the number of the round that added the position: the first one that ended at it or after it."

	^ marks
		  findBinaryIndex: [ :end |
				  aPosition <= end
					  ifTrue: [ -1 ]
					  ifFalse: [ 1 ] ]
		  do: [ :found | found ]
		  ifNone: [ :lower :upper | upper ]
]

{ #category : 'initialization' }
DLTable >> setArity: anInteger [

	arity := anInteger.
	stores := Array new: arity.
	keyIndex := DLIndex on: self columns: (1 to: arity) asArray.
	indexes := OrderedCollection new.
	self reset
]

{ #category : 'accessing' }
DLTable >> size [
	"The last position, holes included. #count is the number of tuples."

	^ size
]

{ #category : 'accessing' }
DLTable >> stores [
	"For each column, its values by position. Only the first #size places count, and those of the holes do not. I put other collections in this Array when I grow, and never another Array in its place."

	^ stores
]

{ #category : 'removing' }
DLTable >> trim [
	"Give back the places that wait for more tuples. The next addition has to copy everything once, so I am sent at the end of an evaluation, not after each change."

	capacity - size > (size // 8 + 16) ifTrue: [ self hold: size ].
	self allIndexesDo: [ :each | each trim ]
]

{ #category : 'accessing' }
DLTable >> tupleAt: aPosition [
	"Answer a new Array with the values at the position, or nil for a hole."

	| tuple |
	(self isHole: aPosition) ifTrue: [ ^ nil ].
	tuple := Array new: arity.
	1 to: arity do: [ :each | tuple at: each put: ((stores at: each) at: aPosition) ].
	^ tuple
]

{ #category : 'adding' }
DLTable >> widen: aColumn [
	"The column gets a value that is no number of 32 bits: from now on it takes any object."

	^ stores at: aColumn put: ((Array new: capacity)
			   replaceFrom: 1
			   to: size - 1
			   with: (stores at: aColumn)
			   startingAt: 1;
			   yourself)
]
