"
I test the arithmetic and the functions on text, on facts written as text.
"
Class {
	#name : 'DLFunctorTest',
	#superclass : 'DLTestCase',
	#category : 'Datalog-Tests-Rules',
	#package : 'Datalog-Tests',
	#tag : 'Rules'
}

{ #category : 'tests' }
DLFunctorTest >> assert: aString equals: aValue as: aTypeName [
	"The value of a term written as text, in words of 32 bits."

	program := DLProgram new.
	program
		wordSize: 32;
		addString: (String streamContents: [ :stream |
						 stream
							 nextPutAll: '.decl r(v:';
							 nextPutAll: aTypeName;
							 nextPutAll: ') r(';
							 nextPutAll: aString;
							 nextPutAll: ').' ]).
	self assert: 'r' gives: { { aValue } }
]

{ #category : 'tests' }
DLFunctorTest >> testDivisionGoesTowardsZero [

	self assert: '-7 / 2' equals: -3 as: 'number'.
	self assert: '-7 % 2' equals: -1 as: 'number'
]

{ #category : 'tests' }
DLFunctorTest >> testFloats [

	self assert: '1.5 + 2.25' equals: 3.75 as: 'float'.
	self assert: '7.0 / 2.0' equals: 3.5 as: 'float'.
	self assert: 'to_number(3.9)' equals: 3 as: 'number'.
	self assert: 'to_float(3)' equals: 3.0 as: 'float'
]

{ #category : 'tests' }
DLFunctorTest >> testLogicAndBits [

	self assert: '6 band 3' equals: 2 as: 'number'.
	self assert: '6 bor 3' equals: 7 as: 'number'.
	self assert: '6 bxor 3' equals: 5 as: 'number'.
	self assert: 'bnot 0' equals: -1 as: 'number'.
	self assert: '1 bshl 33' equals: 2 as: 'number'.
	self assert: '-1 bshru 28' equals: 15 as: 'number'.
	self assert: '-8 bshr 1' equals: -4 as: 'number'.
	self assert: '3 land 0' equals: 0 as: 'number'.
	self assert: '3 lor 0' equals: 1 as: 'number'.
	self assert: 'lnot 3' equals: 0 as: 'number'
]

{ #category : 'tests' }
DLFunctorTest >> testMatchAndContains [

	program addString: '.decl a(s:symbol)
.decl m(s:symbol)
.decl c(s:symbol)
a("abc"). a("abd"). a("xbc").
m(s) :- a(s), match("ab.*", s).
c(s) :- a(s), contains("bc", s).'.
	self assert: 'm' gives: #( #( 'abc' ) #( 'abd' ) ).
	self assert: 'c' gives: #( #( 'abc' ) #( 'xbc' ) )
]

{ #category : 'tests' }
DLFunctorTest >> testMeanOfNothing [

	program addString: '.decl a(n:float)
.decl m(n:float)
.decl s(n:float)
m(n) :- n = mean x : { a(x) }.
s(n) :- n = sum x : { a(x) }.'.
	self assert: 'm' gives: #(  ).
	self assert: 's' gives: { { 0.0 } }
]

{ #category : 'tests' }
DLFunctorTest >> testMinAndMax [

	self assert: 'max(3, 9, 5)' equals: 9 as: 'number'.
	self assert: 'min("b", "a")' equals: 'a' as: 'symbol'
]

{ #category : 'tests' }
DLFunctorTest >> testText [

	self assert: 'cat("a", "b", "c")' equals: 'abc' as: 'symbol'.
	self assert: 'substr("datalog", 4, 3)' equals: 'log' as: 'symbol'.
	self assert: 'strlen("four")' equals: 4 as: 'number'.
	self assert: 'to_number("12")' equals: 12 as: 'number'.
	self assert: 'to_string(12)' equals: '12' as: 'symbol'
]

{ #category : 'tests' }
DLFunctorTest >> testUnsignedWrapsAround [

	self assert: '4294967295u + 2u' equals: 1 as: 'unsigned'.
	self assert: '0u - 1u' equals: 4294967295 as: 'unsigned'
]

{ #category : 'tests' }
DLFunctorTest >> testWrongRegularExpressionMatchesNothing [

	#( '(' '[[::]]' ) do: [ :pattern |
			| wrong warned |
			warned := false.
			wrong := DLProgram fromString: '.decl a(s:symbol)
.decl m(s:symbol)
a("a").
m(s) :- a(s), match("' , pattern , '", s).'.
			[ self assertEmpty: (wrong ask: 'm(s)') ]
				on: DLWarning
				do: [ :warning |
						warned := true.
						warning resume ].
			self assert: warned ]
]
