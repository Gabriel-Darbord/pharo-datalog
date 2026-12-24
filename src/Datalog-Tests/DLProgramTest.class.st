"
I test what follows from facts and rules: recursion, layers, aggregates, computed values, and the limit on the growth.
"
Class {
	#name : 'DLProgramTest',
	#superclass : 'DLTestCase',
	#category : 'Datalog-Tests-Core',
	#package : 'Datalog-Tests',
	#tag : 'Core'
}

{ #category : 'helpers' }
DLProgramTest >> edges: someFacts [

	| edge path |
	edge := program relation: 'edge' columns: #( from to ).
	path := program relation: 'path' columns: #( from to ).
	program rule: [ :a :b |
			path @ {
				a.
				b } if: edge @ {
					a.
					b } ].
	program rule: [ :a :b :c |
			path @ {
				a.
				c } if: {
					(path @ {
						 a.
						 b }).
					(edge @ {
						 b.
						 c }) } ].
	edge addAll: someFacts
]

{ #category : 'tests - aggregates' }
DLProgramTest >> sales [

	| sale |
	sale := program relation: 'sale' columns: #( shop item price ).
	sale addAll: #( #( a apple 2 ) #( a pear 3 ) #( b apple 2 ) #( b fig 2 ) ).
	program relation: 'shop' columns: #( s ).
	program rule: [ :s |
			(program relationNamed: 'shop') @ { s } if: sale @ {
					s.
					DLTerm any.
					DLTerm any } ].
	^ sale
]

{ #category : 'tests' }
DLProgramTest >> should: aText stopIn: aRule [
	"The fact is an object that understands none of the operations."

	| error |
	program := DLProgram fromString: '.decl given(x) ' , aText.
	(program relationNamed: 'given') add: { Object new }.
	error := [
		         program compute.
		         nil ]
		         on: Error
		         do: [ :signalled | signalled ].
	self assert: error class equals: DLEvaluationError.
	self assert: error rule printString equals: aRule
]

{ #category : 'tests - aggregates' }
DLProgramTest >> testAggregateForEachGroup [

	| sale |
	sale := self sales.
	program relation: 'total' columns: #( shop sum ).
	program rule: [ :s :t :i :p |
			(program relationNamed: 'total') @ {
				s.
				t } if: {
					((program relationNamed: 'shop') @ { s }).
					(t is: (DLAggregate sum: p over: { (sale @ {
								   s.
								   i.
								   p }) })) } ].
	self assert: 'total' gives: #( #( a 5 ) #( b 4 ) )
]

{ #category : 'tests - aggregates' }
DLProgramTest >> testAggregateOfNothing [

	| sale |
	sale := self sales.
	program relation: 'result' columns: #( n ).
	program relation: 'least' columns: #( n ).
	program rule: [ :p |
			(program relationNamed: 'result') @ { (DLAggregate sum: p over: { (sale @ {
					  #c.
					  DLTerm any.
					  p }) }) } if: #(  ) ].
	program rule: [ :p |
			(program relationNamed: 'least') @ { (DLAggregate min: p over: { (sale @ {
					  #c.
					  DLTerm any.
					  p }) }) } if: #(  ) ].
	self assert: 'result' gives: #( #( 0 ) ).
	self assert: 'least' gives: #(  )
]

{ #category : 'tests - aggregates' }
DLProgramTest >> testAggregates [

	| sale |
	sale := self sales.
	program relation: 'result' columns: #( count sum min max mean ).
	program rule: [ :i :p |
			(program relationNamed: 'result') @ {
				(DLAggregate count: { (sale @ {
						  DLTerm any.
						  i.
						  p }) }).
				(DLAggregate sum: p over: { (sale @ {
						  DLTerm any.
						  i.
						  p }) }).
				(DLAggregate min: p over: { (sale @ {
						  DLTerm any.
						  i.
						  p }) }).
				(DLAggregate max: p over: { (sale @ {
						  DLTerm any.
						  i.
						  p }) }).
				(DLAggregate mean: p over: { (sale @ {
						  DLTerm any.
						  i.
						  p }) }) } if: #(  ) ].
	self assert: 'result' gives: #( #( 4 9 2 3 2.25 ) )
]

{ #category : 'tests - rules' }
DLProgramTest >> testAnyObjectIsAValue [

	| kind |
	kind := program relation: 'kind' columns: #( object class ).
	kind addAll: {
			{
				3.
				SmallInteger }.
			{
				Object new.
				Object }.
			{
				nil.
				UndefinedObject } }.
	program relation: 'found' columns: #( object ).
	program rule: [ :a |
			(program relationNamed: 'found') @ { a } if: kind @ {
					a.
					UndefinedObject } ].
	self assert: 'found' gives: #( #( nil ) )
]

{ #category : 'tests - values' }
DLProgramTest >> testBlocks [

	| word result |
	word := program relation: 'word' columns: #( w ).
	word addAll: #( #( 'abc' ) #( 'de' ) #( 'xyz' ) ).
	result := program relation: 'result' columns: #( w ).
	program rule: [ :w :r |
			result @ { r } if: {
					(word @ { w }).
					(w satisfies: [ :each | each size > 2 ]).
					(r is: (w apply: [ :each | each reversed ])) } ].
	self assert: 'result' gives: #( #( 'cba' ) #( 'zyx' ) )
]

{ #category : 'tests - values' }
DLProgramTest >> testComputedValues [

	| number result |
	number := program relation: 'number' columns: #( n ).
	number addAll: #( #( 1 ) #( 2 ) #( 7 ) ).
	result := program relation: 'result' columns: #( n twice half label ).
	program rule: [ :n |
			result @ {
				n.
				(n * 2).
				(n / 2).
				(n toText , '!') } if: {
					(number @ { n }).
					(n > 1) } ].
	self assert: 'result' gives: #( #( 2 4 1 '2!' ) #( 7 14 3 '7!' ) )
]

{ #category : 'tests - values' }
DLProgramTest >> testDivisionByZeroNamesTheRule [

	| result |
	result := program relation: 'result' columns: #( n ).
	program rule: [ :n | result @ { n } if: (n is: (DLTerm from: 1) / 0) ].
	[
		result size.
		self fail ]
		on: DLEvaluationError
		do: [ :error |
				self assert: error rule identicalTo: program rules first.
				self assert: error messageText equals: 'Division by zero, in the rule result(n) :- n = 1 / 0.' ]
]

{ #category : 'tests' }
DLProgramTest >> testErrorOfABlockNamesTheRule [

	| number result |
	number := program relation: 'number' columns: #( n ).
	number add: #( 0 ).
	result := program relation: 'result' columns: #( n ).
	program rule: [ :n | result @ { (n apply: [ :each | 1 / each ]) } if: number @ { n } ].
	[
		result size.
		self fail ]
		on: DLEvaluationError
		do: [ :error |
				self assert: error rule identicalTo: program rules first.
				self assert: error cause class equals: ZeroDivide ]
]

{ #category : 'tests' }
DLProgramTest >> testErrorOfAnObjectNamesTheRule [
	"In a column without a type, any object can be where an operation needs a number."

	#( 'x + 1' 'x * 2' '-x' 'x band 1' 'max(x, 1)' 'to_number(x)' 'strlen(x)' ) do: [ :term |
		self should: '.decl result(n) result(' , term , ') :- given(x).' stopIn: 'result(' , term , ') :- given(x).' ].
	#( 'x < 1' 'match("a", x)' '0 = sum y : { given(y) }' ) do: [ :condition |
		self should: '.decl result(n) result(x) :- given(x), ' , condition , '.' stopIn: 'result(x) :- given(x), ' , condition , '.' ]
]

{ #category : 'tests - facts' }
DLProgramTest >> testFactIsACopy [

	| edge fact |
	edge := program relation: 'edge' columns: #( from to ).
	fact := Array with: 1 with: 2.
	edge add: fact.
	fact at: 1 put: 3.
	self assert: 'edge' gives: #( #( 1 2 ) )
]

{ #category : 'tests - facts' }
DLProgramTest >> testFactWithAWrongSizeIsRefused [

	| edge |
	edge := program relation: 'edge' columns: #( from to ).
	self should: [ edge add: #( 1 ) ] raise: DLError.
	self should: [ edge add: 'ab' ] raise: DLError
]

{ #category : 'tests - rules' }
DLProgramTest >> testFactWrittenAsRule [

	| edge |
	edge := program relation: 'edge' columns: #( from to ).
	program rule: [ edge @ { 1. 2 } ].
	self assert: 'edge' gives: #( #( 1 2 ) )
]

{ #category : 'tests - rules' }
DLProgramTest >> testFactsOnly [

	(program relation: 'edge' columns: #( from to )) addAll: #( #( 1 2 ) #( 1 2 ) #( 2 3 ) ).
	self assert: 'edge' gives: #( #( 1 2 ) #( 2 3 ) )
]

{ #category : 'tests' }
DLProgramTest >> testGrowthCountsOnlyTheRulesThatMayNotEnd [
	"The paths are many more than the limit, and end. The numbers beside them stay below it."

	program growthLimit: 100.
	program addString: '.decl next(a: number, b: number)
.decl path(a: number, b: number)
next(a, a + 1) :- a = range(0, 50).
path(a, b) :- next(a, b).
path(a, c) :- path(a, b), next(b, c).
path(a, b * 3) :- path(a, b), b < 3.'.
	self assert: (program relationNamed: 'path') size > 1000
]

{ #category : 'tests - values' }
DLProgramTest >> testGrowthHasALimit [

	| number |
	number := program relation: 'number' columns: #( n ).
	number add: #( 1 ).
	program rule: [ :n | number @ { (n + 1) } if: number @ { n } ].
	program growthLimit: 100.
	[
		number size.
		self fail ]
		on: DLGrowthError
		do: [ :error | self assert: error rules asArray equals: { program rules first } ]
]

{ #category : 'tests - values' }
DLProgramTest >> testGrowthOfRulesThatTakeTurns [
	"In each second round, only the rule that makes no value gives a fact. The error still names the other one."

	program addString: '.decl even(n) .decl odd(n)
even(0).
odd(n + 1) :- even(n).
even(n) :- odd(n).'.
	#( 100 101 ) do: [ :limit |
			| limited |
			limited := program copyWithoutAnswers.
			limited growthLimit: limit.
			[
				limited compute.
				self fail ]
				on: DLGrowthError
				do: [ :error | self assert: error rules asArray equals: { program rules first } ] ]
]

{ #category : 'tests - values' }
DLProgramTest >> testGrowthThatEnds [

	| number |
	number := program relation: 'number' columns: #( n ).
	number add: #( 1 ).
	program rule: [ :n |
			number @ { (n + 1) } if: {
					(number @ { n }).
					(n < 50) } ].
	self assert: number size equals: 50
]

{ #category : 'tests' }
DLProgramTest >> testGrowthThatEndsHasNoLimit [
	"Each of these rules computes a value from its own facts, and cannot do so without end."

	#( 'n(x + 1) :- n(x), x < 500.' 'n(y) :- n(x), y = x + 2, 500 >= y.' 'n(x - 3) :- n(x), x > -500.' 'n(x + 1) :- n(x), top(t), x < t * 5.'
	   'n((x + 1) % 300) :- n(x).' 'n(t + y) :- n(x), top(t), y = range(0, 300), x >= 0.'
	   'n(max(x, t)) :- n(x), top(t). n(x + 1) :- n(x), x <= 400.' ) do: [ :rules |
			program := DLProgram new.
			program growthLimit: 100.
			program addString: '.decl n(x: number) .decl top(x: number) n(0). top(100). ' , rules.
			self assert: (program relationNamed: 'n') size > 100 ]
]

{ #category : 'tests' }
DLProgramTest >> testGrowthThatMayNotEndHasALimit [

	#( 'n(x + 1) :- n(x).' 'n(x + 1) :- n(x), x > -5.' 'n(x + 1) :- n(x), x != 500.' 'n(x + 1) :- n(x), x < 50. n(x - 1) :- n(x), x > -80.'
	   'n(x + 1) :- n(x), n(y), x <= y.' 'n(x * 2 + 1) :- n(x).' 'n(x + t) :- n(x), top(t), x < 90000.' ) do: [ :rules |
			program := DLProgram new.
			program growthLimit: 100.
			program addString: '.decl n(x: number) .decl top(x: number) n(0). top(100). ' , rules.
			self
				should: [ program compute ]
				raise: DLGrowthError
				whoseDescriptionIncludes: 'growthLimit:'
				description: rules ]
]

{ #category : 'tests - values' }
DLProgramTest >> testIntegersHaveNoLimitUnlessAsked [

	| number |
	number := program relation: 'number' columns: #( n ).
	program rule: [ :n | number @ { ((DLTerm from: 2147483647) + 1) } ].
	self assert: 'number' gives: #( #( 2147483648 ) ).
	program wordSize: 32.
	self assert: 'number' gives: #( #( -2147483648 ) )
]

{ #category : 'tests - layers' }
DLProgramTest >> testNegation [

	| node unreached |
	self edges: #( #( 1 2 ) #( 2 3 ) #( 4 5 ) ).
	node := program relation: 'node' columns: #( n ).
	node addAll: ((1 to: 5) collect: [ :each | { each } ]).
	unreached := program relation: 'unreached' columns: #( n ).
	program rule: [ :n |
			unreached @ { n } if: {
					(node @ { n }).
					((program relationNamed: 'path') @ {
						 1.
						 n }) not } ].
	self assert: 'unreached' gives: #( #( 1 ) #( 4 ) #( 5 ) )
]

{ #category : 'tests - layers' }
DLProgramTest >> testNegationWithAnyValue [

	| edge last |
	self edges: #( #( 1 2 ) #( 2 3 ) ).
	edge := program relationNamed: 'edge'.
	last := program relation: 'last' columns: #( n ).
	program rule: [ :a :n |
			last @ { n } if: {
					(edge @ {
						 a.
						 n }).
					(edge @ {
						 n.
						 DLTerm any }) not } ].
	self assert: 'last' gives: #( #( 3 ) )
]

{ #category : 'tests - rules' }
DLProgramTest >> testOnlyWhatIsNeededIsComputed [

	| other |
	self edges: #( #( 1 2 ) ).
	other := program relation: 'other' columns: #( n ).
	program rule: [ :a |
			other @ { a } if: {
					((program relationNamed: 'edge') @ {
						 a.
						 DLTerm any }).
					(a satisfies: [ :value | self fail ]) } ].
	self assert: 'path' gives: #( #( 1 2 ) )
]

{ #category : 'tests - rules' }
DLProgramTest >> testOrOfTwoLiterals [

	| linked |
	self edges: #( #( 1 2 ) ).
	linked := program relation: 'linked' columns: #( a b ).
	program rule: [ :a :b |
			| edge |
			edge := program relationNamed: 'edge'.
			linked @ {
				a.
				b } if: edge @ {
					a.
					b } | (edge @ {
					 b.
					 a }) ].
	self assert: 'linked' gives: #( #( 1 2 ) #( 2 1 ) )
]

{ #category : 'tests - values' }
DLProgramTest >> testRange [

	| result |
	result := program relation: 'result' columns: #( n ).
	program rule: [ :n | result @ { n } if: (n is: ((DLTerm from: 1) to: 4)) ].
	self assert: 'result' gives: #( #( 1 ) #( 2 ) #( 3 ) )
]

{ #category : 'tests - rules' }
DLProgramTest >> testRecursionEndsOnACircle [

	self edges: #( #( 1 2 ) #( 2 3 ) #( 3 1 ) ).
	self assert: 'path' gives: #( #( 1 1 ) #( 1 2 ) #( 1 3 ) #( 2 1 ) #( 2 2 ) #( 2 3 ) #( 3 1 ) #( 3 2 ) #( 3 3 ) )
]

{ #category : 'tests' }
DLProgramTest >> testRefreshFindsAGivenFactThatChanged [

	| name relation |
	name := 'abc' copy.
	relation := program relation: 'name' columns: #( name ).
	relation add: { name }.
	self assert: (relation includes: #( 'abc' )).
	name at: 1 put: $x.
	self deny: (relation includes: #( 'xbc' )).
	program refresh.
	self assert: (relation includes: #( 'xbc' ))
]

{ #category : 'tests - rules' }
DLProgramTest >> testRelationWithFactsAndRules [

	self edges: #( #( 1 2 ) ).
	(program relationNamed: 'path') add: #( 7 1 ).
	self assert: 'path' gives: #( #( 1 2 ) #( 7 1 ) #( 7 2 ) )
]

{ #category : 'tests - rules' }
DLProgramTest >> testRelationsThatNeedEachOther [

	| next even odd |
	next := program relation: 'next' columns: #( n m ).
	even := program relation: 'even' columns: #( n ).
	odd := program relation: 'odd' columns: #( n ).
	program rule: [ even @ { 0 } ].
	program rule: [ :n :m |
			odd @ { m } if: {
					(even @ { n }).
					(next @ {
						 n.
						 m }) } ].
	program rule: [ :n :m |
			even @ { m } if: {
					(odd @ { n }).
					(next @ {
						 n.
						 m }) } ].
	0 to: 4 do: [ :each |
			next add: {
					each.
					(each + 1) } ].
	self assert: 'even' gives: #( #( 0 ) #( 2 ) #( 4 ) ).
	self assert: 'odd' gives: #( #( 1 ) #( 3 ) #( 5 ) ).
	self assert: even component identicalTo: odd component
]

{ #category : 'tests - rules' }
DLProgramTest >> testSameVariableTwiceInAnAtom [

	| loop |
	self edges: #( #( 1 1 ) #( 1 2 ) #( 3 3 ) ).
	loop := program relation: 'loop' columns: #( n ).
	program rule: [ :a |
			loop @ { a } if: (program relationNamed: 'edge') @ {
					a.
					a } ].
	self assert: 'loop' gives: #( #( 1 ) #( 3 ) )
]

{ #category : 'tests - rules' }
DLProgramTest >> testTwoAtomsOfTheSameRelation [

	| edge path |
	edge := program relation: 'edge' columns: #( from to ).
	path := program relation: 'path' columns: #( from to ).
	program rule: [ :a :b |
			path @ {
				a.
				b } if: edge @ {
					a.
					b } ].
	program rule: [ :a :b :c |
			path @ {
				a.
				c } if: {
					(path @ {
						 a.
						 b }).
					(path @ {
						 b.
						 c }) } ].
	1 to: 20 do: [ :each |
			edge add: {
					each.
					(each + 1) } ].
	self assert: path size equals: 21 * 20 / 2
]

{ #category : 'tests - aggregates' }
DLProgramTest >> testWitnessOfTheLargest [

	| sale |
	sale := self sales.
	program relation: 'best' columns: #( item price ).
	program rule: [ :i :m :p |
			(program relationNamed: 'best') @ {
				i.
				m } if: (m is: (DLAggregate max: p over: { (sale @ {
							   DLTerm any.
							   i.
							   p }) })) ].
	self assert: 'best' gives: #( #( pear 3 ) )
]
