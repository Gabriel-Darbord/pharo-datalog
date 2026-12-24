"
I find a proof for the facts of a program.

A fact that came in a round of the evaluation was made from facts of the rounds before it. So I look only at these for the relations that need each other, and my search ends.

A fact that several others use has one proof, which they share.
"
Class {
	#name : 'DLProver',
	#superclass : 'Object',
	#instVars : [
		'program',
		'proofs',
		'derivations'
	],
	#category : 'Datalog-Core-Proofs',
	#package : 'Datalog-Core',
	#tag : 'Proofs'
}

{ #category : 'instance creation' }
DLProver class >> for: aProgram [
	"The answers of the program must be up to date."

	^ self new setProgram: aProgram
]

{ #category : 'testing' }
DLProver >> needsNoRule: aTuple in: aRelation [

	^ aRelation isDerived not or: [ aRelation isDelta or: [ aRelation given includes: aTuple ] ]
]

{ #category : 'proving' }
DLProver >> proofOf: aTuple in: aRelation [
	"Two parts of a relation share the proofs of their facts."

	^ (proofs at: aRelation whole name ifAbsentPut: [ Dictionary new ]) at: aTuple ifAbsent: [
			  | proof |
			  proof := self prove: aTuple in: aRelation.
			  (proofs at: aRelation whole name) at: aTuple put: proof ]
]

{ #category : 'proving' }
DLProver >> proofOf: aTuple in: aRelation by: aClause with: aDictionary [

	| literals names values premises |
	literals := aClause literals reject: [ :each | each isAtom and: [ (program relationNamed: each relationName) isAskedValues ] ].
	names := aClause outerVariableNames.
	values := aClause known copy.
	aDictionary associationsDo: [ :each | (names includes: each key) ifTrue: [ values add: each ] ].
	premises := literals select: [ :each | each isAtom ] thenCollect: [ :each |
			            self
				            proofOf: (each arguments collect: [ :argument |
							             argument isConstant
								             ifTrue: [ argument value ]
								             ifFalse: [ aDictionary at: argument name ] ])
				            in: (program relationNamed: each relationName) ].
	^ DLProof
		  of: aTuple
		  in: aRelation whole
		  by: (self withWholeRelations: (aClause head: aClause head literals: literals))
		  values: values
		  premises: premises
]

{ #category : 'proving' }
DLProver >> prove: aTuple in: aRelation [
	"A counter of rounds has the number of the round that made the fact."

	| history round clauses number |
	(self needsNoRule: aTuple in: aRelation whole) ifTrue: [ ^ DLProof of: aTuple in: aRelation whole ].
	history := aRelation history.
	round := history roundOf: (history positionOf: aTuple).
	clauses := aRelation component clauses select: [ :each | each head relationName = aRelation name ].
	clauses do: [ :clause |
			| derivation |
			derivation := derivations at: clause ifAbsentPut: [ DLDerivation of: clause in: program ].
			number := program round number.
			program round number: round - 1.
			([ derivation valuesFor: aTuple before: round ] ensure: [ program round number: number ]) ifNotNil: [ :values |
					^ self
						  proofOf: aTuple
						  in: aRelation
						  by: derivation clause
						  with: values ] ].
	DLError signal: 'No rule gives ' , aTuple printString , ' again. A block or a counter may have given something else this time'
]

{ #category : 'initialization' }
DLProver >> setProgram: aProgram [

	program := aProgram.
	proofs := Dictionary new.
	derivations := IdentityDictionary new
]

{ #category : 'private' }
DLProver >> withWholeRelations: aClause [
	"A question gave the parts of the relations names of their own."

	^ aClause transform: [ :each |
			  each isAtom
				  ifTrue: [ each renamed: (program relationNamed: each relationName) whole name ]
				  ifFalse: [ each ] ]
]
