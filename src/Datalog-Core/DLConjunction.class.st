"
I am true when all my literals are.
"
Class {
	#name : 'DLConjunction',
	#superclass : 'DLLiteral',
	#instVars : [
		'literals'
	],
	#category : 'Datalog-Core-Literals',
	#package : 'Datalog-Core',
	#tag : 'Literals'
}

{ #category : 'instance creation' }
DLConjunction class >> with: someLiterals [

	^ self new setLiterals: someLiterals
]

{ #category : 'combining' }
DLConjunction >> & aLiteral [

	^ self class with: literals , { aLiteral }
]

{ #category : 'accessing' }
DLConjunction >> children [

	^ literals
]

{ #category : 'accessing' }
DLConjunction >> literals [

	^ literals
]

{ #category : 'testing' }
DLConjunction >> needsParentheses [

	^ true
]

{ #category : 'combining' }
DLConjunction >> not [

	^ DLDisjunction with: (literals collect: [ :each | each not ])
]

{ #category : 'initialization' }
DLConjunction >> setLiterals: someLiterals [

	literals := someLiterals asArray
]

{ #category : 'accessing' }
DLConjunction >> ways [
	"One for each choice of a way for each of my literals."

	^ literals inject: { #(  ) } into: [ :ways :literal | ways flatCollect: [ :way | literal ways collect: [ :each | way , each ] ] ]
]

{ #category : 'copying' }
DLConjunction >> withChildren: someNodes [

	^ self copy setLiterals: someNodes
]

{ #category : 'printing' }
DLConjunction >> writeOn: aStream [

	self writeOn: aStream separator: ', '
]

{ #category : 'printing' }
DLConjunction >> writeOn: aStream separator: aString [

	literals
		do: [ :each |
				each needsParentheses
					ifTrue: [
							aStream nextPut: $(.
							each writeOn: aStream.
							aStream nextPut: $) ]
					ifFalse: [ each writeOn: aStream ] ]
		separatedBy: [ aStream nextPutAll: aString ]
]
