"
I am a Datalog program: relations, facts and rules. I answer what follows from the facts.

	| program sends reaches |
	program := DLProgram new.
	sends := program relation: 'sends' columns: #( from to ).
	reaches := program relation: 'reaches' columns: #( from to ).
	program rule: [ :a :b | reaches @ { a. b } if: sends @ { a. b } ].
	program rule: [ :a :b :c | reaches @ { a. c } if: { reaches @ { a. b }. sends @ { b. c } } ].
	sends addAll: #( #( start run ) #( run stop ) ).
	reaches asArray

Nothing is computed before the first question, and then only what the question needs.
"
Class {
	#name : 'DLProgram',
	#superclass : 'Object',
	#instVars : [
		'relations',
		'rules',
		'wordSize',
		'growthLimit',
		'arithmetics',
		'counter',
		'components'
	],
	#category : 'Datalog-Core-Rules',
	#package : 'Datalog-Core',
	#tag : 'Rules'
}

{ #category : 'declaring' }
DLProgram >> addRelation: aRelation [

	(relations includesKey: aRelation name) ifTrue: [ DLError signal: 'There is already a relation ' , aRelation name ].
	self forgetAnswers.
	^ relations at: aRelation name put: aRelation
]

{ #category : 'declaring' }
DLProgram >> addRule: aRule [

	self forgetAnswers.
	^ rules add: aRule
]

{ #category : 'accessing' }
DLProgram >> arithmeticFor: aKindOrNil [

	^ arithmetics at: (aKindOrNil ifNil: [ #any ]) ifAbsentPut: [ DLArithmetic for: aKindOrNil wordSize: wordSize ]
]

{ #category : 'evaluation' }
DLProgram >> check [
	"Signal an error that says everything that is wrong in me."

	(DLChecker on: self) check
]

{ #category : 'evaluation' }
DLProgram >> clauses [
	"The clauses of my rules, and those of the relations that are equivalences."

	^ (rules flatCollect: [ :each | each clauses ]) , (self relations flatCollect: [ :each | self equivalenceClausesOf: each ])
]

{ #category : 'accessing' }
DLProgram >> components [
	"The relations that have rules, in the order of their computation, with those that need each other together."

	self prepare.
	^ components
]

{ #category : 'evaluation' }
DLProgram >> compute [
	"Compute every relation now."

	self relations do: [ :each | self computeRelation: each ]
]

{ #category : 'evaluation' }
DLProgram >> computeRelation: aRelation [
	"Compute what the relation needs, or bring it up to date."

	self prepare.
	[
		self update.
		aRelation component ifNotNil: [ :component | component compute ] ] ifCurtailed: [ self forgetAnswers ]
]

{ #category : 'copying' }
DLProgram >> copyWithoutAnswers [
	"Answer a program with the same relations, given facts and rules, and nothing computed."

	| copy |
	copy := self class new.
	copy
		wordSize: wordSize;
		growthLimit: growthLimit.
	relations do: [ :each | copy addRelation: (each copyIn: copy) ].
	rules do: [ :each | copy addRule: each ].
	^ copy
]

{ #category : 'accessing' }
DLProgram >> counter [

	^ counter
]

{ #category : 'evaluation' }
DLProgram >> equivalenceClausesOf: aRelation [

	| a b c |
	aRelation isEquivalence ifFalse: [ ^ #(  ) ].
	a := DLVariable named: #a.
	b := DLVariable named: #b.
	c := DLVariable named: #c.
	^ {
		  (aRelation @ {
			   b.
			   a } if: aRelation @ {
				   a.
				   b }).
		  (aRelation @ {
			   a.
			   a } if: aRelation @ {
				   a.
				   b }).
		  (aRelation @ {
			   a.
			   c } if: {
				   (aRelation @ {
					    a.
					    b }).
				   (aRelation @ {
					    b.
					    c }) }) } flatCollect: [ :each | each clauses ]
]

{ #category : 'evaluation' }
DLProgram >> forgetAnswers [
	"The rules are not what they were: the next question computes from nothing."

	components ifNil: [ ^ self ].
	components := nil.
	counter := DLCount new.
	relations do: [ :each | each forgetAnswers ]
]

{ #category : 'accessing' }
DLProgram >> growthLimit [
	"The number of facts at which a computation is stopped, when its rules can make new values without end."

	^ growthLimit
]

{ #category : 'accessing' }
DLProgram >> growthLimit: anInteger [

	growthLimit := anInteger
]

{ #category : 'initialization' }
DLProgram >> initialize [

	super initialize.
	relations := OrderedDictionary new.
	rules := OrderedCollection new.
	arithmetics := Dictionary new.
	counter := DLCount new.
	growthLimit := 1000000
]

{ #category : 'evaluation' }
DLProgram >> isPrepared [
	"Is there an answer that a change of the facts would make wrong?"

	^ components isNotNil
]

{ #category : 'evaluation' }
DLProgram >> loweredClauses [

	^ self clauses collect: [ :each | DLLowering lower: each in: self ]
]

{ #category : 'evaluation' }
DLProgram >> prepare [

	components ifNotNil: [ ^ self ].
	self check.
	components := (DLLayers of: self loweredClauses in: self) components
]

{ #category : 'declaring' }
DLProgram >> relation: aName columns: someColumns [
	"Answer a new relation. A column is a name, or an association between a name and the name of a type."

	^ self addRelation: (DLRelation named: aName columns: someColumns in: self)
]

{ #category : 'declaring' }
DLProgram >> relationNamed: aName [

	^ self relationNamed: aName ifAbsent: [ DLError signal: 'There is no relation ' , aName ]
]

{ #category : 'declaring' }
DLProgram >> relationNamed: aName ifAbsent: aBlock [

	^ relations at: aName asString ifAbsent: aBlock
]

{ #category : 'accessing' }
DLProgram >> relations [

	^ relations values
]

{ #category : 'declaring' }
DLProgram >> removeRule: aRule [

	rules remove: aRule ifAbsent: [ DLError signal: 'This rule is not in the program: ' , aRule printString ].
	self forgetAnswers.
	^ aRule
]

{ #category : 'declaring' }
DLProgram >> rule: aBlock [
	"The arguments of the block are the variables of the rule, under the same names. It answers a rule, or an atom for a fact."

	| rule |
	rule := aBlock valueWithArguments: (aBlock argumentNames collect: [ :each | DLVariable named: each asSymbol ] as: Array).
	^ self addRule: (rule isAtom
			   ifTrue: [ rule asRule ]
			   ifFalse: [ rule ])
]

{ #category : 'accessing' }
DLProgram >> rules [

	^ rules
]

{ #category : 'evaluation' }
DLProgram >> update [
	"Some facts were added or removed: compute again what depends on them."

	(relations anySatisfy: [ :each | each hasPending ]) ifFalse: [ ^ self ].
	relations do: [ :each | each change begin ].
	relations do: [ :each | each takePending ].
	components do: [ :each | each isComputed ifTrue: [ each update ] ].
	relations do: [ :each | each compact ]
]

{ #category : 'accessing' }
DLProgram >> wordSize [

	^ wordSize
]

{ #category : 'accessing' }
DLProgram >> wordSize: anIntegerOrNil [
	"With 32 or 64, integers wrap around as in a processor and as in Souffle. With nil, they have no limit."

	wordSize := anIntegerOrNil.
	arithmetics := Dictionary new.
	self forgetAnswers
]
