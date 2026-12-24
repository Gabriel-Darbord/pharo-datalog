"
I test the relations that blocks compute. `asked` has the values that the blocks were asked for.
"
Class {
	#name : 'DLComputedRelationTest',
	#superclass : 'DLTestCase',
	#instVars : [
		'asked'
	],
	#category : 'Datalog-Tests-Relations',
	#package : 'Datalog-Tests',
	#tag : 'Relations'
}

{ #category : 'tests' }
DLComputedRelationTest >> parent [

	^ (program computedRelation: 'parent' columns: #( class parent ))
		  from: #( class ) by: [ :class |
				  asked add: class.
				  class superclass ifNil: [ #(  ) ] ifNotNil: [ :found | { found } ] ];
		  yourself
]

{ #category : 'running' }
DLComputedRelationTest >> setUp [

	super setUp.
	asked := OrderedCollection new
]

{ #category : 'tests' }
DLComputedRelationTest >> testAllColumnsKnown [

	| inherits class answer |
	inherits := program computedRelation: 'inherits' columns: #( class ancestor ).
	inherits from: #( class ancestor ) by: [ :a :b | a inheritsFrom: b ].
	class := program relation: 'class' columns: #( class ).
	class addAll: {
			{ Array }.
			{ Set }.
			{ Collection } }.
	answer := program relation: 'answer' columns: #( a b ).
	program rule: [ :a :b |
			answer @ {
				a.
				b } if: {
					(class @ { a }).
					(class @ { b }).
					(inherits @ {
						 a.
						 b }) } ].
	self assert: 'answer' gives: {
			{
				Array.
				Collection }.
			{
				Set.
				Collection } }
]

{ #category : 'tests' }
DLComputedRelationTest >> testAnswerOfAWrongSize [

	| pair answer |
	pair := program computedRelation: 'pair' columns: #( n a b ).
	pair from: #( n ) by: [ :n | { { 1. 2. 3 } } ].
	answer := program relation: 'answer' columns: #( a ).
	program rule: [ :a :b |
			answer @ { a } if: pair @ {
					1.
					a.
					b } ].
	self should: [ answer asArray ] raise: DLError
]

{ #category : 'tests' }
DLComputedRelationTest >> testAsksOnceForEachValue [

	| parent start answer |
	parent := self parent.
	start := program relation: 'start' columns: #( class n ).
	answer := program relation: 'answer' columns: #( parent n ).
	start addAll: {
			{
				Array.
				1 }.
			{
				Array.
				2 }.
			{
				String.
				1 } }.
	program rule: [ :c :p :n |
			answer @ {
				p.
				n } if: {
					(start @ {
						 c.
						 n }).
					(parent @ {
						 c.
						 p }) } ].
	self assert: 'answer' gives: {
			{
				ArrayedCollection.
				1 }.
			{
				ArrayedCollection.
				2 } }.
	self assertCollection: asked hasSameElements: {
			Array.
			String }
]

{ #category : 'tests' }
DLComputedRelationTest >> testBlockWithoutArguments [

	| digit even |
	digit := program computedRelation: 'digit' columns: #( n ).
	digit from: #(  ) by: [ 0 to: 9 ].
	even := program relation: 'even' columns: #( n ).
	program rule: [ :n |
			even @ { n } if: {
					(digit @ { n }).
					(n \\ 2 is: 0) } ].
	self assert: 'even' gives: #( #( 0 ) #( 2 ) #( 4 ) #( 6 ) #( 8 ) ).
	self assert: digit size equals: 10
]

{ #category : 'tests' }
DLComputedRelationTest >> testCannotBeListed [

	| parent |
	parent := self parent.
	self should: [ parent asArray ] raise: DLError.
	self assert: (parent includes: {
				 Array.
				 ArrayedCollection }).
	self deny: (parent includes: {
				 Array.
				 Object })
]

{ #category : 'tests' }
DLComputedRelationTest >> testGrowthHasALimit [

	| next number |
	next := program computedRelation: 'next' columns: #( n next ).
	next from: #( n ) by: [ :n | { (n + 1) } ].
	number := program relation: 'number' columns: #( n ).
	number add: #( 0 ).
	program rule: [ :a :b |
			number @ { b } if: {
					(number @ { a }).
					(next @ {
						 a.
						 b }) } ].
	program growthLimit: 100.
	[
		number size.
		self fail ]
		on: DLGrowthError
		do: [ :error | self assert: error rules asArray equals: { program rules first } ]
]

{ #category : 'tests' }
DLComputedRelationTest >> testGrowthNeedsNewValues [
	"A block that only says yes or no, or gives one collection, makes no value without end."

	| number small step |
	small := program computedRelation: 'small' columns: #( n ).
	small from: #( n ) by: [ :n | n <= 200 ].
	step := program computedRelation: 'step' columns: #( from to ).
	step from: #(  ) by: [
			(0 to: 299) collect: [ :each |
					{
						each.
						(each + 1) } ] ].
	number := program relation: 'number' columns: #( n ).
	number add: #( 0 ).
	program rule: [ :a :b |
			number @ { b } if: {
					(number @ { a }).
					(step @ {
						 a.
						 b }).
					(small @ { b }) } ].
	program growthLimit: 100.
	self assert: number size equals: 201
]

{ #category : 'tests' }
DLComputedRelationTest >> testMissingValue [

	| parent answer other |
	parent := self parent.
	answer := program relation: 'answer' columns: #( class ).
	program rule: [ :c :p |
			answer @ { c } if: parent @ {
					c.
					p } ].
	other := program relation: 'other' columns: #( class ).
	other add: { Array }.
	program check.
	self assert: other size equals: 1.
	self should: [ answer asArray ] report: #( notReady )
]

{ #category : 'tests' }
DLComputedRelationTest >> testNegation [

	| parent start answer |
	parent := self parent.
	start := program relation: 'start' columns: #( class ).
	answer := program relation: 'answer' columns: #( class ).
	start addAll: {
			{ Array }.
			{ Object }.
			{ ProtoObject } }.
	program rule: [ :c |
			answer @ { c } if: {
					(start @ { c }).
					(parent @ {
						 c.
						 DLTerm any }) not } ].
	self assert: 'answer' gives: { { ProtoObject } }
]

{ #category : 'tests' }
DLComputedRelationTest >> testNoQuestionCanGiveTheValue [

	| parent answer |
	parent := self parent.
	answer := program relation: 'answer' columns: #( n ).
	program rule: [ :c :p :n |
			answer @ { n } if: {
					(n is: 1).
					(parent @ {
						 c.
						 p }) } ].
	self should: [ program check ] report: #( notReady )
]

{ #category : 'tests' }
DLComputedRelationTest >> testOtherKnownColumnIsCompared [

	| parent answer |
	parent := self parent.
	answer := program relation: 'answer' columns: #( n ).
	program rule: [
			answer @ { 1 } if: parent @ {
					Array.
					ArrayedCollection } ].
	program rule: [
			answer @ { 2 } if: parent @ {
					Array.
					Object } ].
	self assert: 'answer' gives: #( #( 1 ) )
]

{ #category : 'tests' }
DLComputedRelationTest >> testQuestionGivesTheValue [
	"The rules can say nothing about all classes, and something about one."

	| parent above |
	parent := self parent.
	above := program relation: 'above' columns: #( class parent ).
	program rule: [ :a :b |
			above @ {
				a.
				b } if: parent @ {
					a.
					b } ].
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
	self assert: (program holds: [
				 above @ {
					 OrderedCollection.
					 Object } ]).
	self deny: (program holds: [
				 above @ {
					 Object.
					 OrderedCollection } ]).
	self should: [ above asArray ] report: #( notReady ).
	self
		should: [
				program ask: [ :x :y |
						above @ {
							x.
							y } ] ]
		report: #( notReady ).
	self assert: (program explain includesSubstring: 'waits for a question')
]

{ #category : 'tests' }
DLComputedRelationTest >> testRecursion [

	| parent above |
	parent := self parent.
	above := program relation: 'above' columns: #( class ).
	program rule: [ above @ { OrderedCollection } ].
	program rule: [ :a :b |
			above @ { b } if: {
					(above @ { a }).
					(parent @ {
						 a.
						 b }) } ].
	self assert: 'above' gives: (OrderedCollection withAllSuperclasses collect: [ :each | { each } ])
]

{ #category : 'tests' }
DLComputedRelationTest >> testRefreshAsksAgain [

	| factor double answer |
	factor := 2.
	double := program computedRelation: 'double' columns: #( n m ).
	double from: #( n ) by: [ :n | { (n * factor) } ].
	answer := program relation: 'answer' columns: #( n ).
	program rule: [ :m |
			answer @ { m } if: double @ {
					5.
					m } ].
	self assert: 'answer' gives: #( #( 10 ) ).
	factor := 3.
	self assert: 'answer' gives: #( #( 10 ) ).
	program refresh.
	self assert: 'answer' gives: #( #( 15 ) )
]

{ #category : 'tests' }
DLComputedRelationTest >> testRuleGivesTheValueOfAQuestion [

	| parent above start |
	parent := self parent.
	above := program relation: 'above' columns: #( class parent ).
	start := program relation: 'start' columns: #( class ).
	start addAll: {
			{ Array }.
			{ Set } }.
	program rule: [ :a :b |
			above @ {
				a.
				b } if: parent @ {
					a.
					b } ].
	program rule: [ :a :b :c |
			above @ {
				a.
				c } if: {
					(parent @ {
						 a.
						 b }).
					(above @ {
						 b.
						 c }) } ].
	self
		assertCollection: (program ask: [ :a :x |
					 {
						 (start @ { a }).
						 (above @ {
							  a.
							  x }) } ])
		hasSameElements: ({
				 Array.
				 Set } flatCollect: [ :class |
					 class allSuperclasses collect: [ :each |
							 {
								 class.
								 each } ] ])
]

{ #category : 'tests' }
DLComputedRelationTest >> testRuleWrittenTheOtherWayRound [
	"The part that gives the value is computed first, wherever it stands."

	| parent start answer |
	parent := self parent.
	start := program relation: 'start' columns: #( class ).
	answer := program relation: 'answer' columns: #( parent ).
	start add: { Array }.
	program rule: [ :c :p |
			answer @ { p } if: {
					(parent @ {
						 c.
						 p }).
					(start @ { c }) } ].
	self assert: 'answer' gives: { { ArrayedCollection } }
]

{ #category : 'tests' }
DLComputedRelationTest >> testSeveralOtherColumns [

	| divided answer |
	divided := program computedRelation: 'divided' columns: #( a b quotient rest ).
	divided from: #( a b ) by: [ :a :b |
			{ {
				(a // b).
				(a \\ b) } } ].
	answer := program relation: 'answer' columns: #( q r ).
	program rule: [ :q :r |
			answer @ {
				q.
				r } if: divided @ {
					17.
					5.
					q.
					r } ].
	self assert: 'answer' gives: #( #( 3 2 ) )
]

{ #category : 'tests' }
DLComputedRelationTest >> testTwoWays [

	| parent below |
	parent := self parent.
	parent from: #( parent ) by: [ :class | class subclasses ].
	below := program relation: 'below' columns: #( class ).
	program rule: [ below @ { Collection } ].
	program rule: [ :a :b |
			below @ { a } if: {
					(below @ { b }).
					(parent @ {
						 a.
						 b }) } ].
	self assert: 'below' gives: (Collection withAllSubclasses collect: [ :each | { each } ]).
	self assertEmpty: asked
]

{ #category : 'tests' }
DLComputedRelationTest >> testUnknownColumn [

	| parent |
	parent := self parent.
	self should: [ parent from: #( mother ) by: [ :class | #(  ) ] ] raise: DLError
]
