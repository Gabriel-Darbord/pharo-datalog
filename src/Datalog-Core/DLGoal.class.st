"
I am the part of a relation that a question needs: the facts that have certain values in certain columns.

`reaches[1]` is the part of `reaches` for some values of its first column, and the relation `?reaches[1]` has these values.

When the only values are constants, #terms has them. They take the place of the variables in my clauses, so that a negation there names a value too.

#space tells parts with the same columns from each other. #innerSpace is the one of the parts that my clauses ask for.
"
Class {
	#name : 'DLGoal',
	#superclass : 'Object',
	#instVars : [
		'relation',
		'columns',
		'space',
		'terms',
		'innerSpace'
	],
	#category : 'Datalog-Core-Planning',
	#package : 'Datalog-Core',
	#tag : 'Planning'
}

{ #category : 'instance creation' }
DLGoal class >> of: aRelation columns: someColumns space: anInteger [

	^ self
		  of: aRelation
		  columns: someColumns
		  terms: nil
		  space: anInteger
		  innerSpace: anInteger
]

{ #category : 'instance creation' }
DLGoal class >> of: aRelation columns: someColumns terms: someConstantsOrNil space: anInteger innerSpace: anotherInteger [

	^ self new
		  setRelation: aRelation
		  columns: someColumns
		  terms: someConstantsOrNil
		  space: anInteger
		  innerSpace: anotherInteger
]

{ #category : 'accessing' }
DLGoal >> clauses [
	"What the program says of the relation, for my constants if I have some."

	| found |
	found := relation component clauses select: [ :each | each head relationName = relation name ].
	^ terms ifNil: [ found ] ifNotNil: [ found collect: [ :each | self specialize: each ] ]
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
DLGoal >> innerSpace [

	^ innerSpace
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
DLGoal >> setRelation: aRelation columns: someColumns terms: someConstantsOrNil space: anInteger innerSpace: anotherInteger [

	relation := aRelation.
	columns := someColumns.
	terms := someConstantsOrNil.
	space := anInteger.
	innerSpace := anotherInteger
]

{ #category : 'accessing' }
DLGoal >> space [
	"0 for the parts that the question asks for, and another number for one that has its own constants."

	^ space
]

{ #category : 'private' }
DLGoal >> specialize: aClause [
	"Put my constants in the place of the variables of the head. The question still says which constant is asked for, so what cannot change may stay: a constant, and a variable that an aggregate or a generator gives."

	| values |
	values := Dictionary new.
	columns with: terms do: [ :column :term |
			| argument |
			argument := aClause head arguments at: column.
			argument isVariable ifTrue: [ values at: argument name ifAbsentPut: [ term ] ] ].
	aClause nodesDo: [ :each |
			((each isEquality and: [ each right isComputedAlone ]) and: [ each left isVariable ]) ifTrue: [
				values removeKey: each left name ifAbsent: [ ] ] ].
	^ (aClause transform: [ :each |
				   each isVariable
					   ifTrue: [ values at: each name ifAbsent: [ each ] ]
					   ifFalse: [ each ] ])
		  known: (values collect: [ :each | each value ]);
		  yourself
]
