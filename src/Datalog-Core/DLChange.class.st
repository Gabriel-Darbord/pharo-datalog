"
I am what changes in a relation from one answer to the next.

- #arrived and #left are the given facts that were added and removed, when rules give facts too.
- #withdrawn holds the facts taken out on suspicion. Some of them come back.
- #added and #removed are the difference, once the relation is up to date.
- #old shows the facts that were there before and were never taken out, and #before all the facts that were there before.
"
Class {
	#name : 'DLChange',
	#superclass : 'Object',
	#instVars : [
		'relation',
		'arrived',
		'left',
		'withdrawn',
		'growth',
		'added',
		'removed',
		'old',
		'before'
	],
	#category : 'Datalog-Core-Evaluation',
	#package : 'Datalog-Core',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
DLChange class >> of: aRelation [

	^ self new setRelation: aRelation
]

{ #category : 'changing' }
DLChange >> add: aTuple [
	"A given fact, in a relation without rules."

	(relation table add: aTuple) ifTrue: [ added add: aTuple ]
]

{ #category : 'accessing' }
DLChange >> added [

	^ added
]

{ #category : 'accessing' }
DLChange >> arrived [

	^ arrived
]

{ #category : 'accessing' }
DLChange >> before [

	^ before
]

{ #category : 'changing' }
DLChange >> begin [
	"Nothing has changed yet."

	added isEmpty ifFalse: [ added reset ].
	removed isEmpty ifFalse: [ removed reset ].
	self forgetWithdrawn.
	arrived := OrderedCollection new.
	left := OrderedCollection new.
	old first: 1 last: relation table size
]

{ #category : 'changing' }
DLChange >> catchUp [

	added catchUp.
	removed catchUp.
	withdrawn catchUp
]

{ #category : 'changing' }
DLChange >> emit: aTuple [
	"A derivation of the fact is gone. A given fact needs none."

	((relation table includes: aTuple) and: [ (relation given includes: aTuple) not ]) ifTrue: [ withdrawn add: aTuple ]
]

{ #category : 'changing' }
DLChange >> forgetWithdrawn [

	withdrawn size = 0 ifFalse: [ withdrawn reset ].
	growth beginAfter: 0
]

{ #category : 'accessing' }
DLChange >> growth [
	"The growth of the facts withdrawn."

	^ growth
]

{ #category : 'testing' }
DLChange >> hasGivenNews [

	^ arrived isEmpty not or: [ left isEmpty not ]
]

{ #category : 'testing' }
DLChange >> isEffective [
	"Did the relation change?"

	^ added isEmpty not or: [ removed isEmpty not ]
]

{ #category : 'accessing' }
DLChange >> left [

	^ left
]

{ #category : 'accessing' }
DLChange >> old [

	^ old
]

{ #category : 'changing' }
DLChange >> remove: aTuple [

	(relation table remove: aTuple) ifFalse: [ ^ self ].
	removed add: aTuple.
	withdrawn add: aTuple
]

{ #category : 'accessing' }
DLChange >> removed [

	^ removed
]

{ #category : 'initialization' }
DLChange >> setRelation: aRelation [

	relation := aRelation.
	withdrawn := DLTable arity: relation arity.
	added := DLTable arity: relation arity.
	removed := DLTable arity: relation arity.
	growth := DLGrowth on: withdrawn.
	old := DLView on: relation table.
	before := DLUnionView of: {
			          old.
			          (DLWholeView on: withdrawn) }.
	self begin
]

{ #category : 'changing' }
DLChange >> settle [
	"The relation is up to date: see what is different."

	withdrawn do: [ :each | (relation table includes: each) ifFalse: [ removed add: each ] ].
	relation table from: old last + 1 do: [ :each | (withdrawn includes: each) ifFalse: [ added add: each ] ].
	self catchUp
]

{ #category : 'changing' }
DLChange >> takeOut [

	withdrawn do: [ :each | relation table remove: each ]
]

{ #category : 'changing' }
DLChange >> withdrawAll [
	"The relation begins again from nothing."

	self forgetWithdrawn.
	relation table do: [ :each | withdrawn add: each ].
	old first: 1 last: 0
]

{ #category : 'accessing' }
DLChange >> withdrawn [

	^ withdrawn
]
