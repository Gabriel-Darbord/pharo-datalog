"
I test the rules with `<=`, which keep only the best facts, `recursive_iteration_cnt()` and `debug_delta`, which both tell the rounds.
"
Class {
	#name : 'DLSubsumptionTest',
	#superclass : 'DLTestCase',
	#category : 'Datalog-Tests-Core',
	#package : 'Datalog-Tests',
	#tag : 'Core'
}

{ #category : 'tests' }
DLSubsumptionTest >> shortest [
	"The shortest way from 1 to each node."

	program addString: '
.decl edge(from: number, to: number, cost: number)
.decl way(to: number, cost: number)
edge(1, 2, 7). edge(1, 3, 1). edge(3, 2, 2). edge(2, 4, 1). edge(4, 1, 1).
way(1, 0).
way(b, c + d) :- way(a, c), edge(a, b, d).
way(a, c) <= way(a, d) :- d < c.'.
	^ program relationNamed: 'way'
]

{ #category : 'tests' }
DLSubsumptionTest >> testACircleHasALimit [
	"Each fact replaces the one before, and the first one replaces the last. No fact is new, and this never ends, in Souffle too."

	program addString: '.decl beats(a: number, b: number)
beats(2, 1). beats(3, 2). beats(1, 3).
.decl p(x: number)
p(1).
p(y) :- p(x), beats(y, x).
p(x) <= p(y) :- beats(y, x).'.
	program growthLimit: 100.
	[
		program compute.
		self fail ]
		on: DLGrowthError
		do: [ :error |
				self assert: error rules asArray equals: { program rules last }.
				self assert: (error messageText includesSubstring: 'growthLimit:') ].
	(program relationNamed: 'beats') remove: #( 1 3 ).
	self assert: 'p' gives: #( #( 3 ) )
]

{ #category : 'tests' }
DLSubsumptionTest >> testChanges [

	| edge way |
	way := self shortest.
	self assert: way size equals: 4.
	edge := program relationNamed: 'edge'.
	edge remove: #( 3 2 2 ).
	self assert: 'way' gives: #( #( 1 0 ) #( 3 1 ) #( 2 7 ) #( 4 8 ) ).
	edge add: #( 3 4 1 ).
	self assert: 'way' gives: #( #( 1 0 ) #( 3 1 ) #( 2 7 ) #( 4 2 ) )
]

{ #category : 'tests' }
DLSubsumptionTest >> testConditionOnANeighbour [
	"The first facts of a relation are reduced with all the first facts of the relations around it. Souffle gives the same."

	program addString: '.decl start(x: number)
start(1). start(2). start(5).
.decl allowed(x: number, y: number)
.decl kept(x: number, y: number)
.decl used(x: number)
allowed(1, x) :- start(x).
allowed(y, y) :- used(y), y > 9.
kept(1, x) :- start(x).
kept(1, y) :- allowed(y, _), y > 9.
used(y) :- kept(_, y).
kept(x, y) <= kept(x, better) :- y < better, allowed(x, _).'.
	self assert: 'kept' gives: #( #( 1 5 ) ).
	self assert: 'used' gives: #( #( 5 ) )
]

{ #category : 'tests' }
DLSubsumptionTest >> testExplain [

	self shortest.
	self assert: (program explain includesSubstring: 'way(a, c) <= way(a, d) :- d < c.')
]

{ #category : 'tests' }
DLSubsumptionTest >> testFactsWithoutRules [
	"The given facts are compared too, and come back when the better one is gone."

	program addString: '.decl best(team: symbol, points: number)
best("a", 1). best("a", 3). best("b", 2).
best(t, p) <= best(t, q) :- p < q.'.
	self assert: 'best' gives: #( #( 'a' 3 ) #( 'b' 2 ) ).
	(program relationNamed: 'best') remove: #( 'a' 3 ).
	self assert: 'best' gives: #( #( 'a' 1 ) #( 'b' 2 ) )
]

{ #category : 'tests' }
DLSubsumptionTest >> testManyReplacedFactsHaveNoLimit [
	"Each fact stays once at most. The limit is for facts that come back."

	program addString: '.decl n(x: number)
.decl best(x: number)
n(x) :- x = range(1, 1000).
best(1).
best(x + 1) :- best(x), n(x).
best(1) :- best(_).
best(x) <= best(y) :- x < y.'.
	program growthLimit: 100.
	self assert: 'best' gives: #( #( 1000 ) )
]

{ #category : 'tests' }
DLSubsumptionTest >> testProblems [

	{
		('.decl p(x: number) .decl q(x: number) p(x) <= q(y) :- x < y.' -> #( subsumption )).
		('.decl p() p() <= p() :- 1 < 2.' -> #( subsumption )).
		('.decl p(x: number) brie p(x) <= p(y) :- x < y.' -> #( subsumption )).
		('.decl p(x: number, y: number) eqrel p(x, z) <= p(y, z) :- x < y.' -> #( subsumption )).
		('.decl p(x: number) inline .decl q(x: number) p(1). p(x) <= p(y) :- x < y. q(x) :- p(x).' -> #( inline )).
		('.decl p(x: number) p(x) <= p(y) :- x < z.' -> #( ungrounded )).
		('.decl p(x: number) p(x) <= p(y) :- !p(3), x < y.' -> #( stratification )).
		('.decl p(x: number) p(x) <= q(y) :- x < y.' -> #( undefinedRelation subsumption )).
		('.decl p(x: number) p(x) <= p(y).' -> #( syntax )) } do: [ :each |
			self setUp.
			self
				should: [
						program
							addString: each key;
							check ]
				report: each value ]
]

{ #category : 'tests' }
DLSubsumptionTest >> testProblemsOfRounds [

	{
		('.decl p(x: number) .decl d = debug_delta(p) d(1, 2).' -> #( delta )).
		('.decl p(x: number) .decl d = debug_delta(p) d(x, 0) :- p(x).' -> #( delta )).
		('.decl d = debug_delta(p)' -> #( undefinedRelation )).
		('.decl p(x: unsigned) p(recursive_iteration_cnt()).' -> #( notConstant )).
		('.decl p(x: unsigned) p(x) :- x = recursive_iteration_cnt().' -> #( ungrounded )) } do: [ :each |
			self setUp.
			self
				should: [
						program
							addString: each key;
							check ]
				report: each value ]
]

{ #category : 'tests' }
DLSubsumptionTest >> testProofWithAReplacedFact [
	"The way to 4 with the cost 8 was there before the better way to 2 was found."

	self shortest.
	program addString: '.decl seen(to: number, cost: number)
seen(a, c) :- way(a, c).
.decl from2(cost: number)
from2(c) :- way(2, c).
way(9, c) :- way(2, c), c > 5.'.
	self assert: ((program relationNamed: 'way') why: #( 9 7 )) text withUnixLineEndings equals: 'way(9, 7)
  by way(9, c) :- way(2, c), c > 5.
    way(2, 7) (replaced later)
      by way(b, c + d) :- way(a, c), edge(a, b, d).
        way(1, 0): given
        edge(1, 2, 7): given
        7 = 0 + 7
    7 > 5' withUnixLineEndings
]

{ #category : 'tests' }
DLSubsumptionTest >> testQuestion [
	"A part of the relation would not know every better fact, so the whole is computed."

	self shortest.
	self assert: (program ask: 'way(2, c)') asArray equals: #( 3 )
]

{ #category : 'tests' }
DLSubsumptionTest >> testRounds [

	program addString: '.decl edge(a: number, b: number)
edge(1, 2). edge(2, 3). edge(3, 4).
.decl far(b: number, n: unsigned)
far(1, 0).
far(b, recursive_iteration_cnt()) :- far(a, _), edge(a, b).
.decl once(n: unsigned)
once(recursive_iteration_cnt()) :- edge(1, _).'.
	self assert: 'far' gives: #( #( 1 0 ) #( 2 1 ) #( 3 2 ) #( 4 3 ) ).
	self assert: 'once' gives: #( #( 0 ) ).
	self assert: ((program relationNamed: 'far') why: #( 4 3 )) premises first fact equals: #( 3 2 )
]

{ #category : 'tests' }
DLSubsumptionTest >> testRoundsOfAnotherRelation [

	program addString: '.decl edge(a: number, b: number)
edge(1, 2). edge(2, 3). edge(3, 4).
.decl reached(a: number)
.decl news = debug_delta(reached)
reached(1).
reached(b) :- reached(a), edge(a, b).'.
	self assert: 'news' gives: #( #( 1 0 ) #( 2 1 ) #( 3 2 ) #( 4 3 ) ).
	(program relationNamed: 'edge') remove: #( 3 4 ).
	self assert: 'news' gives: #( #( 1 0 ) #( 2 1 ) #( 3 2 ) ).
	self assert: ((program relationNamed: 'news') why: #( 3 2 )) text equals: 'news(3, 2): a round of reached'.
	self should: [ (program relationNamed: 'news') add: #( 7 7 ) ] raise: DLError
]

{ #category : 'tests' }
DLSubsumptionTest >> testRuleInPharo [

	| best |
	best := program relation: 'best' columns: #( team points ).
	best addAll: #( #( 'a' 1 ) #( 'a' 3 ) #( 'b' 2 ) ).
	program rule: [ :team :low :high |
			best @ {
				team.
				low }
				subsumedBy: best @ {
						team.
						high }
				if: low < high ].
	self assert: 'best' gives: #( #( 'a' 3 ) #( 'b' 2 ) )
]

{ #category : 'tests' }
DLSubsumptionTest >> testShortestWays [
	"Without the last rule, the cost would grow without end."

	self shortest.
	self assert: 'way' gives: #( #( 1 0 ) #( 3 1 ) #( 2 3 ) #( 4 4 ) )
]

{ #category : 'tests' }
DLSubsumptionTest >> testTwoEqualFactsBothGo [
	"Each is as good as the other, as in Souffle."

	program addString: '.decl p(x: number, y: number)
p(1, 1). p(2, 1). p(3, 0).
p(_, y) <= p(_, z) :- y <= z.'.
	self assert: 'p' gives: #(  )
]
