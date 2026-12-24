"
I test the rules written as text.
"
Class {
	#name : 'DLParserTest',
	#superclass : 'DLTestCase',
	#category : 'Datalog-Tests-Text',
	#package : 'Datalog-Tests',
	#tag : 'Text'
}

{ #category : 'tests' }
DLParserTest >> should: aString reportAt: someAssociations [
	"Associations between the kind of a problem and its line and column."

	| problems |
	problems := [
		            (DLProgram fromString: aString) check.
		            #(  ) ]
		            on: DLProgramError
		            do: [ :error | error problems ].
	self
		assert: (problems collect: [ :each | each kind -> (each place line @ each place column) ] as: Array)
		equals: someAssociations
]

{ #category : 'tests' }
DLParserTest >> testAddress [

	program addString: '.decl a(n:number)
a(127.0.0.1). a(255.255.255.255).'.
	self assert: 'a' gives: #( #( 2130706433 ) #( -1 ) )
]

{ #category : 'tests' }
DLParserTest >> testAggregateWithoutBody [

	self
		should: '.decl a(n:number)
a(n) :- a(m), n = count(m, 1).'
		reportAt: { (#syntax -> (2 @ 19)) }
]

{ #category : 'tests' }
DLParserTest >> testAggregates [

	program addString: '.decl b(x:symbol, n:number)
.decl r(k:symbol, n:number)
b("x", 1). b("x", 5). b("y", 3).
r("count", n) :- n = count : { b(_, _) }.
r("sum", n) :- n = sum v : { b(_, v) }.
r("max", n) :- n = max v : { b(_, v) }.
r("min", n) :- n = min v : b(_, v).
r(x, n) :- b(x, _), n = count : { b(x, _) }.'.
	self assert: 'r' gives: #( #( 'count' 3 ) #( 'sum' 9 ) #( 'max' 5 ) #( 'min' 1 ) #( 'x' 2 ) #( 'y' 1 ) )
]

{ #category : 'tests' }
DLParserTest >> testCommentsAreSkipped [

	program addString: '// one
.decl a(n:number) /* two
 lines */ a(1). // the end'.
	self assert: 'a' gives: #( #( 1 ) )
]

{ #category : 'tests' }
DLParserTest >> testDisjunction [

	program addString: '.decl a(n:number)
.decl b(n:number)
a(1). a(2). a(3).
b(x) :- a(x), (x = 1 ; x > 2).'.
	self assert: 'b' gives: #( #( 1 ) #( 3 ) )
]

{ #category : 'tests' }
DLParserTest >> testExampleOfTheReadme [

	program addString: '.decl sends(a:symbol, b:symbol)
.decl method(m:symbol)
.decl reaches(a:symbol, b:symbol)
.decl unreached(m:symbol)
method("start"). method("one"). method("two"). method("alone").
sends("start", "one"). sends("one", "two"). sends("two", "one").
reaches(a, b) :- sends(a, b).
reaches(a, c) :- reaches(a, b), sends(b, c).
unreached(m) :- method(m), !reaches("start", m).'.
	self assert: 'unreached' gives: #( #( 'start' ) #( 'alone' ) )
]

{ #category : 'tests' }
DLParserTest >> testFloatsWithoutDigits [
	"A NaN is different from itself, but a relation has it once."

	program addString: '.decl a(x: symbol, y: float)
a("inf", to_float("inf")). a("-inf", to_float("-Infinity")). a("nan", to_float("NaN")). a("nan", 0.0 / 0.0).
.decl b(x: symbol, y: symbol)
b(x, y) :- a(x, v), a(y, w), v != w.
.decl c(x: symbol)
c(x) :- a(x, v), a(x, w), v = w.
.decl d(x: symbol)
d(to_string(v)) :- a(_, v).'.
	self assert: (program relationNamed: 'a') size equals: 3.
	self
		assert: 'b'
		gives: #( #( inf '-inf' ) #( inf nan ) #( '-inf' inf ) #( '-inf' nan ) #( nan inf ) #( nan '-inf' ) #( nan nan ) ).
	self assert: 'c' gives: #( #( inf ) #( '-inf' ) #( nan ) ).
	self assert: 'd' gives: #( #( inf ) #( '-inf' ) #( nan ) )
]

{ #category : 'tests' }
DLParserTest >> testPlaceOfAProblem [

	self
		should: '.decl a(n:number)
.decl b(n:number, m:number)
b(x, y) :- a(x).
b(x, x) :- a(x, x),
  c(x).'
		reportAt: {
				(#arity -> (4 @ 12)).
				(#undefinedRelation -> (5 @ 3)).
				(#ungrounded -> (3 @ 6)) }
]

{ #category : 'tests' }
DLParserTest >> testPlaceOfASyntaxError [

	self
		should: '.decl a(n:number)
a(1) a(2).'
		reportAt: { (#syntax -> (2 @ 6)) }
]

{ #category : 'tests' }
DLParserTest >> testPrecedence [

	program addString: '.decl r(n:number)
r(1 + 2 * 3). r((1 + 2) * 30). r(2 ^ 3 ^ 2). r(-2 + 10 - 3 - 2). r(1 bor 6 band 3).'.
	self assert: 'r' gives: #( #( 7 ) #( 90 ) #( 512 ) #( 3 ) )
]

{ #category : 'tests' }
DLParserTest >> testQuotedText [

	program addString: '.decl a(s:symbol)
a("a \"b\""). a("one\ttwo").'.
	self assert: 'a' gives: {
			{ 'a "b"' }.
			{ ('one' , String tab , 'two') } }
]

{ #category : 'tests' }
DLParserTest >> testSameRulesAsTextAndAsObjects [

	| other |
	program addString: '.decl sends(a:symbol, b:symbol)
.decl reaches(a:symbol, b:symbol)
reaches(a, c) :- reaches(a, b), sends(b, c), a != c.'.
	other := DLProgram new.
	other relation: 'sends' columns: #( a b ).
	other relation: 'reaches' columns: #( a b ).
	other rule: [ :a :b :c |
			(other relationNamed: 'reaches') @ {
				a.
				c } if: {
					((other relationNamed: 'reaches') @ {
						 a.
						 b }).
					((other relationNamed: 'sends') @ {
						 b.
						 c }).
					(a isNot: c) } ].
	self assert: program rules first printString equals: other rules first printString.
	self assert: program rules first printString equals: 'reaches(a, c) :- reaches(a, b), sends(b, c), a != c.'
]

{ #category : 'tests' }
DLParserTest >> testSeveralHeads [

	program addString: '.decl a(n:number)
.decl b(n:number)
.decl c(n:number)
a(1).
b(x), c(x + 1) :- a(x).'.
	self assert: 'b' gives: #( #( 1 ) ).
	self assert: 'c' gives: #( #( 2 ) )
]

{ #category : 'tests' }
DLParserTest >> testSizeLimitWithoutNumber [

	#( '.limitsize a' '.limitsize a(n=x)' ) do: [ :directive |
		self should: [ (DLProgram fromString: '.decl a(n:number) ' , directive) check ] report: #( syntax ) ]
]

{ #category : 'tests' }
DLParserTest >> testUnknownWayToWrite [

	self should: [ (DLProgram fromString: '.decl a(n:number) .output a(IO=2)') check ] report: #( unsupported )
]

{ #category : 'tests' }
DLParserTest >> testUnsupportedWords [

	self should: '.functor f(a:number):number' reportAt: { (#unsupported -> (1 @ 10)) }.
	self should: '.lattice L<> { }' reportAt: { (#unsupported -> (1 @ 10)) }
]
