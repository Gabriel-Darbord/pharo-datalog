"
I test the files that a program includes, and the lines that begin with `#`. The files are in memory, but for the links.
"
Class {
	#name : 'DLSourceReaderTest',
	#superclass : 'DLTestCase',
	#instVars : [
		'folder'
	],
	#category : 'Datalog-Tests-Text',
	#package : 'Datalog-Tests',
	#tag : 'Text'
}

{ #category : 'helpers' }
DLSourceReaderTest >> file: aName says: aString [

	| file |
	file := (folder resolve: aName) canonicalize.
	file parent ensureCreateDirectory.
	file writeStreamDo: [ :stream | stream nextPutAll: aString ]
]

{ #category : 'helpers' }
DLSourceReaderTest >> read: aString [
	"The words, with a space between them."

	| tokens |
	tokens := (DLSourceReader
		           on: aString
		           file: nil
		           folders: { folder }
		           wordSize: 32) tokens.
	^ ' ' join: (tokens allButLast collect: [ :each | each text ])
]

{ #category : 'running' }
DLSourceReaderTest >> setUp [

	super setUp.
	folder := FileSystem memory root / 'given'
]

{ #category : 'helpers' }
DLSourceReaderTest >> should: aString refuse: aSymbol saying: aText [

	self should: [ self read: aString ] raise: DLProgramError withExceptionDo: [ :error |
			self assert: (error problems collect: [ :each | each kind ] as: Array) equals: { aSymbol }.
			self assert: error messageText equals: aText ]
]

{ #category : 'tests - files' }
DLSourceReaderTest >> testAFileComesInThePlaceOfItsName [

	self file: 'one.dl' says: 'b. c.'.
	self assert: (self read: 'a. .include "one.dl" d.') equals: 'a . b . c . d .'
]

{ #category : 'tests - files' }
DLSourceReaderTest >> testAFileIsLookedForBesideTheOneThatIncludesIt [

	self file: 'below/one.dl' says: '.include "two.dl"'.
	self file: 'below/two.dl' says: 'two.'.
	self assert: (self read: '.include "below/one.dl"') equals: 'two .'
]

{ #category : 'tests - files' }
DLSourceReaderTest >> testAFileThatIncludesItselfHasAnEnd [

	self file: 'one.dl' says: '.include "one.dl"'.
	self
		should: '.include "one.dl"'
		refuse: #include
		saying: 'one.dl, line 1, column 10: The program includes more than 1000 files. Does one include itself?'
]

{ #category : 'tests - macros' }
DLSourceReaderTest >> testAMacroOfOneName [

	self
		assert: (self read: '#define HOMER ["Homer", 742]
p(HOMER). "HOMER" // HOMER
#undef HOMER
HOMER')
		equals: 'p ( [ "Homer" , 742 ] ) . "HOMER" HOMER'
]

{ #category : 'tests - macros' }
DLSourceReaderTest >> testAMacroOnSeveralLines [

	self
		assert: (self read: '#define RULE(to, from) \
	to(x) :- \
		from(x).
RULE(a, b)')
		equals: 'a ( x ) :- b ( x ) .'
]

{ #category : 'tests - macros' }
DLSourceReaderTest >> testAMacroThatContainsItselfHasAnEnd [

	self
		assert: (self read: '#define A B 1
#define B A 2
A B')
		equals: 'A 2 1 B 1 2'
]

{ #category : 'tests - macros' }
DLSourceReaderTest >> testAMacroWithoutItsParenthesis [

	self
		assert: (self read: '#define F() 1
F F() F')
		equals: 'F 1 F'
]

{ #category : 'tests - files' }
DLSourceReaderTest >> testAMissingFile [

	folder ensureCreateDirectory.
	self should: '.include "none.dl"' refuse: #include saying: 'line 1, column 10: There is no file ''none.dl'''
]

{ #category : 'tests - macros' }
DLSourceReaderTest >> testAnArgumentIsReplacedFirst [

	self
		assert: (self read: '#define ONE 1
#define TWICE(x) x + x
TWICE(TWICE(ONE)) TWICE((1, 2))')
		equals: '1 + 1 + 1 + 1 ( 1 , 2 ) + ( 1 , 2 )'
]

{ #category : 'tests - files' }
DLSourceReaderTest >> testAnErrorNamesTheFile [

	self file: 'one.dl' says: '.decl a(x: number)
a(x) :- b(x).'.
	self
		should: [ (DLProgram new addString: '.include "one.dl"' folders: { folder }) check ]
		raise: DLProgramError
		withExceptionDo: [ :error | self assert: error problems first place printString equals: 'one.dl, line 2, column 9' ]
]

{ #category : 'tests - conditions' }
DLSourceReaderTest >> testConditions [

	#( '1' true '0' false 'NOPE' false 'ONE' true 'defined ONE' true 'defined(ONE) && !defined(NOPE)'
	   true '1 + 2 * 3 == 7' true '(1 + 2) * 3 == 9' true '10 / 3 == 3 && 10 % 3 == 1' true '1 << 4 == 16' true '~0 == -1' true '-1 < +1'
	   true '0 && 1 / 0' false '1 || 1 / 0' true '6 & 3 ^ 1 | 8' true '2 > 1 != 0' true '16 >> 2 >= 5' false 'TWICE(2) == 4'
	   true ) pairsDo: [ :condition :expected |
			self
				assert: (self read: '#define ONE 1
#define TWICE(x) x * 2
#if ' , condition , '
yes
#else
no
#endif')
				equals: (expected
						 ifTrue: [ 'yes' ]
						 ifFalse: [ 'no' ]) ]
]

{ #category : 'tests - macros' }
DLSourceReaderTest >> testJoinedWords [

	self
		assert: (self read: '#define NAME X
#define X 7
#define JOIN(a, b) a##_##b a ## b
JOIN(NAME, 0x1F) JOIN(, b) sym')
		equals: 'NAME_0x1F NAME0x1F _b b sym'
]

{ #category : 'tests - files' }
DLSourceReaderTest >> testNoFileFromOutsideTheFolders [

	self file: 'below/one.dl' says: '.include "../two.dl"'.
	self file: 'two.dl' says: 'two.'.
	self file: '../secret.dl' says: 'secret.'.
	self assert: (self read: '.include "below/one.dl"') equals: 'two .'.
	self assert: (self read: '.include "/given/below/../two.dl"') equals: 'two .'.
	#( '../secret.dl' 'below/../../secret.dl' '/secret.dl' '../given2/none.dl' ) do: [ :each |
			self
				should: '.include "' , each , '"'
				refuse: #include
				saying: 'line 1, column 10: ' , each printString , ' leads out of the folders that were given' ].
	folder := folder / 'below'.
	self
		should: '.include "one.dl"'
		refuse: #include
		saying: 'one.dl, line 1, column 10: ''../two.dl'' leads out of the folders that were given'
]

{ #category : 'tests - files' }
DLSourceReaderTest >> testNoFolder [

	self
		should: [ DLProgram fromString: '.include "one.dl"' ]
		raise: DLProgramError
		withExceptionDo: [ :error |
		self assert: error messageText equals: 'line 1, column 10: No folder was given to read ''one.dl'' from' ]
]

{ #category : 'tests - files' }
DLSourceReaderTest >> testNoLinkThatLeadsOutside [
	"Links need a disk."

	| root |
	OSPlatform current isWindows ifTrue: [ ^ self skip ].
	root := FileReference newTempFilePrefix: 'datalog' suffix: 'links'.
	[
		folder := root / 'given'.
		self file: 'one.dl' says: 'one.'.
		self file: '../secret.dl' says: 'secret.'.
		LibC runCommand:
			'cd "' , folder pathString , '" && ln -s ../secret.dl out.dl && ln -s .. up && ln -s one.dl same.dl && ln -s round.dl round.dl'.
		self assert: (self read: '.include "same.dl"') equals: 'one .'.
		self assert: (self read: '.include "up/given/one.dl"') equals: 'one .'.
		#( 'out.dl' 'up/secret.dl' 'round.dl' ) do: [ :each |
				self
					should: '.include "' , each , '"'
					refuse: #include
					saying: 'line 1, column 10: ' , each printString , ' leads out of the folders that were given' ] ] ensure: [
		LibC runCommand: 'rm -r "' , root pathString , '"' ]
]

{ #category : 'tests - files' }
DLSourceReaderTest >> testOnce [

	self file: 'one.dl' says: 'a. .once b. .include "one.dl" c.'.
	self assert: (self read: '.include "one.dl" .include "one.dl" d.') equals: 'a . b . a . c . a . d .'
]

{ #category : 'tests - conditions' }
DLSourceReaderTest >> testOneBranchCounts [

	self
		assert: (self read: '#define ONE
#if 0
#if 1
a
#else
b
#endif
#elif defined ONE
c
#ifndef ONE
d
#endif
e
#elif 1
f
#else
g
#endif
#ifdef ONE
h
#endif')
		equals: 'c e h'
]

{ #category : 'tests - macros' }
DLSourceReaderTest >> testPlaceOfAMacro [
	"What a macro gives is where the program uses it, and an argument is where it is written."

	self
		should: [
				(DLProgram fromString: '#define RULE(to, from) to(x) :- from(x).
.decl a(x: number)
  RULE(a, b)') check ]
		raise: DLProgramError
		withExceptionDo: [ :error | self assert: error problems first place printString equals: 'line 3, column 11' ]
]

{ #category : 'tests - files' }
DLSourceReaderTest >> testProgramFromAFile [

	self file: 'main.dl' says: '.include "below/one.dl"
.decl a(x: number)
a(x) :- b(x).'.
	self file: 'below/one.dl' says: '.decl b(x: number)
b(1).'.
	program := DLProgram fromFile: folder / 'main.dl'.
	self assert: 'a' gives: #( #( 1 ) )
]

{ #category : 'tests - conditions' }
DLSourceReaderTest >> testRefusedConditions [

	{
		('#if 1' -> 'line 1, column 1: This `#if` has no `#endif`').
		('#ifdef A' -> 'line 1, column 1: This `#ifdef` has no `#endif`').
		('#endif' -> 'line 1, column 1: `#endif` comes without an `#if`').
		('#else' -> 'line 1, column 1: `#else` comes without an `#if`').
		('#if 0
#else
#elif 1
#endif' -> 'line 3, column 1: `#elif` comes after an `#else`').
		('#if 1 / 0
#endif' -> 'line 1, column 1: This condition has no value').
		('#if (1
#endif' -> 'line 1, column 1: This condition has no value').
		('#if 1 2
#endif' -> 'line 1, column 1: This condition has no value').
		('#if
#endif' -> 'line 1, column 1: This condition has no value').
		('#if defined
#endif' -> 'line 1, column 1: `defined` needs a name').
		('#ifdef 1
#endif' -> 'line 1, column 1: `#ifdef` needs a name') } do: [ :each | self should: each key refuse: #syntax saying: each value ]
]

{ #category : 'tests - macros' }
DLSourceReaderTest >> testRefusedMacros [

	{
		('#define 1 2' -> #( syntax 'line 1, column 1: `#define` needs a name' )).
		('#define F(a, a) 1' -> #( syntax 'line 1, column 9: The parameters of the macro F are not a list of names' )).
		('#define F(a' -> #( syntax 'line 1, column 9: The parameters of the macro F are not a list of names' )).
		('#define F( 1' -> #( syntax 'line 1, column 9: The parameters of the macro F are not a list of names' )).
		('#define F(..., a) 1' -> #( syntax 'line 1, column 9: The parameters of the macro F are not a list of names' )).
		('#define F(a) #b' -> #( syntax 'line 1, column 9: `#` in the macro F needs one of its parameters' )).
		('#define F(a) a ##' -> #( syntax 'line 1, column 9: `##` needs a word on each side' )).
		('#define F(a) a
F(1, 2)' -> #( syntax 'line 2, column 1: The macro F needs 1 arguments' )).
		('#define F(a, b, ...) a
F(1)' -> #( syntax 'line 2, column 1: The macro F needs at least 2 arguments' )).
		('#define F(a) a
F(1' -> #( syntax 'line 2, column 1: The arguments of the macro F have no end' )).
		('#define F(a) a##+
F(1)' -> #( syntax 'line 2, column 1: `##` in the macro F joins 1 and +, which is not one word' )).
		('#unknown' -> #( syntax 'line 1, column 1: Unknown line `#unknown`' )).
		('#error no luck' -> #( preprocessor 'line 1, column 1: `#error` stops the program: no luck' )) } do: [ :each |
		self should: each key refuse: each value first saying: each value last ]
]

{ #category : 'tests - macros' }
DLSourceReaderTest >> testTextOfAnArgument [
	"The expected texts come from Souffle 2.5."

	program addString: '#define TEXT(x) #x
#define VALUE(x) TEXT(x)
#define JOIN(a, b) a ## _ ## b
#define INSIDE(x) TEXT(  a   x b(x)  )
.decl a(i: number, s: symbol)
a(1, TEXT(  a   "b\n\"c"  + 1.5 )).
a(2, VALUE(JOIN(a, b).csv.gz)).
a(3, TEXT()).
a(4, INSIDE(q)).
a(5, VALUE(INSIDE(q))).
a(6, TEXT(VALUE(1))).'.
	self
		assert: 'a'
		gives: #( #( 1 'a "b\n\"c" + 1.5' ) #( 2 'a_b.csv.gz' ) #( 3 '' ) #( 4 'a q b(q)' ) #( 5 '"a q b(q)"' ) #( 6 'VALUE(1)' ) )
]

{ #category : 'tests - macros' }
DLSourceReaderTest >> testTheMacrosCannotFillTheMemory [

	| text |
	text := String streamContents: [ :stream |
			        stream
				        nextPutAll: '#define M0 1';
				        lf.
			        1 to: 40 do: [ :each |
					        stream
						        nextPutAll: '#define M';
						        print: each;
						        nextPutAll: ' M';
						        print: each - 1;
						        nextPutAll: ' M';
						        print: each - 1;
						        lf ].
			        stream nextPutAll: 'M40' ].
	self should: text refuse: #preprocessor saying: 'line 42, column 1: The macros give more than 1000000 words'
]

{ #category : 'tests - macros' }
DLSourceReaderTest >> testTheRestOfTheArguments [
	"The expected texts come from Souffle 2.5."

	program addString: '#define ALL(...) #__VA_ARGS__
#define VALUES(...) ALL(__VA_ARGS__)
#define THIRD(a, b, c, ...) c
#define JOIN(a, b) a ## _ ## b
#define FACT(i, ...) a(i, ALL(__VA_ARGS__)).
.decl a(i: number, s: symbol)
a(1, ALL(a,b , c)).
a(THIRD(1, 3, 2), ALL()).
FACT(3, 1, "x,y", (2, 3))
a(4, VALUES(JOIN(x, y) JOIN(z,t), JOIN(u,2) )).
FACT(5)'.
	self assert: 'a' gives: #( #( 1 'a,b , c' ) #( 2 '' ) #( 3 '1, "x,y", (2, 3)' ) #( 4 'x_y z_t, u_2' ) #( 5 '' ) )
]

{ #category : 'tests - conditions' }
DLSourceReaderTest >> testTheTextThatIsDroppedCanBeAnything [

	self
		assert: (self read: '#if 0
it''s "not (Datalog
/*
#endif
*/ "
#define A 1
#endif
A')
		equals: 'A'
]

{ #category : 'tests - macros' }
DLSourceReaderTest >> testWhereMacrosCount [
	"As in Souffle: in a file of `#include`, and not in one of `.include`."

	self file: 'one.dl' says: 'A'.
	self file: 'two.dl' says: '#define B 2'.
	self
		assert: (self read: '#define A 1
#include "one.dl"
.include "one.dl"
#include "two.dl"
A B')
		equals: '1 A 1 2'.
	self
		should: '.include "two.dl"'
		refuse: #preprocessor
		saying: 'two.dl, line 1, column 1: Souffle does not read `#define` in a file of `.include`, only in one of `#include`'
]

{ #category : 'tests - macros' }
DLSourceReaderTest >> testWordsThatAreAlwaysThere [

	self file: 'one.dl' says: '
__LINE__ __FILE__'.
	self
		assert: (self read: '__LINE__ RAM_DOMAIN_SIZE
#include "one.dl"')
		equals: '1 32 2 "one.dl"'
]
