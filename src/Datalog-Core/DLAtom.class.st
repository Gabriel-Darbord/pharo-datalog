"
I am a relation applied to terms, as `sends(a, b)`. In a body I ask for the facts that match, and in a head I say what follows.

In Pharo, the message `@` to a relation makes me: `sends @ { a. b }`.
"
Class {
	#name : 'DLAtom',
	#superclass : 'DLLiteral',
	#instVars : [
		'relationName',
		'arguments'
	],
	#category : 'Datalog-Core-Literals',
	#package : 'Datalog-Core',
	#tag : 'Literals'
}

{ #category : 'instance creation' }
DLAtom class >> relation: aString arguments: someObjects [

	^ self new setRelationName: aString arguments: (someObjects collect: [ :each | DLTerm from: each ])
]

{ #category : 'visiting' }
DLAtom >> accept: aVisitor [

	^ aVisitor visitAtom: self
]

{ #category : 'accessing' }
DLAtom >> arguments [

	^ arguments
]

{ #category : 'accessing' }
DLAtom >> arity [

	^ arguments size
]

{ #category : 'converting' }
DLAtom >> asRule [
	"I am true without condition: a fact."

	^ self if: #(  )
]

{ #category : 'accessing' }
DLAtom >> children [

	^ arguments
]

{ #category : 'combining' }
DLAtom >> if: aBody [
	"Answer the rule that says that I follow from the body: a literal, or a collection of literals that must all be true."

	^ DLRule heads: { self } body: (DLLiteral from: aBody)
]

{ #category : 'testing' }
DLAtom >> isAtom [

	^ true
]

{ #category : 'combining' }
DLAtom >> not [

	^ (DLNegation atom: self)
		  place: place;
		  yourself
]

{ #category : 'accessing' }
DLAtom >> relationName [

	^ relationName
]

{ #category : 'copying' }
DLAtom >> renamed: aString [
	"Answer the same atom of another relation."

	^ self copy setRelationName: aString arguments: arguments
]

{ #category : 'initialization' }
DLAtom >> setRelationName: aString arguments: someTerms [

	relationName := aString.
	arguments := someTerms asArray
]

{ #category : 'rules' }
DLAtom >> subsumedBy: anAtom if: aBody [
	"Answer the rule that says that I am not kept when the other fact is there and the body is true. Both are facts of one relation."

	^ DLSubsumptionRule lesser: self greater: anAtom condition: (DLLiteral from: aBody)
]

{ #category : 'copying' }
DLAtom >> takeNamesFrom: aRenaming [

	relationName := aRenaming relation: relationName
]

{ #category : 'copying' }
DLAtom >> withChildren: someNodes [

	^ self copy setRelationName: relationName arguments: someNodes
]

{ #category : 'printing' }
DLAtom >> writeOn: aStream [

	aStream
		nextPutAll: relationName;
		nextPut: $(.
	self writeAll: arguments on: aStream.
	aStream nextPut: $)
]
