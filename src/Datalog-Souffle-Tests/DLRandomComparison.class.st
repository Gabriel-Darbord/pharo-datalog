"
I compare the engine with the program `souffle`, on programs made at random.

	(DLRandomComparison in: FileLocator temp / 'random' seeds: (1 to: 100))
		writer: DLRandomRichProgram;
		compare;
		report

I write each program in a directory of its own, let Souffle run them all, and compare each derived relation. A program that Souffle refuses must be refused here too. The environment variable `DATALOG_SOUFFLE_SHELL` is the command that runs a shell script where `souffle` is found, for example `sh`.

A comparison of programs that answer nothing proves nothing, so I count those that have answers.
"
Class {
	#name : 'DLRandomComparison',
	#superclass : 'Object',
	#instVars : [
		'directory',
		'seeds',
		'differences',
		'answering',
		'refused',
		'writer'
	],
	#category : 'Datalog-Souffle-Tests',
	#package : 'Datalog-Souffle-Tests'
}

{ #category : 'instance creation' }
DLRandomComparison class >> in: aDirectory seeds: someIntegers [

	^ self new setDirectory: aDirectory seeds: someIntegers
]

{ #category : 'accessing' }
DLRandomComparison class >> shellOrNil [

	^ OSEnvironment current at: 'DATALOG_SOUFFLE_SHELL' ifAbsent: [ nil ]
]

{ #category : 'accessing' }
DLRandomComparison >> answering [
	"How many programs have an answer in a derived relation."

	^ answering
]

{ #category : 'running' }
DLRandomComparison >> compare [

	self
		writePrograms;
		runSouffle.
	seeds do: [ :each | self compareSeed: each ]
]

{ #category : 'running' }
DLRandomComparison >> compareSeed: anInteger [

	| random program place isRefused |
	random := self programFor: anInteger.
	place := self directoryOf: anInteger.
	isRefused := (place / 'refused') exists.
	program := [ self computed: random ]
		           on: DLError
		           do: [ nil ].
	program isNil = isRefused ifFalse: [ ^ differences add: anInteger -> 'refused by one' ].
	isRefused ifTrue: [ ^ refused := refused + 1 ].
	(random derivedNames anySatisfy: [ :each | (program relationNamed: each) isEmpty not ]) ifTrue: [ answering := answering + 1 ].
	(self differencesOf: program written: random in: place) do: [ :each | differences add: anInteger -> each ]
]

{ #category : 'running' }
DLRandomComparison >> computed: aRandomProgram [

	^ (DLProgram fromString: aRandomProgram text)
		  wordSize: 32;
		  compute;
		  yourself
]

{ #category : 'running' }
DLRandomComparison >> deletePrograms [

	directory ensureDeleteAll
]

{ #category : 'accessing' }
DLRandomComparison >> differences [
	"The seeds of the programs that differ, with the names of the relations that do."

	^ differences
]

{ #category : 'running' }
DLRandomComparison >> differencesOf: aProgram written: aRandomProgram in: aDirectory [
	"The names of the relations that differ."

	^ aRandomProgram derivedNames reject: [ :each |
		  (self linesOf: (aProgram relationNamed: each)) = (self linesFor: each in: aDirectory) ]
]

{ #category : 'accessing' }
DLRandomComparison >> directoryOf: aSeed [

	^ directory / ('p' , aSeed printString)
]

{ #category : 'running' }
DLRandomComparison >> linesFor: aString in: aDirectory [
	"What Souffle wrote."

	^ (aDirectory / (aString , '.csv')) contents lines asSet
]

{ #category : 'running' }
DLRandomComparison >> linesOf: aRelation [

	^ (String streamContents: [ :stream | (DLFactFile for: aRelation) writeOn: stream ]) lines asSet
]

{ #category : 'running' }
DLRandomComparison >> programFor: aSeed [

	^ writer seed: aSeed
]

{ #category : 'accessing' }
DLRandomComparison >> refused [

	^ refused
]

{ #category : 'accessing' }
DLRandomComparison >> report [

	^ String streamContents: [ :stream |
			  stream
				  print: seeds size;
				  nextPutAll: ' programs, ';
				  print: answering;
				  nextPutAll: ' with answers, ';
				  print: refused;
				  nextPutAll: ' refused, ';
				  print: differences size;
				  nextPutAll: ' differences' ]
]

{ #category : 'running' }
DLRandomComparison >> runSouffle [

	LibC runCommand: (' ' join: {
				 self class shellOrNil.
				 (directory / 'run.sh') pathString })
]

{ #category : 'initialization' }
DLRandomComparison >> setDirectory: aDirectory seeds: someIntegers [

	directory := aDirectory asFileReference.
	seeds := someIntegers.
	writer := DLRandomProgram.
	differences := OrderedCollection new.
	answering := 0.
	refused := 0
]

{ #category : 'running' }
DLRandomComparison >> textFor: aSeed [
	"What Souffle reads."

	^ (self programFor: aSeed) text
]

{ #category : 'running' }
DLRandomComparison >> writePrograms [

	directory ensureDeleteAll.
	seeds do: [ :each |
			(self directoryOf: each) ensureCreateDirectory.
			(self directoryOf: each) / 'program.dl' writeStreamDo: [ :stream | stream nextPutAll: (self textFor: each) ] ].
	directory / 'run.sh' writeStreamDo: [ :stream |
			(stream << 'cd ')
				<< directory pathString;
				lf.
			stream
				<< 'ls -d p* | xargs -P 2 -I% sh -c "souffle -D % %/program.dl > %/log 2>&1 || touch %/refused"';
				lf ]
]

{ #category : 'running' }
DLRandomComparison >> writer: aClass [
	"The class that writes the programs."

	writer := aClass
]
