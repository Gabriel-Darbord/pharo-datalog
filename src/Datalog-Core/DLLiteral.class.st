"
I am a condition in the body of a rule. `&`, `|` and #not combine me with others.
"
Class {
	#name : 'DLLiteral',
	#superclass : 'DLNode',
	#category : 'Datalog-Core-Literals',
	#package : 'Datalog-Core',
	#tag : 'Literals'
}

{ #category : 'instance creation' }
DLLiteral class >> from: anObject [
	"Answer the literal for a body given as one literal, or as a collection of literals which must all be true."

	^ (anObject isKindOf: DLLiteral)
		  ifTrue: [ anObject ]
		  ifFalse: [
				  anObject size = 1
					  ifTrue: [ anObject first ]
					  ifFalse: [ DLConjunction with: anObject ] ]
]

{ #category : 'combining' }
DLLiteral >> & aLiteral [

	^ DLConjunction with: {
			  self.
			  aLiteral }
]

{ #category : 'testing' }
DLLiteral >> needsParentheses [

	^ false
]

{ #category : 'combining' }
DLLiteral >> not [
	"The literal that is true when I am not."

	self subclassResponsibility
]

{ #category : 'accessing' }
DLLiteral >> ways [
	"The ways to make me true: a collection of collections of literals, without conjunction or disjunction."

	^ { { self } }
]

{ #category : 'combining' }
DLLiteral >> | aLiteral [

	^ DLDisjunction with: {
			  self.
			  aLiteral }
]
