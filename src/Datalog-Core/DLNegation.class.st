"
I am true when no fact matches my atom: `!sends(a, _)`. The variables with a name must get their value from another literal.
"
Class {
	#name : 'DLNegation',
	#superclass : 'DLLiteral',
	#instVars : [
		'atom'
	],
	#category : 'Datalog-Core-Literals',
	#package : 'Datalog-Core',
	#tag : 'Literals'
}

{ #category : 'instance creation' }
DLNegation class >> atom: anAtom [

	^ self new setAtom: anAtom
]

{ #category : 'visiting' }
DLNegation >> accept: aVisitor [

	^ aVisitor visitNegation: self
]

{ #category : 'accessing' }
DLNegation >> atom [

	^ atom
]

{ #category : 'accessing' }
DLNegation >> children [

	^ { atom }
]

{ #category : 'testing' }
DLNegation >> isNegation [

	^ true
]

{ #category : 'combining' }
DLNegation >> not [

	^ atom
]

{ #category : 'initialization' }
DLNegation >> setAtom: anAtom [

	atom := anAtom
]

{ #category : 'copying' }
DLNegation >> withChildren: someNodes [

	^ self copy setAtom: someNodes first
]

{ #category : 'printing' }
DLNegation >> writeOn: aStream [

	aStream nextPut: $!.
	atom writeOn: aStream
]
