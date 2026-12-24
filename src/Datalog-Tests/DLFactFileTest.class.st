"
I test the files of facts and of answers, in a file system in memory.
"
Class {
	#name : 'DLFactFileTest',
	#superclass : 'DLTestCase',
	#instVars : [
		'directory'
	],
	#category : 'Datalog-Tests-Files',
	#package : 'Datalog-Tests',
	#tag : 'Files'
}

{ #category : 'tests' }
DLFactFileTest >> file: aName with: aString [

	directory / aName writeStreamDo: [ :stream | stream nextPutAll: aString withUnixLineEndings ]
]

{ #category : 'running' }
DLFactFileTest >> setUp [

	super setUp.
	directory := FileSystem memory workingDirectory
]

{ #category : 'tests' }
DLFactFileTest >> testAnswersAreWritten [

	program addString: '.decl a(x:number, s:symbol)
.output a
.output a(IO=stdout)
a(1, "one").'.
	program writeAnswersTo: directory.
	self assert: (directory / 'a.csv') contents equals: '1	one
' withUnixLineEndings.
	self assert: (String streamContents: [ :stream | program writeAnswersOn: stream ]) equals: '---------------
a
===============
1	one
===============
' withUnixLineEndings
]

{ #category : 'tests' }
DLFactFileTest >> testCommaInARecordEndsNothing [

	self file: 'a.facts' with: '1,[2,[3,nil]],4
'.
	program addString: '.type List = [ head: number, tail: List ]
.decl a(x: number, l: List, y: number)
.input a(delimiter=",")'.
	program readFactsFrom: directory.
	self assert: (program relationNamed: 'a') asArray first printString equals: 'an Array(1 [2, [3, nil]] 4)'
]

{ #category : 'tests' }
DLFactFileTest >> testCompressedFiles [

	program addString: '.decl a(x: number, s: symbol)
.output a(compress=true)
a(1, "one").
a(2, "' , (String with: (Character value: 233)) , '").'.
	program writeAnswersTo: directory.
	self assert: (directory / 'a.csv.gz' binaryReadStreamDo: [ :stream | (stream next: 2) asByteArray ]) equals: #[ 16r1F 16r8B ].
	program := DLProgram fromString: '.decl b(x: number, s: symbol)
.input b(filename="a.csv.gz")'.
	program readFactsFrom: directory.
	self assert: 'b' gives: {
			#( 1 'one' ).
			{
				2.
				(String with: (Character value: 233)) } }
]

{ #category : 'tests' }
DLFactFileTest >> testDamagedCompressedFile [

	directory / 'a.facts' binaryWriteStreamDo: [ :stream | stream nextPutAll: #[ 16r1F 16r8B 1 2 3 ] ].
	program addString: '.decl a(x: number)
.input a'.
	self should: [ program readFactsFrom: directory ] raise: DLFileError
]

{ #category : 'tests' }
DLFactFileTest >> testDelimiterAndHeaders [

	self file: 'a.txt' with: 'x,y
1,2
'.
	program addString: '.decl a(x:number, y:number)
.input a(filename="a.txt", delimiter=",", headers=true)'.
	program readFactsFrom: directory.
	self assert: 'a' gives: #( #( 1 2 ) )
]

{ #category : 'tests' }
DLFactFileTest >> testFactsAreRead [

	self file: 'a.facts' with: '1	one
-0x10	two words
'.
	program addString: '.decl a(x:number, s:symbol)
.input a'.
	program readFactsFrom: directory.
	self assert: 'a' gives: #( #( 1 'one' ) #( -16 'two words' ) )
]

{ #category : 'tests' }
DLFactFileTest >> testJson [

	self file: 'a.json' with: '[[1, [2, [3, null]]],
{"x": 4, "l": {"head": 5, "tail": null}}]'.
	program addString: '.type List = [ head: number, tail: List ]
.decl a(x: number, l: List)
.input a(IO=jsonfile)
.decl b(x: number, l: List)
.output b(IO=jsonfile)
.output b(IO=jsonfile, format=object, filename="named.json")
.output b(IO=json)
b(x, l) :- a(x, l), x > 1.
.decl s(s: symbol, f: float)
.output s(IO=jsonfile)
s("a \"b\"", 1.5).'.
	program readFactsFrom: directory.
	self
		assertCollection: ((program relationNamed: 'a') asArray collect: [ :each | each second asNestedArray ])
		hasSameElements: #( #( 2 #( 3 nil ) ) #( 5 nil ) ).
	program writeAnswersTo: directory.
	self assert: (directory / 'b.json') contents equals: '[[4, [5, null]]]' , String lf.
	self assert: (directory / 'named.json') contents equals: '[{"x": 4, "l": {"head": 5, "tail": null}}]' , String lf.
	self assert: (directory / 's.json') contents equals: '[["a \"b\"", 1.5]]' , String lf.
	self assert: (String streamContents: [ :stream | program writeAnswersOn: stream ]) equals: '[[4, [5, null]]]' , String lf
]

{ #category : 'tests' }
DLFactFileTest >> testMissingDirectory [

	program addString: '.decl a(x:number)
.output a(filename="nowhere/a.csv")'.
	self should: [ program writeAnswersTo: directory ] raise: DLFileError
]

{ #category : 'tests' }
DLFactFileTest >> testMissingFile [

	program addString: '.decl a(x:number)
.input a'.
	[
		program readFactsFrom: directory.
		self fail ]
		on: DLFileError
		do: [ :error |
				self assert: error relationName equals: 'a'.
				self assert: error line isNil ]
]

{ #category : 'tests' }
DLFactFileTest >> testRecordsAreRead [

	self file: 'a.facts' with: '[1, ["a, \"b\"", [x y,nil]]]	$Circle( 3 )
nil	$Nothing
'.
	program addString: '.type Names = [ name: symbol, next: Names ]
.type Two = [ n: number, names: Names ]
.type Shape = Circle { radius: number } | Nothing {}
.decl a(x: Two, s: Shape)
.input a'.
	program readFactsFrom: directory.
	self
		assertCollection: ((program relationNamed: 'a') asArray collect: [ :each | each first ifNotNil: [ :two | two asNestedArray ] ])
		hasSameElements: {
				nil.
				#( 1 #( 'a, "b"' #( 'x y' nil ) ) ) }.
	self
		assertCollection: ((program relationNamed: 'a') asArray collect: [ :each | each second printString ])
		hasSameElements: #( '$Circle(3)' '$Nothing()' )
]

{ #category : 'tests' }
DLFactFileTest >> testRecordsAreWritten [

	program addString: '.type Two = [ n: float, s: symbol ]
.type Shape = Circle { radius: number, of: Two } | Nothing {}
.decl a(s: Shape)
.output a
a($Circle(3, [1.0, "x y"])).
.decl b(s: Shape)
.output b
b($Nothing()).
.decl c(s: Two)
.output c
c(nil).'.
	program writeAnswersTo: directory.
	self assert: (directory / 'a.csv') contents equals: '$Circle(3, [1, x y])' , String lf.
	self assert: (directory / 'b.csv') contents equals: '$Nothing' , String lf.
	self assert: (directory / 'c.csv') contents equals: 'nil' , String lf
]

{ #category : 'tests' }
DLFactFileTest >> testWrongJson [

	program addString: '.type List = [ head: number, tail: List ]
.decl a(l: List)
.input a(IO=jsonfile)'.
	#( '' '1' '[' '{}' '[1]' '[[1]]' '[[[1]]]' '[[["a", null]]]' '[{"m": null}]' '[{"l": {"head": 1}}]' ) do: [ :each |
			self file: 'a.json' with: each.
			self should: [ program readFactsFrom: directory ] raise: DLFileError ]
]

{ #category : 'tests' }
DLFactFileTest >> testWrongLineIsTold [

	self file: 'a.facts' with: '1
2x
'.
	program addString: '.decl a(x:number)
.input a'.
	[
		program readFactsFrom: directory.
		self fail ]
		on: DLFileError
		do: [ :error |
				self assert: error line equals: 2.
				self assert: error messageText equals: 'Line 2 is not a fact of a(x:number): 2x' ]
]

{ #category : 'tests' }
DLFactFileTest >> testWrongRecords [

	program addString: '.type List = [ head: number, tail: List ]
.decl a(l: List)
.input a'.
	#( '' '1' '[' '[1' '[1, nil' '[1, nil]]' '[1, nil] ]' '[1]' '[1, nil, nil]' '[a, nil]' 'nill' '$A' '[1, [' ) do: [ :each |
			self file: 'a.facts' with: each , String lf.
			self should: [ program readFactsFrom: directory ] raise: DLFileError ]
]
