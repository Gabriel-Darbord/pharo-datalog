"
I am a part of a rule: a term, a literal, or the rule itself. I know the place in a text where I was read, or nil when a rule was written in Pharo.

I print as text that the parser reads, and #transform: makes a changed copy of me. I am never changed once I am in a program.
"
Class {
	#name : 'DLNode',
	#superclass : 'Object',
	#instVars : [
		'place'
	],
	#category : 'Datalog-Core-Rules',
	#package : 'Datalog-Core',
	#tag : 'Rules'
}

{ #category : 'visiting' }
DLNode >> accept: aVisitor [
	"Call the message of the visitor for my kind of node. Most kinds have none."

	
]

{ #category : 'enumerating' }
DLNode >> aggregates [
	"The aggregates in me, without those inside another aggregate."

	| found |
	found := OrderedCollection new.
	self outerNodesDo: [ :each | (each isAggregate and: [ each ~~ self ]) ifTrue: [ found add: each ] ].
	^ found
]

{ #category : 'accessing' }
DLNode >> children [
	"The nodes directly in me, in the order in which I print them."

	^ #(  )
]

{ #category : 'testing' }
DLNode >> isAggregate [

	^ false
]

{ #category : 'testing' }
DLNode >> isAtom [

	^ false
]

{ #category : 'testing' }
DLNode >> isCall [
	"Do I compute a value?"

	^ false
]

{ #category : 'testing' }
DLNode >> isComparison [

	^ false
]

{ #category : 'testing' }
DLNode >> isComputedAlone [
	"Must I be alone on a side of an equality, for the planner?"

	^ self isAggregate or: [ self isGenerator or: [ self isCounter ] ]
]

{ #category : 'testing' }
DLNode >> isConstant [

	^ false
]

{ #category : 'testing' }
DLNode >> isCounter [

	^ false
]

{ #category : 'testing' }
DLNode >> isEquality [

	^ false
]

{ #category : 'testing' }
DLNode >> isGenerator [
	"Do I give several values at a time?"

	^ false
]

{ #category : 'testing' }
DLNode >> isIteration [

	^ false
]

{ #category : 'testing' }
DLNode >> isNegation [

	^ false
]

{ #category : 'testing' }
DLNode >> isOrder [
	"Do I compare with `<`, `<=`, `>` or `>=`?"

	^ false
]

{ #category : 'testing' }
DLNode >> isRecord [
	"Am I a record made from other terms?"

	^ false
]

{ #category : 'testing' }
DLNode >> isTest [
	"Am I a question to a block?"

	^ false
]

{ #category : 'testing' }
DLNode >> isTruth [

	^ false
]

{ #category : 'testing' }
DLNode >> isUnnamed [

	^ false
]

{ #category : 'testing' }
DLNode >> isVariable [

	^ false
]

{ #category : 'enumerating' }
DLNode >> nodesDo: aBlock [
	"Give me and every node in me, the bodies of the aggregates included."

	aBlock value: self.
	self children do: [ :each | each nodesDo: aBlock ]
]

{ #category : 'enumerating' }
DLNode >> outerNodesDo: aBlock [
	"As #nodesDo:, without what is in an aggregate."

	aBlock value: self.
	self children do: [ :each | each outerNodesDo: aBlock ]
]

{ #category : 'enumerating' }
DLNode >> outerVariableNames [
	"As #variableNames, without what is in an aggregate."

	| names |
	names := OrderedCollection new.
	self outerNodesDo: [ :each | each isVariable ifTrue: [ names addIfNotPresent: each name ] ].
	^ names
]

{ #category : 'accessing' }
DLNode >> place [

	^ place
]

{ #category : 'accessing' }
DLNode >> place: aPlace [

	place := aPlace
]

{ #category : 'printing' }
DLNode >> printOn: aStream [

	self writeOn: aStream
]

{ #category : 'copying' }
DLNode >> renamedBy: aRenaming [
	"Answer a copy of me for an instance of a component."

	^ self transform: [ :each |
			  each copy
				  place: (aRenaming place: each place);
				  takeNamesFrom: aRenaming;
				  yourself ]
]

{ #category : 'copying' }
DLNode >> takeNamesFrom: aRenaming [
	"I am a new copy. Most kinds of nodes name nothing."

	
]

{ #category : 'copying' }
DLNode >> transform: aBlock [
	"Answer a copy of me where each node is what the block answers for it, from the leaves up."

	| children |
	children := self children.
	^ aBlock value: (children isEmpty
			   ifTrue: [ self ]
			   ifFalse: [ self withChildren: (children collect: [ :each | each transform: aBlock ]) ])
]

{ #category : 'typing' }
DLNode >> typeKey [
	"What stands for me among the terms of a clause: all variables with one name are one term."

	^ self
]

{ #category : 'enumerating' }
DLNode >> variableNames [
	"The names of my variables, each once, in the order in which they are met."

	| names |
	names := OrderedCollection new.
	self nodesDo: [ :each | each isVariable ifTrue: [ names addIfNotPresent: each name ] ].
	^ names
]

{ #category : 'copying' }
DLNode >> withChildren: someNodes [
	"Answer a copy of me with these children, given in the order of #children."

	^ self
]

{ #category : 'testing' }
DLNode >> withoutCast [
	"The term that I say to be of a type, or me."

	^ self
]

{ #category : 'printing' }
DLNode >> writeAll: someNodes on: aStream [

	someNodes do: [ :each | each writeOn: aStream ] separatedBy: [ aStream nextPutAll: ', ' ]
]

{ #category : 'printing' }
DLNode >> writeOn: aStream [

	self subclassResponsibility
]
