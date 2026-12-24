"
I am the simple form of a rule: one head, and literals that must all be true. A rule makes me with #clauses, and errors, plans and proofs lead back to it.
"
Class {
	#name : 'DLClause',
	#superclass : 'DLNode',
	#instVars : [
		'rule',
		'head',
		'literals'
	],
	#category : 'Datalog-Core-Rules',
	#package : 'Datalog-Core',
	#tag : 'Rules'
}

{ #category : 'instance creation' }
DLClause class >> rule: aRule head: anAtom literals: someLiterals [

	^ self new setRule: aRule head: anAtom literals: someLiterals
]

{ #category : 'accessing' }
DLClause >> children [

	^ { head } , literals
]

{ #category : 'testing' }
DLClause >> hasCounter [

	self nodesDo: [ :each | each isCounter ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'accessing' }
DLClause >> head [

	^ head
]

{ #category : 'testing' }
DLClause >> isFact [

	^ literals isEmpty
]

{ #category : 'accessing' }
DLClause >> literals [

	^ literals
]

{ #category : 'accessing' }
DLClause >> parts [
	"The literals, and the arguments of the head: an aggregate can be in both."

	^ literals asArray , head arguments
]

{ #category : 'accessing' }
DLClause >> place [

	^ rule place
]

{ #category : 'accessing' }
DLClause >> rule [

	^ rule
]

{ #category : 'initialization' }
DLClause >> setRule: aRule head: anAtom literals: someLiterals [

	rule := aRule.
	head := anAtom.
	literals := someLiterals asArray
]

{ #category : 'copying' }
DLClause >> withChildren: someNodes [

	^ self copy setRule: rule head: someNodes first literals: someNodes allButFirst
]

{ #category : 'printing' }
DLClause >> writeOn: aStream [

	head writeOn: aStream.
	literals ifNotEmpty: [
			aStream nextPutAll: ' :- '.
			self writeAll: literals on: aStream ].
	aStream nextPut: $.
]
