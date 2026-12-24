"
I say that my heads follow from my body.

	reaches(a, c) :- reaches(a, b), sends(b, c).

In Pharo:

	program rule: [ :a :b :c | (reaches @ { a. c }) if: { reaches @ { a. b }. sends @ { b. c } } ]

For the evaluation I am split into clauses: one for each head and for each way through the disjunctions of my body.
"
Class {
	#name : 'DLRule',
	#superclass : 'DLNode',
	#instVars : [
		'heads',
		'body',
		'plan'
	],
	#category : 'Datalog-Core-Rules',
	#package : 'Datalog-Core',
	#tag : 'Rules'
}

{ #category : 'instance creation' }
DLRule class >> heads: someAtoms body: aLiteral [

	^ self new setHeads: someAtoms body: aLiteral
]

{ #category : 'accessing' }
DLRule >> body [

	^ body
]

{ #category : 'accessing' }
DLRule >> children [

	^ heads , { body }
]

{ #category : 'accessing' }
DLRule >> clauses [

	| ways |
	ways := body ways.
	^ heads flatCollect: [ :head | ways collect: [ :way | DLClause rule: self head: head literals: way ] ]
]

{ #category : 'accessing' }
DLRule >> heads [

	^ heads
]

{ #category : 'testing' }
DLRule >> isFact [

	^ body children isEmpty and: [ body needsParentheses ]
]

{ #category : 'testing' }
DLRule >> isSubsumption [
	"Do I say which facts go, and not which facts follow?"

	^ false
]

{ #category : 'accessing' }
DLRule >> plan [
	"The orders asked for with `.plan`, or nil."

	^ plan
]

{ #category : 'accessing' }
DLRule >> plan: aPlanLineOrNil [

	plan := aPlanLineOrNil
]

{ #category : 'initialization' }
DLRule >> setHeads: someAtoms body: aLiteral [

	heads := someAtoms asArray.
	body := aLiteral
]

{ #category : 'copying' }
DLRule >> withChildren: someNodes [

	^ self copy setHeads: someNodes allButLast body: someNodes last
]

{ #category : 'printing' }
DLRule >> writeOn: aStream [

	self writeAll: heads on: aStream.
	self isFact ifFalse: [
			aStream nextPutAll: ' :- '.
			body writeOn: aStream ].
	aStream nextPut: $.
]
