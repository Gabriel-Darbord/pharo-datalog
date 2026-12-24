"
I test the proofs of the answers.
"
Class {
	#name : 'DLProofTest',
	#superclass : 'DLTestCase',
	#category : 'Datalog-Tests-Questions',
	#package : 'Datalog-Tests',
	#tag : 'Questions'
}

{ #category : 'tests' }
DLProofTest >> assertProofsByQuestionsOf: aRandomProgram [
	"Ask for the proof of each fact when nothing is computed."

	| checker facts |
	program := DLProgram fromString: aRandomProgram text.
	checker := DLProofChecker for: program.
	facts := program relations flatCollect: [ :relation | relation asArray collect: [ :fact | relation -> fact ] ].
	facts do: [ :each |
			| proof |
			program forgetAnswers.
			proof := each key why: each value.
			self assert: proof fact equals: each value.
			self assert: (checker accepts: proof) ]
]

{ #category : 'tests' }
DLProofTest >> assertProofsOf: aProgram [

	| checker |
	checker := DLProofChecker for: aProgram.
	aProgram relations do: [ :relation |
			| prover |
			prover := DLProver for: aProgram.
			relation asArray do: [ :each | self assert: (checker accepts: (prover proofOf: each in: relation)) ] ]
]

{ #category : 'accessing' }
DLProofTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'running' }
DLProofTest >> setUp [

	super setUp.
	program addString: '
.decl sends(from: symbol, to: symbol)
.decl reaches(from: symbol, to: symbol)
.decl method(m: symbol)
.decl unreached(m: symbol)
.decl busy(m: symbol, n: number)
sends("start", "run"). sends("run", "stop"). sends("x", "y"). sends("y", "x").
method(m) :- sends(m, _).
method(m) :- sends(_, m).
reaches(a, b) :- sends(a, b).
reaches(a, c) :- reaches(a, b), sends(b, c).
unreached(m) :- method(m), !reaches("start", m).
busy(m, n + 1) :- method(m), n = count : { reaches(m, _) }, n > 1.
'
]

{ #category : 'tests' }
DLProofTest >> testAnyFactThatFits [

	| proof |
	proof := program why: 'reaches(a, a)'.
	self assert: proof fact first equals: proof fact second.
	self should: [ program why: 'reaches("stop", _)' ] raise: DLError.
	self should: [ program why: 'reaches(a, b), reaches(b, a)' ] raise: DLError
]

{ #category : 'tests' }
DLProofTest >> testCheckerRefusesACircle [
	"A fact that proves itself: x reaches x because x reaches x."

	| checker good circle |
	program addString: 'reaches(a, b) :- reaches(a, b), method(a).'.
	checker := DLProofChecker for: program.
	good := program why: 'method("start")'.
	circle := DLProof new.
	circle
		setFact: #( 'start' 'x' )
		relation: (program relationNamed: 'reaches')
		clause: program rules last clauses first
		values: (Dictionary newFrom: {
					 (#a -> 'start').
					 (#b -> 'x') })
		premises: {
				circle.
				good }.
	self deny: (checker accepts: circle)
]

{ #category : 'tests' }
DLProofTest >> testCheckerRefusesAWrongProof [

	| checker proof good given |
	checker := DLProofChecker for: program.
	good := program why: 'reaches("start", "stop")'.
	self assert: (checker accepts: good).
	given := DLProof of: #( 'start' 'stop' ) in: good relation.
	self deny: (checker accepts: given).
	{
		{
			#( 'start' 'x' ).
			good values.
			good premises }.
		{
			#( 'start' 'stop' ).
			(good values copy
				 at: #b put: 'x';
				 yourself).
			good premises }.
		{
			#( 'start' 'stop' ).
			good values.
			good premises allButFirst }.
		{
			#( 'start' 'stop' ).
			good values.
			{
				given.
				good premises second } } } do: [ :each |
			proof := DLProof
				         of: each first
				         in: good relation
				         by: good clause
				         values: each second
				         premises: each third.
			self deny: (checker accepts: proof) ]
]

{ #category : 'tests' }
DLProofTest >> testConditions [

	| proof |
	proof := program why: 'busy("start", _)'.
	self assert: proof fact equals: #( 'start' 3 ).
	self assert: (proof values at: #n) equals: 2.
	self
		assert: (proof conditions collect: [ :each | each printString ] as: Array)
		equals: #( '2 = count : { reaches("start", _2) }' '2 > 1' '3 = 2 + 1' ).
	proof := program why: 'unreached("x")'.
	self assert: proof conditions first printString equals: '!reaches("start", "x")'
]

{ #category : 'tests' }
DLProofTest >> testCounter [

	| proof |
	program addString: '.decl numbered(m: symbol, n: number) numbered(m, autoinc()) :- method(m).'.
	proof := program why: 'numbered("start", _)'.
	self assert: proof premises first fact equals: #( 'start' )
]

{ #category : 'tests' }
DLProofTest >> testEveryAnswerAfterChanges [
	"The rounds of an answer that was brought up to date are not those of a computation from nothing."

	1 to: 100 do: [ :seed |
			| random |
			random := DLRandomProgram seed: seed.
			program := DLProgram fromString: random text.
			5 timesRepeat: [
					program compute.
					random given do: [ :each |
							| relation |
							relation := program relationNamed: each name.
							relation given asArray ifNotEmpty: [ :facts | relation remove: facts first ].
							relation add: (random factOf: each) ].
					self assertProofsOf: program ] ]
]

{ #category : 'tests' }
DLProofTest >> testEveryAnswerOfRandomPrograms [

	1 to: 2000 do: [ :each | self assertProofsOf: (DLProgram fromString: (DLRandomProgram seed: each) text) ]
]

{ #category : 'tests' }
DLProofTest >> testEveryAnswerOfRichPrograms [
	"Records, sum types, components, and facts that a better one replaced later."

	1 to: 1000 do: [ :each | self assertProofsOf: (DLProgram fromString: (DLRandomRichProgram seed: each) text) ]
]

{ #category : 'tests' }
DLProofTest >> testEveryAnswerWithChoice [

	1 to: 300 do: [ :each | self assertProofsOf: (DLProgram fromString: (DLRandomRichProgram choiceSeed: each) text) ]
]

{ #category : 'tests' }
DLProofTest >> testEveryAnswerWithItsOwnQuestion [
	"A proof for a question is made from the parts of the relations that the question needs, when the program has not computed them."

	1 to: 300 do: [ :seed | self assertProofsByQuestionsOf: (DLRandomProgram seed: seed) ]
]

{ #category : 'tests' }
DLProofTest >> testEveryRichAnswerWithItsOwnQuestion [

	1 to: 150 do: [ :seed | self assertProofsByQuestionsOf: (DLRandomRichProgram seed: seed) ]
]

{ #category : 'tests' }
DLProofTest >> testGivenFactNeedsNoRule [

	| proof |
	(program relationNamed: 'reaches') add: #( 'start' 'run' ).
	proof := program why: 'reaches("start", "run")'.
	self assert: proof isGiven.
	self assert: proof text equals: 'reaches("start", "run"): given'
]

{ #category : 'tests' }
DLProofTest >> testObjects [

	| parent above |
	parent := program computedRelation: 'parent' columns: #( class parent ).
	parent from: #( class ) by: [ :class | class superclass ifNil: [ #(  ) ] ifNotNil: [ :found | { found } ] ].
	program
		relation: 'class'
		of: {
				Set.
				Array }
		columns: { (#class -> #yourself) }.
	above := program relation: 'above' columns: #( class parent ).
	program rule: [ :a :b |
			above @ {
				a.
				b } if: {
					((program relationNamed: 'class') @ { a }).
					(parent @ {
						 a.
						 b }) } ].
	self
		assert: (above why: {
					 Set.
					 HashedCollection }) text withUnixLineEndings
		equals: 'above(<Set>, <HashedCollection>)
  by above(a, b) :- class(a), parent(a, b).
    class(<Set>): from an object
    parent(<Set>, <HashedCollection>): from a block' withUnixLineEndings
]

{ #category : 'tests' }
DLProofTest >> testRelationAnswersWhy [

	| relation proof |
	relation := program relationNamed: 'reaches'.
	proof := relation why: #( 'x' 'x' ).
	self assert: proof relation identicalTo: relation.
	self assert: (proof premises collect: [ :each | each fact ] as: Array) equals: #( #( 'x' 'y' ) #( 'y' 'x' ) ).
	self should: [ relation why: #( 'stop' 'start' ) ] raise: DLError
]

{ #category : 'tests' }
DLProofTest >> testSharedFactIsShownOnce [

	| proof |
	program addString: '.decl both(a: symbol) both(a) :- reaches(a, b), reaches(a, c), b = c, reaches(a, "stop").'.
	proof := program why: 'both("start")'.
	self assert: (proof text includesSubstring: 'see above')
]

{ #category : 'tests' }
DLProofTest >> testText [

	self assert: (program why: 'reaches("start", "stop")') text withUnixLineEndings equals: 'reaches("start", "stop")
  by reaches(a, c) :- reaches(a, b), sends(b, c).
    reaches("start", "run")
      by reaches(a, b) :- sends(a, b).
        sends("start", "run"): given
    sends("run", "stop"): given' withUnixLineEndings
]
