"
I test the questions to a program, and that only what they need is computed.
"
Class {
	#name : 'DLQueryTest',
	#superclass : 'DLTestCase',
	#category : 'Datalog-Tests-Questions',
	#package : 'Datalog-Tests',
	#tag : 'Questions'
}

{ #category : 'random programs' }
DLQueryTest >> check: aName with: aFact at: someColumns in: someFacts [

	| others arguments expected found |
	others := (1 to: aFact size) copyWithoutAll: someColumns.
	arguments := (1 to: aFact size) collect: [ :each |
			             (someColumns includes: each)
				             ifTrue: [ aFact at: each ]
				             ifFalse: [ DLVariable named: ('x' , each printString) asSymbol ] ].
	expected := someFacts
		            select: [ :fact | someColumns allSatisfy: [ :each | (fact at: each) = (aFact at: each) ] ]
		            thenCollect: [ :fact | others collect: [ :each | fact at: each ] ].
	found := (DLQuery
		          to: program
		          literal: (program relationNamed: aName) @ arguments
		          names: (others collect: [ :each | ('x' , each printString) asSymbol ])) answers.
	self assertCollection: found hasSameElements: expected
]

{ #category : 'random programs' }
DLQueryTest >> checkQuestionsOf: aRandomProgram [
	"Name the values of a fact, or of no fact, in some of the columns. The answers are the facts with these values, whatever part was computed."

	| random whole text |
	random := Random seed: aRandomProgram seed.
	text := aRandomProgram text.
	whole := DLProgram fromString: text.
	aRandomProgram derivedNames do: [ :name |
			| relation facts |
			relation := whole relationNamed: name.
			facts := relation asArray.
			(facts ifEmpty: [ self factFor: relation ] ifNotEmpty: [ facts atRandom: random ]) ifNotNil: [ :sample |
					program := DLProgram fromString: text.
					1 to: 1 << sample size - 1 do: [ :bits |
							self
								check: name
								with: sample
								at: ((1 to: sample size) select: [ :each | bits anyMask: 1 << (each - 1) ])
								in: facts ] ] ]
]

{ #category : 'accessing' }
DLQueryTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'random programs' }
DLQueryTest >> factFor: aRelation [
	"Answer a fact with the types of the columns, or nil when there are records."

	^ (#( number symbol ) includesAll: aRelation kinds) ifTrue: [
			  aRelation kinds collect: [ :each |
					  each = #number
						  ifTrue: [ 1 ]
						  ifFalse: [ 'a' ] ] ]
]

{ #category : 'tests' }
DLQueryTest >> reaches [

	^ program relationNamed: 'reaches'
]

{ #category : 'running' }
DLQueryTest >> setUp [

	super setUp.
	program addString: '
.decl sends(from: symbol, to: symbol)
.decl reaches(from: symbol, to: symbol)
.decl method(m: symbol)
.decl unreached(m: symbol)
sends("start", "run"). sends("run", "stop"). sends("x", "y"). sends("y", "x").
method(m) :- sends(m, _).
method(m) :- sends(_, m).
reaches(a, b) :- sends(a, b).
reaches(a, c) :- sends(a, b), reaches(b, c).
unreached(m) :- method(m), !reaches("start", m).
'
]

{ #category : 'tests' }
DLQueryTest >> testChangeAfterAQuestion [

	self assert: (program ask: 'reaches("start", x)') size equals: 2.
	(program relationNamed: 'sends') add: #( 'stop' 'x' ).
	self assert: (program ask: 'reaches("start", x)') size equals: 4.
	self assert: (program relationNamed: 'unreached') asArray equals: #( #( 'start' ) ).
	(program relationNamed: 'sends') remove: #( 'stop' 'x' ).
	self assert: (program ask: 'reaches("start", x)') size equals: 2
]

{ #category : 'tests' }
DLQueryTest >> testComputedRelation [

	| parent above |
	program relation: 'class' of: Collection withAllSubclasses columns: { (#class -> #yourself) }.
	parent := program computedRelation: 'parent' columns: #( class parent ).
	parent from: #( class ) by: [ :class | class superclass ifNil: [ #(  ) ] ifNotNil: [ :found | { found } ] ].
	above := program relation: 'above' columns: #( class parent ).
	program rule: [ :a :b |
			above @ {
				a.
				b } if: {
					((program relationNamed: 'class') @ { a }).
					(parent @ {
						 a.
						 b }) } ].
	program rule: [ :a :b :c |
			above @ {
				a.
				c } if: {
					(above @ {
						 a.
						 b }).
					(parent @ {
						 b.
						 c }) } ].
	self
		assertCollection: (program ask: [ :x |
					 above @ {
						 OrderedCollection.
						 x } ])
		hasSameElements: OrderedCollection allSuperclasses.
	self deny: above component isComputed
]

{ #category : 'tests' }
DLQueryTest >> testComputedRelationIsUsedAsItIs [

	self reaches size.
	self deny: ((program explain: 'reaches("start", x)') includesSubstring: 'reaches[')
]

{ #category : 'tests' }
DLQueryTest >> testConstantOfAnAggregate [

	program addString: '.decl size(a: symbol, n: number) size(a, n) :- method(a), n = count : { reaches(a, _) }.'.
	self assert: (program ask: 'size("start", n)') asArray equals: #( 2 ).
	self assertCollection: (program ask: 'size(m, 2)') hasSameElements: #( 'start' 'x' 'y' ).
	self assert: (program holds: 'size("stop", 0)')
]

{ #category : 'tests' }
DLQueryTest >> testErrorsInAQuestion [

	self should: [ program ask: 'reaches("start", x), nothing(x)' ] report: #( undefinedRelation ).
	self should: [ program ask: 'reaches("start")' ] raise: DLError.
	self
		should: [
				program ask: [ :x :y |
						self reaches @ {
							'start'.
							x } ] ]
		report: #( ungrounded ).
	self should: [ program ask: 'reaches(1, x)' ] report: #( type ).
	self should: [ program ask: 'reaches("start", x) x' ] report: #( syntax ).
	self assert: (program ask: 'reaches("start", x)') size equals: 2
]

{ #category : 'tests' }
DLQueryTest >> testExplain [

	self assert: program explain withUnixLineEndings equals: 'method(m:symbol)
	method(m) :- sends(m, _).
		read sends(m, _)
	method(m) :- sends(_, m).
		read sends(_, m)

reaches(from:symbol, to:symbol): round after round, until nothing is new
	reaches(a, b) :- sends(a, b).
		read sends(a, b)
	reaches(a, c) :- sends(a, b), reaches(b, c).
		with the news of reaches(b, c):
		look up by column 2: sends(a, b)

unreached(m:symbol)
	unreached(m) :- method(m), !reaches("start", m).
		read method(m)
		check !reaches("start", m)
' withUnixLineEndings
]

{ #category : 'tests' }
DLQueryTest >> testExplainQuestion [

	| text |
	text := program explain: 'reaches("start", x)'.
	self assert: (text includesSubstring: '?reaches[1]("start").').
	self assert: (text includesSubstring: 'reaches[1](a, c) :- ?reaches[1](a), sends(a, b), reaches[1](b, c).')
]

{ #category : 'tests' }
DLQueryTest >> testGivenFactsOfADerivedRelation [

	self reaches add: #( 'stop' 'end' ).
	self assertCollection: (program ask: 'reaches("start", x)') hasSameElements: #( 'run' 'stop' 'end' ).
	self deny: self reaches component isComputed
]

{ #category : 'tests' }
DLQueryTest >> testHolds [

	self assert: (program holds: 'reaches("start", _)').
	self deny: (program holds: 'reaches("stop", _)').
	self assert: (program holds: [ self reaches @ { 'start'. 'stop' } ])
]

{ #category : 'tests' }
DLQueryTest >> testInlineRelation [

	| text |
	text := program copyWithoutAnswers
		        addString: '
.decl different(a: symbol, b: symbol) inline
different(a, b) :- a != b.
';
		        yourself.
	self assertCollection: (text ask: 'reaches(x, y), different(x, y), x = "x"') hasSameElements: #( #( 'x' 'y' ) )
]

{ #category : 'tests' }
DLQueryTest >> testNegationOfANamedValueNeedsAPart [

	self assertCollection: (program ask: 'unreached(m)') hasSameElements: #( 'start' 'x' 'y' ).
	self deny: self reaches component isComputed
]

{ #category : 'tests' }
DLQueryTest >> testNoVariable [

	self should: [ program ask: 'reaches("start", "stop")' ] raise: DLError
]

{ #category : 'tests' }
DLQueryTest >> testOneVariable [

	self
		assertCollection: (program ask: [ :x |
					 self reaches @ {
						 'start'.
						 x } ])
		hasSameElements: #( 'run' 'stop' ).
	self
		assertCollection: (program ask: [ :x |
					 self reaches @ {
						 x.
						 'stop' } ])
		hasSameElements: #( 'start' 'run' )
]

{ #category : 'tests' }
DLQueryTest >> testOnlyTheNeededPartIsComputed [

	program ask: 'reaches("start", x)'.
	self deny: self reaches component isComputed
]

{ #category : 'tests' }
DLQueryTest >> testQuestionGivesTheConstantOfANegation [
	"Only what is reached from `start` is computed, though no rule names it."

	| plan |
	program addString: '.decl far(a: symbol, b: symbol) far(a, b) :- method(a), method(b), !reaches(a, b).'.
	self assertCollection: (program ask: 'far("start", x)') hasSameElements: #( 'start' 'x' 'y' ).
	plan := program explain: 'far("start", x)'.
	self assert: (plan includesSubstring: '!reaches[1]').
	self deny: (program relationNamed: 'reaches') component isComputed
]

{ #category : 'tests' }
DLQueryTest >> testQuestionWithoutAValueComputesTheRelation [

	self assert: (program ask: 'reaches(x, y)') size equals: 7.
	self assert: self reaches component isComputed
]

{ #category : 'random programs' }
DLQueryTest >> testRandomPrograms [

	1 to: 200 do: [ :each | self checkQuestionsOf: (DLRandomProgram seed: each) ]
]

{ #category : 'tests' }
DLQueryTest >> testRandomRichPrograms [
	"With records, sum types, components, and rules with `<=`."

	1 to: 300 do: [ :each | self checkQuestionsOf: (DLRandomRichProgram seed: each) ]
]

{ #category : 'tests' }
DLQueryTest >> testSeveralVariables [

	self
		assertCollection: (program ask: [ :x :y |
					 {
						 (self reaches @ {
							  x.
							  y }).
						 (y is: 'x') } ])
		hasSameElements: #( #( 'x' 'x' ) #( 'y' 'x' ) )
]

{ #category : 'tests' }
DLQueryTest >> testText [

	self assertCollection: (program ask: 'reaches("start", x)') hasSameElements: #( 'run' 'stop' ).
	self
		assertCollection: (program ask: 'reaches(a, b), reaches(b, a).')
		hasSameElements: #( #( 'x' 'y' ) #( 'y' 'x' ) #( 'x' 'x' ) #( 'y' 'y' ) ).
	self assertCollection: (program ask: 'n = count : { reaches("start", _) }') hasSameElements: #( 2 )
]
