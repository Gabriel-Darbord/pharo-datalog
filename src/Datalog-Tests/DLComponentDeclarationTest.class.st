"
I test `.comp` and `.init`: the names, the parameters, what a component inherits, and the errors.
"
Class {
	#name : 'DLComponentDeclarationTest',
	#superclass : 'DLTestCase',
	#category : 'Datalog-Tests-Rules',
	#package : 'Datalog-Tests',
	#tag : 'Rules'
}

{ #category : 'tests' }
DLComponentDeclarationTest >> graph [

	^ '.comp Graph<T> {
	.decl edge(a: T, b: T)
	.decl path(a: T, b: T) overridable
	path(a, b) :- edge(a, b).
	path(a, c) :- path(a, b), edge(b, c).
}
'
]

{ #category : 'tests' }
DLComponentDeclarationTest >> should: aBlock say: someStrings [
	"The problems of the program, as they are printed."

	| texts |
	texts := [
		         aBlock value.
		         #(  ) ]
		         on: DLProgramError
		         do: [ :error | error problems collect: [ :each | each printString ] as: Array ].
	self assertCollection: texts hasSameElements: someStrings
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testAComponentIsAParameter [

	program addString: '.comp One { .decl p(x: number) p(1). }
.comp Two { .decl p(x: number) p(2). }
.comp Use<C> { .init part = C .decl q(x: number) q(x) :- part.p(x). }
.init one = Use<One>
.init two = Use<Two>'.
	self assert: 'one.q' gives: #( #( 1 ) ).
	self assert: 'two.q' gives: #( #( 2 ) )
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testATypeOfTheProgramIsAParameter [

	program addString: '.type Pair = [ a: number, b: number ]
' , self graph , '.init pairs = Graph<Pair>
pairs.edge([1, 2], [3, 4]).'.
	self assert: (program holds: 'pairs.path([1, 2], [_, 4])')
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testAnotherTextMakesInstances [

	program addString: self graph.
	program addString: '.init calls = Graph<number>
calls.edge(1, 2).'.
	self assert: 'calls.path' gives: #( #( 1 2 ) )
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testChanges [

	| edge |
	program addString: self graph , '.init calls = Graph<symbol>'.
	edge := program relationNamed: 'calls.edge'.
	edge addAll: #( #( 'a' 'b' ) #( 'b' 'c' ) ).
	self assertCollection: (program ask: 'calls.path("a", x)') hasSameElements: #( 'b' 'c' ).
	edge remove: #( 'a' 'b' ).
	self assertEmpty: (program ask: 'calls.path("a", x)')
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testComponentInItself [

	self
		should: [
				program addString: '.comp A { .init a = A }
.init a = A' ]
		report: #( component ).
	self assertEmpty: program relations
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testComponentsThatInheritFromEachOther [

	self
		should: [
				program addString: '.comp A : B { .init x = C }
.comp B : A { }
.init a = A' ]
		say: #( 'line 1, column 1: The component A inherits from itself' 'line 1, column 15: There is no component C'
			   'line 2, column 1: The component B inherits from itself' )
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testEndlessInstances [
	"The text is short, and asks for more instances than there are atoms."

	| text |
	text := String streamContents: [ :stream |
			        stream nextPutAll: '.comp A0 { }'.
			        1 to: 60 do: [ :each |
					        stream << '.comp A' << each printString << ' { .init a = A' << (each - 1) printString << ' .init b = A'
					        << (each - 1) printString << ' }' ].
			        stream nextPutAll: '.init a = A60' ].
	self should: [ program addString: text ] report: #( component )
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testErrorNamesTheInstance [

	program addString: '.comp A<T> {
	.decl p(x: T)
	p(x) :- x = 1.
	p(y) :- q(y).
}
.init a = A<number>
.init b = A<symbol>'.
	self
		should: [ program check ]
		say:
			#( 'line 4, column 10, in the instance a: There is no relation q'
			   'line 4, column 10, in the instance b: There is no relation q'
			   'line 3, column 4, in the instance b: x is used with types that exclude each other'
			   'line 3, column 14, in the instance b: 1 has no type that fits here' )
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testInheritance [

	program addString: self graph , '.comp Undirected<N> : Graph<N> { edge(a, b) :- edge(b, a). }
.init roads = Undirected<symbol>
roads.edge("a", "b").'.
	self assert: 'roads.path' gives: #( #( 'a' 'b' ) #( 'b' 'a' ) #( 'a' 'a' ) #( 'b' 'b' ) )
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testInstancesInAnInstance [

	program addString: self graph , '.comp Net<N> {
	.init inner = Graph<N>
	.decl link(a: N, b: N)
	inner.edge(a, b) :- link(a, b).
}
.init net = Net<number>
net.link(1, 2). net.link(2, 3).'.
	self assert: 'net.inner.path' gives: #( #( 1 2 ) #( 2 3 ) #( 1 3 ) )
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testMissingComponents [

	self
		should: [
				program addString: '.comp A<T> : B { }
.init a = A' ]
		say: #( 'line 1, column 1: There is no component B' 'line 2, column 1: The component A has 1 parameters, not 0' )
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testMissingParameterOfAnInstance [
	"What the parameter stands for is known only in the instance."

	self
		should: [
				program addString: '.comp A<T> { .init x = T }
.init a = A<Nothing>' ]
		say: #( 'line 1, column 14, in the instance a.x: There is no component Nothing' )
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testNamesAreFoundFromTheInsideOut [

	program addString: '.decl p(x: number)
.decl q(x: number)
.comp Inner { .decl p(x: number) p(x) :- q(x). }
.comp Outer { .decl q(x: number) .init inner = Inner q(1). }
.init outer = Outer
q(2). p(3).'.
	self assert: 'outer.inner.p' gives: #( #( 1 ) ).
	self assert: 'p' gives: #( #( 3 ) )
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testNamesThatAreTaken [

	self
		should: [
				program addString: '.decl a(x: number)
.comp a { }
.comp b { }
.init b = b' ]
		report: #( redefinition redefinition )
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testOverride [
	"The rules of the component above are left out, and the relation stays."

	program addString: self graph , '.comp Short<N> : Graph<N> {
	.override path
	path(a, b) :- edge(a, b).
}
.init roads = Short<number>
roads.edge(1, 2). roads.edge(2, 3).'.
	self assert: 'roads.path' gives: #( #( 1 2 ) #( 2 3 ) )
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testParameters [

	program addString: self graph , '.init calls = Graph<symbol>
.init next = Graph<number>
calls.edge("a", "b"). calls.edge("b", "c").
next.edge(1, 2).'.
	self assert: 'calls.path' gives: #( #( 'a' 'b' ) #( 'b' 'c' ) #( 'a' 'c' ) ).
	self assert: 'next.path' gives: #( #( 1 2 ) )
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testProofNamesTheInstance [

	program addString: self graph , '.init calls = Graph<symbol>
calls.edge("a", "b"). calls.edge("b", "c").'.
	self assert: (program why: 'calls.path("a", "c")') text equals: 'calls.path("a", "c")
  by calls.path(a, c) :- calls.path(a, b), calls.edge(b, c).
    calls.path("a", "b")
      by calls.path(a, b) :- calls.edge(a, b).
        calls.edge("a", "b"): given
    calls.edge("b", "c"): given'
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testRepeatedDirectives [
	"In a component a second `.input` of a relation is an error. A second `.output` is not, and neither is one outside, as in Souffle."

	self should: [ program addString: '.comp C { .decl a(x: number) .input a .input a } .init c = C' ] report: #( redefinition ).
	program addString: '.comp C { .decl a(x: number) .output a .output a } .init c = C'.
	program addString: '.decl b(x: number) .input b .input b'.
	self assert: program relations size equals: 2
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testTypesInAComponent [
	"Each instance has types of its own, and branches too."

	program addString: '.comp Shapes { .type Shape = Circle { r: number } | Point {}
.decl shape(s: Shape)
shape($Circle(1)). shape($Point()). }
.init a = Shapes
.init b = Shapes'.
	self assert: ((program relationNamed: 'a.shape') includes: { ('a.Circle' -> #( 1 )) }).
	self assert: (program holds: 'b.shape($b.Point())')
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testUnfinishedComponent [

	self should: [ program addString: '.comp A { .decl p(x: number)' ] report: #( syntax ).
	self should: [ program addString: '.override p' ] report: #( syntax )
]

{ #category : 'tests' }
DLComponentDeclarationTest >> testWrongOverrides [

	self
		should: [
				program addString: '.comp A { .decl p(x: number) }
.comp B : A { .override p }
.comp C { .decl q(x: number) overridable
.override q }' ]
		say: #( 'line 2, column 1: The relation p of the component A is not declared `overridable`'
			   'line 3, column 1: The component C declares q itself, and cannot override it' )
]
