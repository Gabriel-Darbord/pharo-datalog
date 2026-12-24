"
I rewrite the rules that a question needs, so that only the needed part of each relation is computed. This is known as magic sets.

For the question `reaches(""start"", x)` and the rule

	reaches(a, c) :- sends(a, b), reaches(b, c).

I make a relation `?reaches[1]` with the values of the first column that somebody asks for, and a relation `reaches[1]` with the facts for them:

	?reaches[1](""start"").
	?reaches[1](b) :- ?reaches[1](a), sends(a, b).
	reaches[1](a, c) :- ?reaches[1](a), sends(a, b), reaches[1](b, c).

I ask for the values of a column only when they are few: a constant, a value that is asked for, or what comes from them. Otherwise the program computes the relation, and keeps it for the next question.

A negation or an aggregate needs all the facts for its values before it begins. So its part of a relation is one of its own, for the constants that it names. With no constant, the program computes the relation.

A question can bring the constant. For `unreached(""start"", x)` and the rule

	unreached(a, b) :- method(a), method(b), !reaches(a, b).

I put ""start"" in the place of `a` first.
"
Class {
	#name : 'DLMagic',
	#superclass : 'Object',
	#instVars : [
		'query',
		'clauses',
		'goals',
		'waiting',
		'spaces',
		'worth',
		'narrowing',
		'bound'
	],
	#category : 'Datalog-Core-Planning',
	#package : 'Datalog-Core',
	#tag : 'Planning'
}

