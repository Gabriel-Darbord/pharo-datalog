"
I test the relations that are `inline`.
"
Class {
	#name : 'DLInlinerTest',
	#superclass : 'DLTestCase',
	#category : 'Datalog-Tests-Rules',
	#package : 'Datalog-Tests',
	#tag : 'Rules'
}

{ #category : 'tests' }
DLInlinerTest >> testExcludedByAPragma [

	self
		should: [
				program addString: '.pragma "inline-exclude" "b"
.decl a(x:number)
.decl b(x:number, y:number) inline
b(x, y) :- x != y.'.
				program check ]
		report: #( ungrounded ungrounded )
]

{ #category : 'tests' }
DLInlinerTest >> testNegatedInline [

	program addString: '.decl a(x:number)
.decl small(x:number) inline
.decl big(x:number)
a(1). a(5). a(9).
small(x) :- x < 4.
big(x) :- a(x), !small(x).'.
	self assert: 'big' gives: #( #( 5 ) #( 9 ) )
]

{ #category : 'tests' }
DLInlinerTest >> testOpenRelationCannotBeAsked [

	program addString: '.decl b(x:number, y:number) inline
b(x, y) :- x != y.'.
	self should: [ (program relationNamed: 'b') asArray ] raise: DLError
]

{ #category : 'tests' }
DLInlinerTest >> testRulesTakeThePlaceOfTheName [

	program addString: '.decl a(x:number)
.decl differ(x:number, y:number) inline
.decl c(x:number, y:number)
a(1). a(2).
differ(x, y) :- x != y.
c(x, y) :- a(x), a(y), differ(x, y).'.
	self assert: 'c' gives: #( #( 1 2 ) #( 2 1 ) )
]

{ #category : 'tests' }
DLInlinerTest >> testWrongNumberOfArgumentsInAHead [

	program := DLProgram fromString: '.decl near(a:number, b:number) inline
.decl p(a:number, b:number)
near(a) :- true.
p(1, 2) :- !near(1, 2).'.
	self
		assert: ([
				 program check.
				 #(  ) ]
				 on: DLProgramError
				 do: [ :error | error problems collect: [ :each | each kind ] as: Set ])
		equals: #( arity ) asSet
]
