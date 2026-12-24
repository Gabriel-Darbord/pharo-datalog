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
