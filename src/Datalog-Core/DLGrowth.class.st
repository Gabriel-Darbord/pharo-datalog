"
I follow a table while it grows, round after round: #all is what it held at the end of the last round, #delta what the last round added, and #earlier what was there before.
"
Class {
	#name : 'DLGrowth',
	#superclass : 'Object',
	#instVars : [
		'table',
		'all',
		'delta',
		'earlier'
	],
	#category : 'Datalog-Core-Evaluation',
	#package : 'Datalog-Core',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
DLGrowth class >> on: aTable [

	^ self new setTable: aTable
]

{ #category : 'rounds' }
DLGrowth >> advance [
	"A round is over: what it added is the next delta."

	| former |
	former := all last.
	table mark.
	earlier first: 1 last: former.
	all first: 1 last: table size.
	delta first: former + 1 last: table size
]

{ #category : 'accessing' }
DLGrowth >> all [

	^ all
]

{ #category : 'rounds' }
DLGrowth >> beginAfter: aPosition [
	"What is up to the position was there before the first round."

	all first: 1 last: aPosition
]

{ #category : 'accessing' }
DLGrowth >> delta [

	^ delta
]

{ #category : 'accessing' }
DLGrowth >> earlier [

	^ earlier
]

{ #category : 'testing' }
DLGrowth >> hasNews [

	^ delta isEmpty not
]

{ #category : 'initialization' }
DLGrowth >> setTable: aTable [

	table := aTable.
	all := DLView on: aTable.
	delta := DLView on: aTable.
	earlier := DLView on: aTable
]

{ #category : 'accessing' }
DLGrowth >> table [

	^ table
]
