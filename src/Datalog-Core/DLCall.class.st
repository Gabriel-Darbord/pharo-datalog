"
I am the value that a functor gives for my arguments: `a + 1`, `cat(a, ""x"")`, or a block.

My kind is the type of my arguments when it is known. It decides, for a word of a given size, how a result that is too large wraps around.
"
Class {
	#name : 'DLCall',
	#superclass : 'DLTerm',
	#instVars : [
		'functor',
		'arguments',
		'kind'
	],
	#category : 'Datalog-Core-Terms',
	#package : 'Datalog-Core',
	#tag : 'Terms'
}

{ #category : 'instance creation' }
DLCall class >> functor: aFunctor arguments: someTerms [

	^ self new setFunctor: aFunctor arguments: someTerms
]

{ #category : 'visiting' }
DLCall >> accept: aVisitor [

	^ aVisitor visitCall: self
]

{ #category : 'accessing' }
DLCall >> arguments [

	^ arguments
]

{ #category : 'accessing' }
DLCall >> children [

	^ arguments
]

{ #category : 'compiling' }
DLCall >> expressionIn: aScope [

	^ functor expressionFor: (arguments collect: [ :each | each expressionIn: aScope ]) kind: kind in: aScope
]

{ #category : 'accessing' }
DLCall >> functor [

	^ functor
]

{ #category : 'testing' }
DLCall >> isCall [

	^ true
]

{ #category : 'testing' }
DLCall >> isGenerator [

	^ functor isGenerator
]

{ #category : 'testing' }
DLCall >> isInfixCall [

	^ functor isInfix and: [ arguments size = 2 ]
]

{ #category : 'testing' }
DLCall >> isOperator [

	^ functor isOperatorFor: arguments size
]

{ #category : 'accessing' }
DLCall >> kind [

	^ kind
]

{ #category : 'accessing' }
DLCall >> kind: aSymbolOrNil [

	kind := aSymbolOrNil
]

{ #category : 'initialization' }
DLCall >> setFunctor: aFunctor arguments: someTerms [

	functor := aFunctor.
	arguments := someTerms asArray
]

{ #category : 'typing' }
DLCall >> typedAs: aSignature [
	"All my arguments have one type when my arithmetic depends on it."

	kind := aSignature argumentAt: 1
]

{ #category : 'copying' }
DLCall >> withChildren: someNodes [

	^ self copy setFunctor: functor arguments: someNodes
]

{ #category : 'printing' }
DLCall >> writeOn: aStream [

	functor writeCall: arguments on: aStream
]
