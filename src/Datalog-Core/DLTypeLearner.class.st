"
I choose the type of each number, and the version of each operation, from the types that are left for its terms.
"
Class {
	#name : 'DLTypeLearner',
	#superclass : 'DLNodeVisitor',
	#instVars : [
		'typing'
	],
	#category : 'Datalog-Core-Types',
	#package : 'Datalog-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
DLTypeLearner class >> on: aTyping [

	^ self new setTyping: aTyping
]

{ #category : 'initialization' }
DLTypeLearner >> setTyping: aTyping [

	typing := aTyping
]

{ #category : 'private' }
DLTypeLearner >> versionOf: aCall [

	| results arguments |
	results := typing kindsOf: aCall.
	arguments := aCall arguments collect: [ :each | typing kindsOf: each ].
	^ (aCall functor signaturesFor: arguments size)
		  detect: [ :signature |
				  (results includes: signature result) and: [
						  signature takesAnything or: [
							  (1 to: arguments size) allSatisfy: [ :index | (arguments at: index) includes: (signature argumentAt: index) ] ] ] ]
		  ifNone: [ nil ]
]

{ #category : 'visiting' }
DLTypeLearner >> visitAggregate: anAggregate [

	typing learn: anAggregate is: (anAggregate resultKind ifNil: [
			 #( float unsigned ) detect: [ :each | typing is: anAggregate target ofKind: each ] ifNone: [ #number ] ])
]

{ #category : 'visiting' }
DLTypeLearner >> visitCall: aCall [
	"The first version that agrees with the types: numbers are integers when nothing says otherwise."

	aCall functor isTyped ifFalse: [ ^ self ].
	typing learn: aCall is: (self versionOf: aCall)
]

{ #category : 'visiting' }
DLTypeLearner >> visitComparison: aComparison [
	"Only floats need to be known: a NaN is not equal to itself."

	| isFloat |
	isFloat := {
		           aComparison left.
		           aComparison right } allSatisfy: [ :each | typing is: each ofKind: #float ].
	typing learn: aComparison is: (isFloat ifTrue: [ #float ])
]

{ #category : 'visiting' }
DLTypeLearner >> visitConstant: aConstant [

	| possible found |
	possible := aConstant possibleKinds.
	possible size = 1 ifTrue: [ ^ typing learn: aConstant is: possible first ].
	found := (typing typesOf: aConstant) ifNil: [ #(  ) ] ifNotNil: [ :types | types collect: [ :each | each kind ] ].
	typing learn: aConstant is: (possible detect: [ :each | found includes: each ] ifNone: [ nil ])
]