{ #category : 'instance creation' }
DLMagic class >> for: aQuery [

	^ self new setQuery: aQuery
]

{ #category : 'rewriting' }
DLMagic >> addGoal: aGoal [

	^ goals at: aGoal name ifAbsentPut: [
			  waiting add: aGoal.
			  query addPartOf: aGoal relation named: aGoal name.
			  aGoal columns ifNotEmpty: [ query addAskedOf: aGoal relation named: aGoal questionName columns: aGoal columns ].
			  aGoal ]
]

{ #category : 'rewriting' }
DLMagic >> ask: aQuestion before: someLiterals rule: aRule [
	"The values that the question needs come from the literals before it. Those that have nothing to do with it are left out."

	| needed used |
	needed := aQuestion variableNames asSet.
	used := OrderedCollection new.
	someLiterals reverseDo: [ :each |
			| names |
			names := DLPlanner namesUsedBy: each.
			(names anySatisfy: [ :name | needed includes: name ]) ifTrue: [
					needed addAll: names.
					used addFirst: each ] ].
	(used size = 1 and: [ used first isAtom and: [ self is: used first sameAs: aQuestion ] ]) ifTrue: [ ^ self ].
	clauses add: (DLClause rule: aRule head: aQuestion literals: used)
]

{ #category : 'rewriting' }
DLMagic >> columnsOf: anAtom in: aSet [

	^ (1 to: anAtom arity) select: [ :each | self is: (anAtom arguments at: each) in: aSet ]
]

{ #category : 'rewriting' }
DLMagic >> goalFor: aRelation columns: someColumns space: anInteger [

	^ self addGoal: (DLGoal of: aRelation columns: someColumns space: anInteger)
]

{ #category : 'rewriting' }
DLMagic >> goalFor: aRelation columns: someColumns terms: someConstants space: anIntegerOrNil [
	"The part for these constants alone. Without a space around it, it is for a negation or an aggregate, and what it asks for is apart from the rest too."

	| key number |
	key := {
		       anIntegerOrNil.
		       aRelation name.
		       someColumns.
		       (someConstants collect: [ :each | each value ]) }.
	number := spaces at: key ifAbsentPut: [ spaces size + 1 ].
	^ self addGoal: (DLGoal
			   of: aRelation
			   columns: someColumns
			   terms: someConstants
			   space: number
			   innerSpace: (anIntegerOrNil ifNil: [ spaces at: key , { #inner } ifAbsentPut: [ spaces size + 1 ] ]))
]

{ #category : 'testing' }
DLMagic >> hasFewFacts: aRelation [

	^ (aRelation isDerived not or: [ aRelation component isComputed ]) and: [
		  aRelation isListable and: [ aRelation cardinality <= 100 ] ]
]

{ #category : 'testing' }
DLMagic >> is: aLiteral fewFor: aSet [
	"Does the literal give few values to its variables, when those in the set have few? A value that is computed from others does not count: asking for it could make new values without end. The values in a record do: there are only so many."

	aLiteral isAtom ifTrue: [
			^ (aLiteral arguments anySatisfy: [ :each | self is: each in: aSet ]) or: [
				  self hasFewFacts: (query relationNamed: aLiteral relationName) ] ].
	aLiteral isEquality ifFalse: [ ^ false ].
	aLiteral right isRecord ifTrue: [ ^ self is: aLiteral left in: aSet ].
	^ aLiteral right isComputedAlone not and: [
			  {
				  aLiteral left.
				  aLiteral right } anySatisfy: [ :side | side variableNames isEmpty or: [ side isVariable and: [ aSet includes: side name ] ] ] ]
]

{ #category : 'testing' }
DLMagic >> is: aTerm in: aSet [

	^ aTerm isConstant or: [ aTerm isVariable and: [ aSet includes: aTerm name ] ]
]

{ #category : 'testing' }
DLMagic >> is: aClause narrowedBy: aTerm [

	aTerm isVariable ifFalse: [ ^ false ].
	aClause literals do: [ :literal |
			literal nodesDo: [ :each |
					each isAtom ifTrue: [
							| relation |
							relation := query relationNamed: each relationName.
							(self isOpen: relation) ifTrue: [
									each arguments withIndexDo: [ :argument :index |
											((argument isVariable and: [ argument name = aTerm name ]) and: [
												 literal isAtom not or: [ self isNarrowing: relation at: index ] ]) ifTrue: [ ^ true ] ] ] ] ] ].
	^ false
]

{ #category : 'testing' }
DLMagic >> is: anAtom sameAs: anotherAtom [
	"A question that asks for itself says nothing."

	^ anAtom relationName = anotherAtom relationName and: [
			  (1 to: anAtom arity) allSatisfy: [ :each |
					  | one other |
					  one := anAtom arguments at: each.
					  other := anotherAtom arguments at: each.
					  one isVariable and: [ other isVariable and: [ one name = other name ] ] ] ]
]

{ #category : 'testing' }
DLMagic >> isNarrow: aClause [
	"Does it name a value for a relation that rules compute, or does one that it reads?"

	aClause literals do: [ :literal |
			literal nodesDo: [ :each |
					each isAtom ifTrue: [
							| relation |
							relation := query relationNamed: each relationName.
							((self isOpen: relation) and: [
								 (each arguments anySatisfy: [ :argument | argument isConstant ]) or: [
									 literal isAtom and: [ self isWorthACopy: relation ] ] ]) ifTrue: [ ^ true ] ] ] ].
	^ false
]

{ #category : 'testing' }
DLMagic >> isNarrowing: aRelation at: aColumn [
	"Does a constant in the column give one to a negation or an aggregate?"

	| key |
	key := aRelation -> aColumn.
	^ narrowing at: key ifAbsent: [
			  narrowing at: key put: false.
			  narrowing at: key put: (aRelation component clauses anySatisfy: [ :each |
					   each head relationName = aRelation name and: [ self is: each narrowedBy: (each head arguments at: aColumn) ] ]) ]
]

{ #category : 'testing' }
DLMagic >> isOpen: aRelation [
	"Is it worth looking at the rules? Not when the facts are there already. A counter or a limit of size gives other facts to a part than to the whole."

	^ aRelation isDerived and: [
			  aRelation component isComputed not and: [
				  aRelation sizeLimit isNil and: [ (aRelation component clauses anySatisfy: [ :each | each hasCounter ]) not ] ] ]
]

{ #category : 'testing' }
DLMagic >> isWorthACopy: aRelation [
	"All its facts are needed, but maybe its rules name a value, and need only a part of something else. The copy is lost with the question, so it must bring something."

	^ worth
		  at: aRelation
		  ifAbsentPut: [
		  aRelation component isRecursive not and: [ aRelation component clauses anySatisfy: [ :each | self isNarrow: each ] ] ]
]

{ #category : 'rewriting' }
DLMagic >> narrow: aLiteral known: aSet before: someLiterals rule: aRule space: anInteger [
	"Answer the literal with the needed parts in the place of whole relations."

	aLiteral isAtom ifTrue: [
			^ self
				  narrowAtom: aLiteral
				  known: aSet
				  before: someLiterals
				  rule: aRule
				  space: anInteger ].
	(aLiteral isNegation or: [ aLiteral isEquality and: [ aLiteral right isAggregate ] ]) ifFalse: [ ^ aLiteral ].
	^ aLiteral transform: [ :each |
			  each isAtom
				  ifTrue: [ self narrowWholeAtom: each rule: aRule ]
				  ifFalse: [ each ] ]
]

{ #category : 'rewriting' }
DLMagic >> narrowAtom: anAtom known: aSet before: someLiterals rule: aRule space: anInteger [

	| relation columns terms goal |
	relation := query relationNamed: anAtom relationName.
	(self isOpen: relation) ifFalse: [ ^ anAtom ].
	columns := self columnsOf: anAtom in: (relation waitsForAQuestion
			            ifTrue: [ bound ]
			            ifFalse: [ aSet ]).
	(columns isEmpty and: [ (self isWorthACopy: relation) not ]) ifTrue: [ ^ anAtom ].
	terms := columns collect: [ :each | anAtom arguments at: each ].
	goal := ((terms allSatisfy: [ :each | each isConstant ]) and: [
		         columns anySatisfy: [ :each | self isNarrowing: relation at: each ] ])
		        ifTrue: [
				        self
					        goalFor: relation
					        columns: columns
					        terms: terms
					        space: anInteger ]
		        ifFalse: [ self goalFor: relation columns: columns space: anInteger ].
	(goal questionFrom: anAtom arguments) ifNotNil: [ :question | self ask: question before: someLiterals rule: aRule ].
	^ anAtom renamed: goal name
]

{ #category : 'rewriting' }
DLMagic >> narrowWholeAtom: anAtom rule: aRule [
	"The atom is denied, or in an aggregate. Its part of the relation depends only on its constants, so nothing that waits for the answer can add to it."

	| relation columns goal |
	relation := query relationNamed: anAtom relationName.
	(self isOpen: relation) ifFalse: [ ^ anAtom ].
	columns := (1 to: anAtom arity) select: [ :each | (anAtom arguments at: each) isConstant ].
	columns ifEmpty: [ ^ anAtom ].
	goal := self
		        goalFor: relation
		        columns: columns
		        terms: (columns collect: [ :each | anAtom arguments at: each ])
		        space: nil.
	self ask: (goal questionFrom: anAtom arguments) before: #(  ) rule: aRule.
	^ anAtom renamed: goal name
]

{ #category : 'rewriting' }
DLMagic >> open: aGoal [
	"Every clause of the relation takes part, and the given facts."

	aGoal clauses do: [ :each |
			self
				rewrite: each
				head: (each head renamed: aGoal name)
				question: (aGoal questionFrom: each head arguments)
				space: aGoal innerSpace ].
	aGoal relation given isEmpty ifFalse: [ self openGivenOf: aGoal ]
]

{ #category : 'rewriting' }
DLMagic >> openGivenOf: aGoal [

	| variables body |
	variables := (1 to: aGoal relation arity) collect: [ :each | DLVariable named: ('%' , each printString) asSymbol ].
	query addGivenOf: aGoal relation named: aGoal givenName.
	body := { (DLAtom relation: aGoal givenName arguments: variables) }.
	(aGoal questionFrom: variables) ifNotNil: [ :question | body := { question } , body ].
	clauses addAll: ((DLAtom relation: aGoal name arguments: variables) if: body) clauses
]

{ #category : 'rewriting' }
DLMagic >> rewrite: someClauses [
	"Answer the clauses for the question, with those of all the parts that they need."

	someClauses do: [ :each |
			self
				rewrite: each
				head: each head
				question: nil
				space: 0 ].
	[ waiting isEmpty ] whileFalse: [ self open: waiting removeFirst ].
	^ clauses
]

{ #category : 'rewriting' }
DLMagic >> rewrite: aClause head: anAtom question: aQuestionOrNil space: anInteger [
	"Go through the literals in the order of the planner. What is known so far, and few, says which part of the next relation is needed."

	| literals known before |
	literals := aClause literals copy.
	known := Set new.
	bound := Set new.
	before := OrderedCollection new.
	aQuestionOrNil ifNotNil: [
			bound addAll: aQuestionOrNil variableNames.
			known addAll: aQuestionOrNil variableNames.
			before add: aQuestionOrNil ].
	((DLPlanner on: query) orderOf: literals known: known) do: [ :index |
			| literal |
			literal := literals at: index.
			literals at: index put: (self
					 narrow: literal
					 known: known
					 before: before
					 rule: aClause rule
					 space: anInteger).
			before add: (literals at: index).
			bound addAll: literal outerVariableNames.
			(self is: literal fewFor: known) ifTrue: [ known addAll: literal outerVariableNames ] ].
	clauses add: (aClause head: anAtom literals: (aQuestionOrNil ifNil: [ literals ] ifNotNil: [ { aQuestionOrNil } , literals ]))
]

{ #category : 'initialization' }
DLMagic >> setQuery: aQuery [

	query := aQuery.
	clauses := OrderedCollection new.
	goals := Dictionary new.
	waiting := OrderedCollection new.
	spaces := OrderedDictionary new.
	worth := IdentityDictionary new.
	narrowing := Dictionary new
]
