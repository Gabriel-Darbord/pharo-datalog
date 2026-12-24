"
I am the simple form of a rule: one head, and literals that must all be true. A rule makes me with #clauses, and errors, plans and proofs lead back to it.
"
Class {
	#name : 'DLClause',
	#superclass : 'DLNode',
	#instVars : [
		'rule',
		'head',
		'literals',
		'known'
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

{ #category : 'accessing' }
DLClause >> comparedPositions [
	"The places of the two facts that a rule with `<=` compares: they are the first atoms."

	^ ((1 to: literals size) select: [ :each | (literals at: each) isAtom ]) first: 2
]

{ #category : 'accessing' }
DLClause >> conditions [
	"The literals, without the two facts that a rule with `<=` compares: these are no reason to compute the relation before itself."

	| compared |
	self isSubsumption ifFalse: [ ^ literals ].
	compared := self comparedPositions.
	^ (1 to: literals size) reject: [ :each | compared includes: each ] thenCollect: [ :each | literals at: each ]
]

{ #category : 'testing' }
DLClause >> hasCounter [
	"Does the result depend on when I am run?"

	self nodesDo: [ :each | (each isCounter or: [ each isIteration ]) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'accessing' }
DLClause >> head [

	^ head
]

{ #category : 'copying' }
DLClause >> head: anAtom literals: someLiterals [
	"Answer a copy of me with another head and other literals."

	^ self copy setRule: rule head: anAtom literals: someLiterals
]

{ #category : 'testing' }
DLClause >> isFact [

	^ literals isEmpty
]

{ #category : 'testing' }
DLClause >> isSubsumption [

	^ rule isSubsumption
]

{ #category : 'accessing' }
DLClause >> known [
	"The values of the variables that a question put in their place, by name."

	^ known ifNil: [ known := Dictionary new ]
]

{ #category : 'accessing' }
DLClause >> known: aDictionary [

	known := aDictionary
]

{ #category : 'accessing' }
DLClause >> literals [

	^ literals
]

{ #category : 'accessing' }
DLClause >> parts [
	"The conditions, and the arguments of the head: an aggregate can be in both."

	^ self conditions asArray , head arguments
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

	^ self head: someNodes first literals: someNodes allButFirst
]

{ #category : 'printing' }
DLClause >> writeOn: aStream [

	head writeOn: aStream.
	literals ifNotEmpty: [
			aStream nextPutAll: ' :- '.
			self writeAll: literals on: aStream ].
	aStream nextPut: $.
]
