"
I test records and `nil`: their types, how a rule makes one and takes one apart, and how a user of Pharo puts them in and gets them out.
"
Class {
	#name : 'DLRecordTest',
	#superclass : 'DLTestCase',
	#category : 'Datalog-Tests-Rules',
	#package : 'Datalog-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
DLRecordTest >> lists [
	"Give the program a type of lists and a relation of them."

	program addString: '.type List = [ head: number, tail: List ]
.decl list(l: List)
'.
	^ program relationNamed: 'list'
]

{ #category : 'tests' }
DLRecordTest >> testALongList [
	"Neither a hash, nor a comparison, nor a printout may need a level of the stack for each record that they cannot have."

	| list |
	list := self lists.
	program addString: 'list(nil).
list([n + 1, l]) :- list(l), l = [n, _], n < 10000.
list([1, nil]).'.
	self assert: list size equals: 10001.
	self assert:
		(list asArray detectMax: [ :each | each first ifNil: [ 0 ] ifNotNil: [ :record | record at: 1 ] ]) first printString size
		> 10000
]

{ #category : 'tests' }
DLRecordTest >> testARecordGoesBackIn [
	"What comes out of a program can go into another one."

	| list record other |
	list := self lists.
	list add: #( #( 1 #( 2 nil ) ) ).
	record := list asArray first first.
	self assert: (list includes: { record }).
	other := DLProgram new.
	program := other.
	self lists add: { record }.
	self assert: 'list' gives: { { record } }
]

{ #category : 'tests' }
DLRecordTest >> testARecordIsRemoved [

	| list |
	list := self lists.
	program addString: '.decl head(n: number)
head(h) :- list([h, _]).'.
	list add: #( #( 1 nil ) ).
	list add: #( #( 2 nil ) ).
	self assert: 'head' gives: #( #( 1 ) #( 2 ) ).
	list remove: #( #( 1 nil ) ).
	self assert: 'head' gives: #( #( 2 ) )
]

{ #category : 'tests' }
DLRecordTest >> testAnArrayInItself [

	| list endless |
	list := self lists.
	endless := Array with: 1 with: nil.
	endless at: 2 put: endless.
	self should: [ list add: { endless } ] raise: DLError
]

{ #category : 'tests' }
DLRecordTest >> testArraysAreRecords [

	| list |
	list := self lists.
	list add: #( #( 1 #( 2 nil ) ) ).
	list add: { nil }.
	self
		assertCollection: (list asArray collect: [ :each | each first ifNotNil: [ :record | record asNestedArray ] ])
		hasSameElements: {
				nil.
				#( 1 #( 2 nil ) ) }
]

{ #category : 'tests' }
DLRecordTest >> testDictionariesAreRecords [

	| list record |
	list := self lists.
	list add: { {
			('head' -> 1).
			('tail' -> nil) } asDictionary }.
	record := list asArray first first.
	self assert: (record at: 1) equals: 1.
	self assert: (record at: 2) isNil.
	self assert: (record into: [ :head :tail | head ]) equals: 1
]

{ #category : 'tests' }
DLRecordTest >> testInline [

	self lists.
	program addString: '.decl cons(h: number, t: List, l: List) inline
cons(h, t, [h, t]) :- h > 0.
.decl tail(t: List)
list([1, [2, nil]]).
tail(t) :- list(l), cons(1, t, l).'.
	self assert: (program relationNamed: 'tail') asArray first first asNestedArray equals: #( 2 nil )
]

{ #category : 'tests' }
DLRecordTest >> testMadeAndTakenApart [

	self lists.
	program addString: '.decl length(l: List, n: number)
list([1, [2, [3, nil]]]).
list(t) :- list([_, t]).
length(nil, 0).
length(l, n + 1) :- list(l), l = [_, t], length(t, n).
.decl longest(l: List)
longest(l) :- length(l, m), m = max n : { length(_, n) }.
.decl doubled(l: List)
doubled([2 * h, l]) :- list(l), l = [h, _], h > 1.'.
	self assertCollection: ((program relationNamed: 'length') asArray collect: [ :each | each second ]) hasSameElements: #( 0 1 2 3 ).
	self assert: (program relationNamed: 'longest') asArray first first asNestedArray equals: #( 1 #( 2 #( 3 nil ) ) ).
	self
		assertCollection: ((program relationNamed: 'doubled') asArray collect: [ :each | each first asNestedArray ])
		hasSameElements: {
				#( 4 #( 2 #( 3 nil ) ) ).
				#( 6 #( 3 nil ) ) }
]

{ #category : 'tests' }
DLRecordTest >> testNilHasNothingInIt [

	self lists.
	program addString: '.decl head(n: number)
list(nil).
head(h) :- list(l), l = [h, _].
.decl empty(n: number)
empty(1) :- list(l), l = nil.'.
	self assert: 'head' gives: #(  ).
	self assert: 'empty' gives: #( #( 1 ) )
]

{ #category : 'tests' }
DLRecordTest >> testProblems [

	{
		('.type P = [ a: number, a: number ]' -> #( redefinition )).
		('.type P = [ a: Q ]' -> #( undefinedType )).
		('.type P = [ a: number ] .type Q = P | number' -> #( mixedUnion )).
		('.type P = [ a: number ] .type Q <: P' -> #( subsetOfUnion )).
		('.type P = [ a: number ] .decl p(x: P) p([1, 2]).' -> #( type type type )).
		('.type P = [ a: number ] .decl p(x: P) p(["one"]).' -> #( type )).
		('.decl p(x: number) p(nil).' -> #( type )).
		('.type P = [ a: number ] .decl p(x: P) .decl q(x: P) q(x) :- p(x), x < x.' -> #( type )).
		('.type P = [ a: number, b: P ] .decl p(x: P) p(x) :- p(y), x = [1, _].' -> #( ungrounded ungrounded )) } do: [ :each |
			self setUp.
			self
				should: [
						program
							addString: each key;
							check ]
				report: each value ]
]

{ #category : 'tests' }
DLRecordTest >> testProofs [

	self lists.
	program addString: 'list([1, [2, nil]]).
list(t) :- list([_, t]).'.
	self assert: ((program relationNamed: 'list') why: #( #( 2 nil ) )) printString equals: 'list([2, nil])
  by list(t) :- list([_, t]).
    list([1, [2, nil]]): given
    [1, [2, nil]] = [_, [2, nil]]'
]

{ #category : 'tests' }
DLRecordTest >> testQuestions [

	| list |
	list := self lists.
	list addAll: #( #( #( 1 nil ) ) #( #( 2 nil ) ) #( nil ) ).
	self assertCollection: (program ask: 'list([x, nil])') asArray hasSameElements: #( 1 2 ).
	self assert: (program holds: 'list([2, nil])').
	self assert: (list includes: #( #( 1 nil ) )).
	self deny: (list includes: #( #( 3 nil ) ))
]

{ #category : 'tests' }
DLRecordTest >> testRecordsInAnyColumn [
	"A column without a type takes a record as any other object."

	program addString: '.decl pair(p)
.decl first(x)
pair([1, "one"]).
pair([2, [3, nil]]).
pair(3).
first(x) :- pair([x, _]).'.
	self assert: 'first' gives: #( #( 1 ) #( 2 ) )
]

{ #category : 'tests' }
DLRecordTest >> testRecordsOnlyToCompare [
	"They need no type, and each value is compared with the one in its place."

	program addString: '.decl p(x: number, y: number)
p(1, 2). p(2, 2). p(3, 1).
.decl same(x: number)
same(x) :- p(x, y), [x, 2] = [y, y].
.decl other(x: number)
other(x) :- p(x, y), [x, y] != [1, 2].
.decl named(z: number)
named(z) :- p(x, y), r = [x, y], r = [3, z].'.
	self assert: 'same' gives: #( #( 2 ) ).
	self assert: 'other' gives: #( #( 2 ) #( 3 ) ).
	self assert: 'named' gives: #( #( 1 ) )
]

{ #category : 'tests' }
DLRecordTest >> testRecordsTakenApartEnd [
	"A rule that only opens records ends by itself, so no limit counts its facts. One that makes a record with its own is counted."

	self lists.
	program
		addString: 'list([3, [2, [1, nil]]]). list(l) :- list([_, l]).';
		growthLimit: 1.
	self assert: (program relationNamed: 'list') size equals: 4.
	program addString: 'list([n, l]) :- list([_, l]), list([n, _]).'.
	self should: [ program compute ] raise: DLGrowthError
]

{ #category : 'tests' }
DLRecordTest >> testRecordsWithoutEnd [

	self lists.
	program
		addString: 'list(nil). list([1, l]) :- list(l).';
		growthLimit: 1000.
	self should: [ program compute ] raise: DLGrowthError
]

{ #category : 'tests' }
DLRecordTest >> testRulesInPharo [

	| list head |
	program type: 'List' recordOf: {
			('head' -> 'number').
			('tail' -> 'List') }.
	list := program relation: 'list' columns: { (#l -> 'List') }.
	head := program relation: 'head' columns: { (#n -> 'number') }.
	list add: #( #( 1 #( 2 nil ) ) ).
	program rule: [ :h :t |
			list @ { t } if: list @ { (DLTerm record: {
						 h.
						 t }) } ].
	program rule: [ :h |
			head @ { h } if: list @ { (DLTerm record: {
						 h.
						 DLTerm any }) } ].
	self assert: 'head' gives: #( #( 1 ) #( 2 ) )
]

{ #category : 'tests' }
DLRecordTest >> testTheSameArrayTwice [
	"It is not in itself."

	| tree leaf |
	program addString: '.type Tree = [ left: Tree, right: Tree ]
.decl tree(t: Tree)'.
	tree := program relationNamed: 'tree'.
	leaf := #( nil nil ).
	tree add: { {
			leaf.
			leaf } }.
	self assert: tree asArray first first asNestedArray equals: #( #( nil nil ) #( nil nil ) )
]

{ #category : 'tests' }
DLRecordTest >> testWrongValues [

	| list |
	list := self lists.
	{
		#( #( 1 ) ).
		#( #( 1 2 ) ).
		#( #( 'one' nil ) ).
		#( 1 ).
		#( 'one' ).
		#( #( 1 nil nil ) ) } do: [ :each | self should: [ list add: each ] raise: DLError ]
]
