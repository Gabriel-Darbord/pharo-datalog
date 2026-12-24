"
I check a proof without the engine: I use neither its plans nor its steps nor its arithmetic.

	(DLProofChecker for: program) accepts: (reaches why: #( 'start' 'stop' ))

A fact without a rule must be a given one. For the others I put the values that the proof has in the rule of the program. The head must then be the fact, each atom of the body must be the fact of a premise, and the rest of the body must be true. No fact may need itself.

I know only what #DLRandomProgram writes: aggregates have one atom, and there are a few operators.
"
Class {
	#name : 'DLProofChecker',
	#superclass : 'Object',
	#instVars : [
		'program',
		'answers',
		'accepted',
		'open'
	],
	#category : 'Datalog-Tests-Random',
	#package : 'Datalog-Tests',
	#tag : 'Random'
}

{ #category : 'instance creation' }
DLProofChecker class >> for: aProgram [

	^ self new setProgram: aProgram
]

{ #category : 'checking' }
DLProofChecker >> accepts: aProof [

	(accepted includes: aProof) ifTrue: [ ^ true ].
	(open includes: aProof) ifTrue: [ ^ false ].
	open add: aProof.
	(aProof isGiven
		 ifTrue: [ self isGiven: aProof ]
		 ifFalse: [ (self followsFromPremises: aProof) and: [ aProof premises allSatisfy: [ :each | self accepts: each ] ] ]) ifFalse: [
		^ false ].
	open remove: aProof.
	accepted add: aProof.
	^ true
]

{ #category : 'evaluating' }
DLProofChecker >> apply: aString to: someValues [

	aString = 'cat' ifTrue: [ ^ someValues first , someValues second ].
	aString = 'substr' ifTrue: [ ^ someValues first first: (someValues third min: someValues first size) ].
	aString = '%' ifTrue: [ ^ someValues first rem: someValues second ].
	^ someValues first
		  perform:
			  (#( #( '+' #+ ) #( '-' #- ) #( '*' #* ) #( 'band' #bitAnd: ) #( 'bor' #bitOr: ) #( 'bxor' #bitXor: ) ) detect: [ :each |
				   each first = aString ]) second
		  with: someValues second
]

{ #category : 'evaluating' }
DLProofChecker >> compare: aValue by: anOperator with: anotherValue [

	anOperator = '=' ifTrue: [ ^ aValue = anotherValue ].
	anOperator = '!=' ifTrue: [ ^ aValue ~= anotherValue ].
	^ aValue perform: anOperator asSymbol with: anotherValue
]

{ #category : 'checking' }
DLProofChecker >> followsFromPremises: aProof [

	^ (program rules includes: aProof rule) and: [
			  aProof rule clauses anySatisfy: [ :clause |
					  clause head relationName = aProof relation name and: [
							  (self is: aProof fact fitFor: clause head arguments with: aProof values) and: [
								  clause literals allSatisfy: [ :each | self is: each trueIn: aProof ] ] ] ] ]
]

{ #category : 'private' }
DLProofChecker >> hasVariableTwice: anAtom [

	| names |
	names := anAtom arguments select: [ :each | each isVariable and: [ each isUnnamed not ] ] thenCollect: [ :each | each name ].
	^ names asSet size < names size
]

{ #category : 'checking' }
DLProofChecker >> is: aValue anInstanceOf: aTerm learning: values [
	"A record is looked at part after part."

	aTerm isUnnamed ifTrue: [ ^ true ].
	(aTerm isVariable and: [ (values includesKey: aTerm name) not ]) ifTrue: [
			values at: aTerm name put: aValue.
			^ true ].
	aTerm isRecord ifFalse: [ ^ (self valueOf: aTerm with: values) = aValue ].
	(aValue isNotNil and: [ aValue tag = aTerm tag ]) ifFalse: [ ^ false ].
	aTerm arguments
		with: aValue asArray
		do: [ :term :value | (self is: value anInstanceOf: term learning: values) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'evaluating' }
DLProofChecker >> is: aFact fitFor: someTerms with: values [
	"A name without a value is local to an aggregate: it takes the one of the fact, and has it for the other arguments too."

	| all |
	all := values copy.
	someTerms with: aFact do: [ :term :value | (self is: value anInstanceOf: term learning: all) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'checking' }
DLProofChecker >> is: aLiteral trueIn: aProof [

	aLiteral isAtom ifTrue: [
			^ aProof premises anySatisfy: [ :each |
				  each relation name = aLiteral relationName and: [ self is: each fact fitFor: aLiteral arguments with: aProof values ] ] ].
	aLiteral isNegation ifTrue: [
			^ (answers at: aLiteral atom relationName) noneSatisfy: [ :each |
				  self is: each fitFor: aLiteral atom arguments with: aProof values ] ].
	aLiteral right isRecord ifTrue: [ ^ self isRecordTrue: aLiteral with: aProof values copy ].
	^ self
		  compare: (self valueOf: aLiteral left with: aProof values)
		  by: aLiteral operator
		  with: (self valueOf: aLiteral right with: aProof values)
]

{ #category : 'checking' }
DLProofChecker >> isGiven: aProof [

	aProof relation givenDo: [ :each | each = aProof fact ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'checking' }
DLProofChecker >> isRecordTrue: aComparison with: values [

	^ (self is: (self valueOf: aComparison left with: values) anInstanceOf: aComparison right learning: values)
	  = (aComparison operator = '=')
]

{ #category : 'initialization' }
DLProofChecker >> setProgram: aProgram [

	program := aProgram.
	answers := (program relations collect: [ :each | each name -> each asArray asSet ]) asDictionary.
	accepted := IdentitySet new.
	open := IdentitySet new
]

{ #category : 'private' }
DLProofChecker >> solutionsOf: anAtom from: someFacts [
	"In an atom with the same variable twice, `_` only asks that there is a value, as in Souffle."

	^ someFacts
		  collect: [ :fact |
				  fact with: anAtom arguments collect: [ :value :term |
						  term isUnnamed
							  ifTrue: [ nil ]
							  ifFalse: [ value ] ] ]
		  as: Set
]

{ #category : 'evaluating' }
DLProofChecker >> valueOf: aTerm with: values [

	aTerm isConstant ifTrue: [ ^ aTerm value ].
	aTerm isVariable ifTrue: [ ^ values at: aTerm name ].
	aTerm isAggregate ifTrue: [ ^ self valueOfAggregate: aTerm with: values ].
	^ self apply: aTerm functor name to: (aTerm arguments collect: [ :each | self valueOf: each with: values ])
]

{ #category : 'evaluating' }
DLProofChecker >> valueOfAggregate: anAggregate with: values [
	"The variable whose values are summed or compared belongs to the aggregate, whatever is outside. An aggregate without solution has no value, but for `count` and `sum`."

	| atom inside facts found place |
	atom := (DLLiteral from: anAggregate body) ways first first.
	inside := values copy.
	anAggregate target ifNotNil: [ :target | inside removeKey: target name ifAbsent: [ ] ].
	facts := (answers at: atom relationName) select: [ :each | self is: each fitFor: atom arguments with: inside ].
	(self hasVariableTwice: atom) ifTrue: [ facts := self solutionsOf: atom from: facts ].
	anAggregate operator = #count ifTrue: [ ^ facts size ].
	place := atom arguments findFirst: [ :each | each isVariable and: [ each name = anAggregate target name ] ].
	found := facts collect: [ :each | each at: place ] as: Array.
	anAggregate operator = #sum ifTrue: [ ^ found sum: [ :each | each ] ifEmpty: [ 0 ] ].
	found ifEmpty: [ ^ nil ].
	^ anAggregate operator = #min
		  ifTrue: [ found min ]
		  ifFalse: [ found max ]
]
