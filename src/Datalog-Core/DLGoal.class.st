"
I am the part of a relation that a question needs: the facts that have certain values in certain columns.

`reaches[1]` is the part of `reaches` for some values of its first column, and the relation `?reaches[1]` has these values.
"
Class {
	#name : 'DLGoal',
	#superclass : 'Object',
	#instVars : [
		'relation',
		'columns',
		'space'
	],
	#category : 'Datalog-Core-Planning',
	#package : 'Datalog-Core',
	#tag : 'Planning'
}

{ #category : 'instance creation' }
DLGoal class >> of: aRelation columns: someColumns space: anInteger [

	^ self new setRelation: aRelation columns: someColumns space: anInteger
]

{ #category : 'accessing' }
DLGoal >> clauses [
	"What the program says of the relation."

	^ relation component clauses select: [ :each | each head relationName = relation name ]
]

{ #category : 'accessing' }
DLGoal >> columns [
	"The numbers of the columns whose values are asked for."

	^ columns
]

{ #category : 'accessing' }
DLGoal >> givenName [

	^ relation name , '[given]'
]

{ #category : 'accessing' }
DLGoal >> name [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: relation name;
				  nextPut: $[.
			  columns do: [ :each | stream print: each ] separatedBy: [ stream nextPut: $, ].
			  stream nextPut: $].
			  space = 0 ifFalse: [
					  stream
						  nextPut: $#;
						  print: space ] ]
]

{ #category : 'printing' }
DLGoal >> printOn: aStream [

	aStream nextPutAll: self name
]

{ #category : 'atoms' }
DLGoal >> questionFrom: someTerms [
	"The atom that asks for the values that these arguments of the relation have. Nil when I ask for everything."

	columns ifEmpty: [ ^ nil ].
	^ DLAtom relation: self questionName arguments: (columns collect: [ :each | someTerms at: each ])
]

{ #category : 'accessing' }
DLGoal >> questionName [
	"The name of the relation with the values that are asked for."

	^ '?' , self name
]

{ #category : 'accessing' }
DLGoal >> relation [
	"The one of the program."

	^ relation
]

{ #category : 'initialization' }
DLGoal >> setRelation: aRelation columns: someColumns space: anInteger [

	relation := aRelation.
	columns := someColumns.
	space := anInteger
]

{ #category : 'accessing' }
DLGoal >> space [
	"0, or the number of the negation or aggregate that I am for."

	^ space
]
