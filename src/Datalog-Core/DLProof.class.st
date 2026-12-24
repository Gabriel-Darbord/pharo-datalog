"
I say why a fact is an answer: the rule that gives it, the values of the variables of the rule, and a proof for each fact that the rule reads.

	| program |
	program := DLProgram fromString: '
		.decl sends(from: symbol, to: symbol)
		.decl reaches(from: symbol, to: symbol)
		sends(""start"", ""run""). sends(""run"", ""stop"").
		reaches(a, b) :- sends(a, b).
		reaches(a, c) :- reaches(a, b), sends(b, c).'.
	program why: 'reaches(""start"", ""stop"")'

I print myself as a tree:

	reaches(""start"", ""stop"")
	  by reaches(a, c) :- reaches(a, b), sends(b, c).
	    reaches(""start"", ""run"")
	      by reaches(a, b) :- sends(a, b).
	        sends(""start"", ""run""): given
	    sends(""run"", ""stop""): given

A fact without a rule is a leaf: somebody gave it, or it comes from an object or a block.

A fact can have many proofs. I am one that needs few rounds of the evaluation: a fact is never used to prove itself.

What a rule denies, compares or counts is in #conditions. I do not prove a negation or an aggregate: they are about all the facts of a relation.

I am a picture of the moment when I was asked for. A change of the program does not change me.
"
Class {
	#name : 'DLProof',
	#superclass : 'Object',
	#instVars : [
		'relation',
		'fact',
		'clause',
		'values',
		'premises',
		'isReplaced'
	],
	#category : 'Datalog-Core-Proofs',
	#package : 'Datalog-Core',
	#tag : 'Proofs'
}

{ #category : 'instance creation' }
DLProof class >> of: aTuple in: aRelation [
	"The fact needs no rule."

	^ self
		  of: aTuple
		  in: aRelation
		  by: nil
		  values: Dictionary new
		  premises: #(  )
]

{ #category : 'instance creation' }
DLProof class >> of: aTuple in: aRelation by: aClauseOrNil values: aDictionary premises: someProofs [

	^ self new
		  setFact: aTuple
		  relation: aRelation
		  clause: aClauseOrNil
		  values: aDictionary
		  premises: someProofs
]

{ #category : 'accessing' }
DLProof >> clause [
	"The way through the rule that gives the fact, in the few forms that the planner knows, or nil."

	^ clause
]

{ #category : 'accessing' }
DLProof >> conditions [
	"What else the rule asks for, with the values in the place of the variables: comparisons, negations, aggregates."

	clause ifNil: [ ^ #(  ) ].
	^ clause literals reject: [ :each | each isAtom ] thenCollect: [ :each | self valued: each ]
]

{ #category : 'accessing' }
DLProof >> fact [

	^ fact
]

{ #category : 'testing' }
DLProof >> isGiven [
	"Is it true without a rule?"

	^ clause isNil
]

{ #category : 'testing' }
DLProof >> isReplaced [
	"Was the fact there when a rule read it, and did a better one take its place later? A rule with `<=` says which one is better."

	^ isReplaced
]

{ #category : 'accessing' }
DLProof >> origin [
	"In a few words, where the fact comes from when no rule gives it."

	^ relation originOfFacts
]

{ #category : 'accessing' }
DLProof >> premises [
	"The proofs of the facts that the rule reads, in the order of its atoms."

	^ premises
]

{ #category : 'printing' }
DLProof >> printOn: aStream [

	aStream nextPutAll: self text
]

{ #category : 'accessing' }
DLProof >> relation [

	^ relation
]

{ #category : 'accessing' }
DLProof >> rule [
	"The rule that gives the fact, or nil when it needs none."

	^ clause ifNotNil: [ clause rule ]
]

{ #category : 'initialization' }
DLProof >> setFact: aTuple relation: aRelation clause: aClauseOrNil values: aDictionary premises: someProofs [

	fact := aTuple.
	relation := aRelation.
	clause := aClauseOrNil.
	values := aDictionary.
	premises := someProofs.
	isReplaced := relation subsumption isNotNil and: [ (relation table includes: fact) not ]
]

{ #category : 'printing' }
DLProof >> text [
	"The whole tree. A fact that is used twice has its proof at the first place."

	^ String streamContents: [ :stream | self writeOn: stream level: 0 seen: IdentitySet new ]
]

{ #category : 'private' }
DLProof >> valued: aLiteral [
	"The variables that have no value are inside an aggregate. Their number is only there to tell them apart."

	^ aLiteral transform: [ :each |
			  each isVariable
				  ifFalse: [ each ]
				  ifTrue: [
						  values
							  at: each name
							  ifPresent: [ :value | DLConstant value: value ]
							  ifAbsent: [ DLVariable named: (each name copyReplaceAll: '%' with: '_') asSymbol ] ] ]
]

{ #category : 'accessing' }
DLProof >> values [
	"The values of the variables of the rule, by name."

	^ values associationsSelect: [ :each | (each key includes: $%) not ]
]

{ #category : 'printing' }
DLProof >> writeFactOn: aStream [

	(DLAtom relation: relation name arguments: (fact collect: [ :each | DLConstant value: each ])) writeOn: aStream.
	isReplaced ifTrue: [ aStream nextPutAll: ' (replaced later)' ]
]

{ #category : 'printing' }
DLProof >> writeOn: aStream level: anInteger seen: aSet [

	aStream space: anInteger * 2.
	self writeFactOn: aStream.
	clause ifNil: [
			^ aStream
				  nextPutAll: ': ';
				  nextPutAll: self origin ].
	(aSet includes: self) ifTrue: [ ^ aStream nextPutAll: ': see above' ].
	aSet add: self.
	aStream
		cr;
		space: anInteger * 2 + 2;
		nextPutAll: 'by ';
		print: self rule.
	premises do: [ :each |
			aStream cr.
			each writeOn: aStream level: anInteger + 2 seen: aSet ].
	self conditions do: [ :each |
			aStream
				cr;
				space: anInteger * 2 + 4.
			each writeOn: aStream ]
]
