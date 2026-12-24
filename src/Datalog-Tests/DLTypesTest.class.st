"
I test the types: what is declared, what is learned from the rules, and what is refused.
"
Class {
	#name : 'DLTypesTest',
	#superclass : 'DLTestCase',
	#category : 'Datalog-Tests-Rules',
	#package : 'Datalog-Tests',
	#tag : 'Rules'
}

{ #category : 'asserting' }
DLTypesTest >> should: aString report: someKinds [

	self should: [ (DLProgram fromString: aString) check ] reportKinds: someKinds
]

{ #category : 'tests' }
DLTypesTest >> should: aBlock reportKinds: someKinds [

	super should: aBlock report: someKinds
]

{ #category : 'tests' }
DLTypesTest >> testBaseDoesNotGoIntoItsSubset [

	self
		should: '.type Id <: number
.decl a(n:Id)
.decl b(n:number)
a(x) :- b(x).'
		report: #( type )
]

{ #category : 'tests' }
DLTypesTest >> testCastIsAccepted [

	self
		should: '.decl a(n:number)
.decl b(s:symbol)
b(as(x, symbol)) :- a(x).'
		report: #(  )
]

{ #category : 'tests' }
DLTypesTest >> testCircularType [

	self
		should: '.type A = B
.type B = A | B'
		report: #( circularType circularType )
]

{ #category : 'tests' }
DLTypesTest >> testColumnsWithoutATypeTakeAnything [

	program relation: 'a' columns: #( one ).
	(program relationNamed: 'a')
		add: #( 1 );
		add: #( 'one' );
		add: { (3 @ 4) }.
	program check.
	self assert: (program relationNamed: 'a') size equals: 3
]

{ #category : 'tests' }
DLTypesTest >> testNumberIsNoText [

	self
		should: '.decl a(n:number)
.decl b(s:symbol)
b(x) :- a(x).'
		report: #( type )
]

{ #category : 'tests' }
DLTypesTest >> testSubsetGoesIntoItsBase [

	self
		should: '.type Id <: number
.decl a(n:Id)
.decl b(n:number)
b(x) :- a(x).'
		report: #(  )
]

{ #category : 'tests' }
DLTypesTest >> testTwoSubsetsExcludeEachOther [

	self
		should: '.type Id <: number
.type Size <: number
.decl a(n:Id)
.decl b(n:Size)
.decl c(n:number)
c(x) :- a(x), b(x).'
		report: #( type )
]

{ #category : 'tests' }
DLTypesTest >> testTypesInPharo [

	program type: 'Id' subtypeOf: 'number'.
	program relation: 'a' columns: { ('n' -> 'Id') }.
	program relation: 'b' columns: { ('s' -> 'symbol') }.
	program rule: [ :x | (program relationNamed: 'b') @ { x } if: (program relationNamed: 'a') @ { x } ].
	self should: [ program check ] reportKinds: #( type )
]

{ #category : 'tests' }
DLTypesTest >> testUndefinedType [

	self should: '.decl a(n:Nothing)' report: #( undefinedType )
]

{ #category : 'tests' }
DLTypesTest >> testUnionInPharo [

	program type: 'Small' subtypeOf: 'number'.
	program type: 'Big' subtypeOf: 'number'.
	program type: 'Any' unionOf: #( 'Small' 'Big' ).
	program relation: 'small' columns: { ('n' -> 'Small') }.
	program relation: 'any' columns: { ('n' -> 'Any') }.
	program rule: [ :n | (program relationNamed: 'any') @ { n } if: (program relationNamed: 'small') @ { n } ].
	(program relationNamed: 'small') add: #( 1 ).
	self assert: 'any' gives: #( #( 1 ) )
]

{ #category : 'tests' }
DLTypesTest >> testUnionOfMixedKinds [

	self should: '.type U = number | symbol' report: #( mixedUnion )
]

{ #category : 'tests' }
DLTypesTest >> testWordSize [

	program wordSize: 32.
	program addString: '.decl r(n:number)
r(2147483647 + 1).'.
	self assert: 'r' gives: #( #( -2147483648 ) )
]
