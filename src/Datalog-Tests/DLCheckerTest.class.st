"
I test that a wrong program is refused, with what is wrong and where.
"
Class {
	#name : 'DLCheckerTest',
	#superclass : 'DLTestCase',
	#category : 'Datalog-Tests-Core',
	#package : 'Datalog-Tests',
	#tag : 'Core'
}

{ #category : 'accessing' }
DLCheckerTest >> at: aName [

	^ program relationNamed: aName
]

{ #category : 'running' }
DLCheckerTest >> setUp [

	super setUp.
	program relation: 'p' columns: #( n ).
	program relation: 'q' columns: #( n ).
	program relation: 'pair' columns: #( a b )
]

{ #category : 'tests' }
DLCheckerTest >> testAggregateThatDependsOnItself [

	program rule: [ :a :b | (self at: 'q') @ { a } if: (a is: (DLAggregate count: { ((self at: 'q') @ { b }) })) ].
	self should: [ program check ] report: #( stratification )
]

{ #category : 'tests' }
DLCheckerTest >> testAnyValueInAHead [

	program rule: [ :a |
			(self at: 'pair') @ {
				a.
				DLTerm any } if: (self at: 'p') @ { a } ].
	self should: [ program check ] report: #( unnamedInHead )
]

{ #category : 'tests' }
DLCheckerTest >> testEqualityBinds [

	program rule: [ :a :b |
			(self at: 'pair') @ {
				a.
				b } if: {
					(b is: a + 1).
					((self at: 'p') @ { a }) } ].
	self should: [ program check ] report: #(  )
]

{ #category : 'tests' }
DLCheckerTest >> testEqualityOfTwoVariablesWithoutValue [

	program addString: '.decl r(x:number) .decl e(x:number)
r(1) :- x = y.
r(n) :- e(n), m = k.'.
	self should: [ program check ] report: #( ungrounded ungrounded ungrounded ungrounded )
]

{ #category : 'tests' }
DLCheckerTest >> testEverythingIsReportedAtOnce [

	program rule: [ :a :b |
			(self at: 'pair') @ {
				a.
				b } if: (self at: 'p') @ { a } ].
	program rule: [ :a :b | (self at: 'p') @ { b } if: (self at: 'p') @ { a } ].
	self should: [ program check ] report: #( ungrounded ungrounded )
]

{ #category : 'tests' }
DLCheckerTest >> testNegationBindsNothing [

	program rule: [ :a | (self at: 'q') @ { a } if: ((self at: 'p') @ { a }) not ].
	self should: [ program check ] report: #( ungrounded )
]

{ #category : 'tests' }
DLCheckerTest >> testNegationThatDependsOnItself [

	program rule: [ :a |
			(self at: 'q') @ { a } if: {
					((self at: 'p') @ { a }).
					((self at: 'q') @ { a }) not } ].
	self should: [ program check ] report: #( stratification )
]

{ #category : 'tests' }
DLCheckerTest >> testTargetHasItsOwnVariable [
	"The `y` of the target is not the one of `p(y)`, as in Souffle."

	#( 'g = sum x * y : { q(x) }' 'g = sum y : { q(x), y < x }' 'g = min y : { q(_) }' 'g = sum x : { q(x), x < sum y : { q(_) } }'
	   'h = sum y : { p(y) }, g = sum x * y : { q(x) }, h > 0' ) do: [ :body |
			| wrong |
			wrong := DLProgram fromString: '.decl p(n:number) .decl q(n:number) .decl pair(a:number, b:number)
pair(y, g) :- p(y), ' , body , '.'.
			[
				wrong check.
				self fail: body ]
				on: DLProgramError
				do: [ :error |
						self assert: (error problems collect: [ :each | each kind ] as: Array) equals: #( ungrounded ).
						self assert: error problems first place line equals: 2.
						self assert: (error messageText endsWith: 'Nothing inside the aggregate gives a value to y') ] ]
]

{ #category : 'tests' }
DLCheckerTest >> testTargetWithAValueFromInside [

	program addString: 'p(2). p(3). q(1). q(5).
pair(y, g) :- p(y), g = sum z : { q(x), z = x * y }.
q(g) :- g = sum y : { p(y), p(_) }.'.
	self assert: 'pair' gives: #( #( 2 12 ) #( 3 18 ) )
]

{ #category : 'tests' }
DLCheckerTest >> testUnknownRelation [

	program rule: [ :a | (self at: 'p') @ { a } if: (DLAtom relation: 'nothing' arguments: { a }) ].
	self should: [ program check ] report: #( undefinedRelation )
]

{ #category : 'tests' }
DLCheckerTest >> testVariableOfACountHasNoValueOutside [

	program rule: [ :a :b |
			(self at: 'pair') @ {
				a.
				b } if: (a is: (DLAggregate count: { ((self at: 'p') @ { b }) })) ].
	self should: [ program check ] report: #( witness )
]

{ #category : 'tests' }
DLCheckerTest >> testVariableThatNothingBinds [

	program rule: [ :a :b |
			(self at: 'pair') @ {
				a.
				b } if: (self at: 'p') @ { a } ].
	self should: [ program check ] report: #( ungrounded )
]

{ #category : 'tests' }
DLCheckerTest >> testWrongNumberOfArguments [

	program rule: [ :a | (self at: 'p') @ { a } if: (self at: 'pair') @ { a } ].
	[
		program check.
		self fail ]
		on: DLProgramError
		do: [ :error | self assert: error messageText equals: 'pair has 2 columns, and here 1 arguments, in pair(a)' ]
]
