"
I am a range of positions of a table: what a step of a plan may see. The evaluation moves my ends between two rounds, so a plan is made once and used for each round.
"
Class {
	#name : 'DLView',
	#superclass : 'Object',
	#instVars : [
		'table',
		'first',
		'last'
	],
	#category : 'Datalog-Core-Storage',
	#package : 'Datalog-Core',
	#tag : 'Storage'
}

{ #category : 'instance creation' }
DLView class >> on: aTable [

	^ self new setTable: aTable
]

{ #category : 'enumerating' }
DLView >> do: aBlock [

	| tuples |
	tuples := table tuples.
	self first to: self last do: [ :position | (tuples at: position) ifNotNil: [ :tuple | aBlock value: tuple ] ]
]

{ #category : 'accessing' }
DLView >> first [

	^ first
]

{ #category : 'accessing' }
DLView >> first: aPosition last: anotherPosition [

	first := aPosition.
	last := anotherPosition
]

{ #category : 'testing' }
DLView >> hasNews [

	^ self isEmpty not
]

{ #category : 'testing' }
DLView >> includes: aTuple [

	| position |
	position := table positionOf: aTuple.
	^ position > 0 and: [ position >= self first and: [ position <= self last ] ]
]

{ #category : 'testing' }
DLView >> isEmpty [

	^ self last < self first
]

{ #category : 'accessing' }
DLView >> last [

	^ last
]

{ #category : 'accessing' }
DLView >> parts [

	^ { self }
]

{ #category : 'printing' }
DLView >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: self first;
		nextPutAll: ' to ';
		print: self last;
		nextPut: $)
]

{ #category : 'initialization' }
DLView >> setTable: aTable [

	table := aTable.
	first := 1.
	last := 0
]

{ #category : 'accessing' }
DLView >> table [

	^ table
]
