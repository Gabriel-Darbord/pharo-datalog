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
