"
I test the types with several branches: how a rule makes a value and takes it apart, and how a user of Pharo puts one in and gets it out.
"
Class {
	#name : 'DLSumTypeTest',
	#superclass : 'DLTestCase',
	#category : 'Datalog-Tests-Rules',
	#package : 'Datalog-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
DLSumTypeTest >> shapes [

	program addString: '.type Shape = Circle { radius: number } | Box { width: number, height: number } | Nothing {}
.decl shape(s: Shape)
'.
	^ program relationNamed: 'shape'
]

{ #category : 'tests' }
DLSumTypeTest >> testInAndOut [

	| shape found |
	shape := self shapes.
	shape
		add: { ('Circle' -> #( 3 )) };
		add: { ('Box' -> {
					 ('width' -> 1).
					 ('height' -> 2) } asDictionary) };
		add: #( 'Nothing' ).
	found := shape asArray collect: [ :each | each first tag -> each first asArray ].
	self assertCollection: found hasSameElements: {
			('Circle' -> #( 3 )).
			('Box' -> #( 1 2 )).
			('Nothing' -> #(  )) }
]

{ #category : 'tests' }
DLSumTypeTest >> testMadeAndTakenApart [

	self shapes.
	program addString: 'shape($Circle(3)). shape($Box(2, 4)). shape($Nothing()).
shape($Box(h, w)) :- shape($Box(w, h)).
.decl area(s: Shape, a: number)
area(s, 3 * r * r) :- shape(s), s = $Circle(r).
area($Box(w, h), w * h) :- shape($Box(w, h)).
area($Nothing(), 0).'.
	self
		assertCollection: ((program relationNamed: 'area') asArray collect: [ :each | each first printString -> each second ])
		hasSameElements: {
				('$Circle(3)' -> 27).
				('$Box(2, 4)' -> 8).
				('$Box(4, 2)' -> 8).
				('$Nothing()' -> 0) }
]

{ #category : 'tests' }
DLSumTypeTest >> testProblems [

	{
		('.type T = A { x: number } | A { x: symbol }' -> #( branch branch )).
		('.type T = A { x: Q }' -> #( undefinedType )).
		('.type T = A { x: number } .decl t(x: T) t($B(1)).' -> #( type )).
		('.type T = A { x: number } .decl t(x: T) t($A(1, 2)).' -> #( type )).
		('.type T = A { x: number } .decl t(x: T) t($A("one")).' -> #( type )).
		('.type T = A { x: number } .decl t(x: T) t(nil).' -> #( type )).
		('.type T = A { x: number } .decl t(x: number) t($A(1)).' -> #( type )) } do: [ :each |
			self setUp.
			self
				should: [
						program
							addString: each key;
							check ]
				report: each value ]
]

{ #category : 'tests' }
DLSumTypeTest >> testRulesInPharo [

	| shape width |
	program type: 'Shape' branches: {
			('Circle' -> { ('radius' -> 'number') }).
			('Box' -> {
				 ('width' -> 'number').
				 ('height' -> 'number') }) }.
	shape := program relation: 'shape' columns: { (#s -> 'Shape') }.
	width := program relation: 'width' columns: { (#n -> 'number') }.
	shape
		add: { ('Circle' -> #( 3 )) };
		add: { ('Box' -> #( 1 2 )) }.
	program rule: [ :w |
			width @ { w } if: shape @ { (DLTerm branch: 'Box' with: {
						 w.
						 DLTerm any }) } ].
	self assert: 'width' gives: #( #( 1 ) )
]

{ #category : 'tests' }
DLSumTypeTest >> testTrees [

	program addString: '.type Tree = Leaf { value: number } | Node { left: Tree, right: Tree }
.decl tree(t: Tree)
tree($Node($Node($Leaf(1), $Leaf(2)), $Leaf(3))).
tree(l), tree(r) :- tree($Node(l, r)).
.decl value(t: Tree, n: number)
value(t, v) :- tree(t), t = $Leaf(v).
value(t, a + b) :- tree(t), t = $Node(l, r), value(l, a), value(r, b).
.decl total(n: number)
total(n) :- n = max m : { value(_, m) }.'.
	self assert: 'total' gives: #( #( 6 ) )
]

{ #category : 'tests' }
DLSumTypeTest >> testWrongValues [

	| shape |
	shape := self shapes.
	{
		nil.
		1.
		'Circle'.
		'Triangle'.
		#( 1 ).
		('Circle' -> #( 1 2 )).
		('Circle' -> #( 'one' )).
		('Triangle' -> #( 1 )) } do: [ :each | self should: [ shape add: { each } ] raise: DLError ]
]
