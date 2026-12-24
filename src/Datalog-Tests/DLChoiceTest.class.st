"
I test `choice-domain`, which keeps one fact for each key. Which one is free, so I check what must hold for any of them.
"
Class {
	#name : 'DLChoiceTest',
	#superclass : 'DLTestCase',
	#category : 'Datalog-Tests-Core',
	#package : 'Datalog-Tests',
	#tag : 'Core'
}

{ #category : 'tests' }
DLChoiceTest >> testAKeyOfTwoColumns [

	program addString: '.decl p(a: number, b: number, c: number) choice-domain (a, b)
p(1, 1, 1). p(1, 1, 2). p(1, 2, 3).'.
	self assert: (program relationNamed: 'p') size equals: 2
]

{ #category : 'tests' }
DLChoiceTest >> testASpanningTree [
	"The choice is made while the rounds go on: each node gets one parent, and is reached."

	| tree |
	program addString: '.decl edge(a: number, b: number)
edge(1, 2). edge(1, 3). edge(2, 4). edge(3, 4). edge(4, 1). edge(4, 5).
.decl tree(a: number, b: number) choice-domain b
tree(0, 1).
tree(a, b) :- tree(_, a), edge(a, b).'.
	tree := (program relationNamed: 'tree') asArray.
	self assertCollection: (tree collect: [ :each | each second ]) hasSameElements: #( 1 2 3 4 5 )
]

{ #category : 'tests' }
DLChoiceTest >> testChanges [
	"When the chosen fact is gone, another one takes its place."

	| p |
	program addString: '.decl p(a: number, b: number) choice-domain a
p(1, 1). p(1, 2).
.decl q(b: number)
q(b) :- p(_, b).'.
	p := program relationNamed: 'p'.
	2 timesRepeat: [
			self assert: p size equals: 1.
			self assert: 'q' gives: { { p asArray first second } }.
			p remove: p asArray first ].
	self assert: 'q' gives: #(  )
]

{ #category : 'tests' }
DLChoiceTest >> testInPharo [

	| student advisor |
	student := program relation: 'student' columns: #( name ).
	student addAll: #( #( 'a' ) #( 'b' ) ).
	advisor := program relation: 'advisor' columns: #( student advisor ).
	advisor oneFactFor: #( student ).
	program rule: [ :a :b |
			advisor @ {
				a.
				b } if: {
					(student @ { a }).
					(student @ { b }) } ].
	self assert: advisor size equals: 2.
	self assert: advisor hasChoice
]

{ #category : 'tests' }
DLChoiceTest >> testNoChoiceForFactsFromElsewhere [

	self should: [ (program relation: 'class' of: { Object } columns: { (#c -> #yourself) }) oneFactFor: #( c ) ] raise: DLError
]

{ #category : 'tests' }
DLChoiceTest >> testOneAdvisorForEachStudent [

	| advisor |
	program addString: '.decl student(s: symbol) .decl professor(p: symbol)
student("a"). student("b"). professor("x"). professor("y").
.decl advisor(s: symbol, p: symbol) choice-domain s
advisor(s, p) :- student(s), professor(p).'.
	advisor := (program relationNamed: 'advisor') asArray.
	self assertCollection: (advisor collect: [ :each | each first ]) hasSameElements: #( 'a' 'b' ).
	self assertCollection: #( 'x' 'y' ) includesAll: (advisor collect: [ :each | each second ])
]

{ #category : 'tests' }
DLChoiceTest >> testProblems [

	{
		('.decl p(x: number) choice-domain z' -> #( undefinedColumn )).
		('.decl p(x: number) choice-domain ()' -> #( syntax )).
		('.decl p(x: number) choice-domain' -> #( syntax )).
		('.decl p(x: number) choice x' -> #( syntax )) } do: [ :each |
			self setUp.
			self
				should: [
						program
							addString: each key;
							check ]
				report: each value ]
]

{ #category : 'tests' }
DLChoiceTest >> testProofOfAChosenFact [

	| p |
	program addString: '.decl e(x: number) e(1). e(2).
.decl p(a: number, b: number) choice-domain a
p(1, b) :- e(b).'.
	p := program relationNamed: 'p'.
	self assert: (p why: p asArray first) premises first fact first equals: p asArray first second.
	self
		should: [
				p why: {
						1.
						(3 - p asArray first second) } ]
		raise: DLError
]

{ #category : 'tests' }
DLChoiceTest >> testSeveralKeys [
	"Each boy and each girl is in one pair at most, and nobody is left who could still make one."

	| pairs |
	program addString: '.decl knows(a: number, b: number)
knows(1, 11). knows(1, 12). knows(2, 11). knows(3, 12). knows(3, 13).
.decl pair(a: number, b: number) choice-domain a, b
pair(a, b) :- knows(a, b).'.
	pairs := (program relationNamed: 'pair') asArray.
	self assert: (pairs collect: [ :each | each first ] as: Set) size equals: pairs size.
	self assert: (pairs collect: [ :each | each second ] as: Set) size equals: pairs size.
	(program relationNamed: 'knows') do: [ :each |
		self assert: (pairs anySatisfy: [ :pair | pair first = each first or: [ pair second = each second ] ]) ]
]
