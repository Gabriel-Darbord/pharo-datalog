"
I keep the tuples of a relation, each once, in the order in which they came.

A tuple is an Array, and its position never changes while rules are evaluated. So a round of the evaluation is a range of positions: what the former round found lies after what was there before it, and nothing is copied to know it.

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
		'tuples',
		'size',
		'holes',
		'keyIndex',
		'indexes',
		'marks'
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
	"Answer whether the tuple is new."

	| hash |
	hash := keyIndex hashOfTuple: aTuple.
	(keyIndex positionOf: aTuple hash: hash) = 0 ifFalse: [ ^ false ].
	size = tuples size ifTrue: [ tuples := tuples grownBy: size ].
	size := size + 1.
	tuples at: size put: aTuple.
	keyIndex learn: size hash: hash.
	^ true
]

{ #category : 'adding' }
DLTable >> addAll: someTuples [

	someTuples do: [ :each | self add: each ]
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

	| kept position newMarks end |
	kept := Array new: (self count max: 16).
	position := 0.
	newMarks := OrderedCollection new: marks size.
	end := 0.
	marks do: [ :mark |
			end + 1 to: mark do: [ :old |
					(tuples at: old) ifNotNil: [ :tuple |
							position := position + 1.
							kept at: position put: tuple ] ].
			end := mark.
			newMarks addLast: position ].
	end + 1 to: size do: [ :old |
			(tuples at: old) ifNotNil: [ :tuple |
					position := position + 1.
					kept at: position put: tuple ] ].
	tuples := kept.
	size := position.
	holes := 0.
	marks := newMarks.
	keyIndex
		reset;
		catchUp.
	indexes do: [ :each |
			each
				reset;
				catchUp ]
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

	| values seen |
	values := Set new.
	seen := 0.
	1 to: (size min: 1000) do: [ :each |
			(tuples at: (size <= 1000
					  ifTrue: [ each ]
					  ifFalse: [ each * 1299709 \\ size + 1 ])) ifNotNil: [ :tuple |
					seen := seen + 1.
					values add: (tuple at: aColumn) ] ].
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

	aPosition to: size do: [ :position | (tuples at: position) ifNotNil: [ :tuple | aBlock value: tuple ] ]
]

{ #category : 'removing' }
DLTable >> hasManyHoles [

	^ holes > 64 and: [ holes * 2 > size ]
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
DLTable >> isNotEmpty [

	^ self isEmpty not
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

	^ keyIndex positionOf: aTuple hash: (keyIndex hashOfTuple: aTuple)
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
	tuples at: position put: nil.
	holes := holes + 1.
	^ true
]

{ #category : 'initialization' }
DLTable >> reset [
	"Forget the tuples, and keep the indexes: a plan holds them."

	tuples := Array new: 16.
	size := 0.
	holes := 0.
	marks := OrderedCollection new.
	keyIndex reset.
	indexes do: [ :each | each reset ]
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
DLTable >> tuples [
	"The tuples by position, holes included. Only the first #size places count."

	^ tuples
]
