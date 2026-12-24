"
I am true when one of my literals is. A rule with me is as good as one rule for each of them.
"
Class {
	#name : 'DLDisjunction',
	#superclass : 'DLConjunction',
	#category : 'Datalog-Core-Literals',
	#package : 'Datalog-Core',
	#tag : 'Literals'
}

{ #category : 'combining' }
DLDisjunction >> & aLiteral [

	^ DLConjunction with: {
			  self.
			  aLiteral }
]

{ #category : 'combining' }
DLDisjunction >> not [

	^ DLConjunction with: (literals collect: [ :each | each not ])
]

{ #category : 'accessing' }
DLDisjunction >> ways [

	^ literals flatCollect: [ :each | each ways ]
]

{ #category : 'printing' }
DLDisjunction >> writeOn: aStream [

	self writeOn: aStream separator: '; '
]

{ #category : 'combining' }
DLDisjunction >> | aLiteral [

	^ self class with: literals , { aLiteral }
]
