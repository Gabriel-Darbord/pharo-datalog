"
I am the table of a relation with `choice-domain`: for each key, I keep one tuple with the same values in its columns, the first that comes.

	| table |
	table := DLChoiceTable arity: 2 keys: #( #( 1 ) ).
	table add: #( 1 2 ).
	table add: #( 1 3 ).
	table asArray ""#( #( 1 2 ) )""
"
Class {
	#name : 'DLChoiceTable',
	#superclass : 'DLTable',
	#instVars : [
		'choices'
	],
	#category : 'Datalog-Core-Storage',
	#package : 'Datalog-Core',
	#tag : 'Storage'
}

{ #category : 'instance creation' }
DLChoiceTable class >> arity: anInteger keys: someArrays [
	"A key is an Array with the numbers of its columns."

	^ (self arity: anInteger)
		  setKeys: someArrays;
		  yourself
]

{ #category : 'adding' }
DLChoiceTable >> add: aTuple [

	(choices anySatisfy: [ :each | (each positionLike: aTuple) ~= 0 ]) ifTrue: [ ^ false ].
	(super add: aTuple) ifFalse: [ ^ false ].
	choices do: [ :each | each catchUp ].
	^ true
]

{ #category : 'removing' }
DLChoiceTable >> compact [

	super compact.
	choices do: [ :each |
			each
				reset;
				catchUp ]
]

{ #category : 'initialization' }
DLChoiceTable >> reset [

	super reset.
	choices do: [ :each | each reset ]
]

{ #category : 'initialization' }
DLChoiceTable >> setArity: anInteger [

	choices := #(  ).
	super setArity: anInteger
]

{ #category : 'initialization' }
DLChoiceTable >> setKeys: someArrays [

	choices := someArrays collect: [ :each | DLIndex on: self columns: each ]
]
