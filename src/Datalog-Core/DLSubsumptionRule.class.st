"
I say that a fact is not kept when there is a better one in the same relation:

	path(a, b, d) <= path(a, b, e) :- e < d.

The fact on the left goes as soon as the one on the right is there. In Pharo:

	program rule: [ :a :b :d :e | (path @ { a. b. d }) subsumedBy: path @ { a. b. e } if: e < d ]

My clauses have both facts at the beginning of their body. I give no fact, so `DLSubsumption` runs them, and not the rounds of the other rules.
"
Class {
	#name : 'DLSubsumptionRule',
	#superclass : 'DLRule',
	#instVars : [
		'lesser',
		'greater',
		'condition'
	],
	#category : 'Datalog-Core-Rules',
	#package : 'Datalog-Core',
	#tag : 'Rules'
}

{ #category : 'instance creation' }
DLSubsumptionRule class >> lesser: anAtom greater: anotherAtom condition: aLiteral [

	^ self new setLesser: anAtom greater: anotherAtom condition: aLiteral
]

{ #category : 'accessing' }
DLSubsumptionRule >> children [

	^ {
		  lesser.
		  greater.
		  condition }
]

{ #category : 'accessing' }
DLSubsumptionRule >> condition [

	^ condition
]

{ #category : 'accessing' }
DLSubsumptionRule >> greater [
	"The fact that stays."

	^ greater
]

{ #category : 'testing' }
DLSubsumptionRule >> isFact [

	^ false
]

{ #category : 'testing' }
DLSubsumptionRule >> isSubsumption [

	^ true
]

{ #category : 'accessing' }
DLSubsumptionRule >> lesser [
	"The fact that goes."

	^ lesser
]

{ #category : 'private' }
DLSubsumptionRule >> named: anAtom from: anInteger [
	"Each column needs a name, to compare the two facts as a whole. No name of a text has a `%`."

	^ anAtom withChildren: (anAtom arguments withIndexCollect: [ :each :index |
				   each isUnnamed
					   ifTrue: [ DLVariable named: ('_' , (anInteger + index) printString , '%') asSymbol ]
					   ifFalse: [ each ] ])
]

{ #category : 'initialization' }
DLSubsumptionRule >> setLesser: anAtom greater: anotherAtom condition: aLiteral [

	| named |
	lesser := anAtom.
	greater := anotherAtom.
	condition := aLiteral.
	named := self named: lesser from: 0.
	self setHeads: { named } body: (DLConjunction with: {
				 named.
				 (self named: greater from: lesser arity).
				 condition })
]

{ #category : 'copying' }
DLSubsumptionRule >> withChildren: someNodes [

	^ self copy setLesser: someNodes first greater: someNodes second condition: someNodes last
]

{ #category : 'printing' }
DLSubsumptionRule >> writeOn: aStream [

	lesser writeOn: aStream.
	aStream nextPutAll: ' <= '.
	greater writeOn: aStream.
	aStream nextPutAll: ' :- '.
	condition writeOn: aStream.
	aStream nextPut: $.
]
