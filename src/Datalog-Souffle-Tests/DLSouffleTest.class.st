"
I run the programs of the tests of Soufflé, and compare the relations, or the errors.

The programs are in the directory `tests/souffle` of the repository. The environment variable `DATALOG_SOUFFLE_TESTS` says where it is, else I look for it from the working directory. Without the programs, my tests are skipped.

	DLSouffleTest reportOn: (FileLocator home / 'report.md') asFileReference
"
Class {
	#name : 'DLSouffleTest',
	#superclass : 'TestCase',
	#category : 'Datalog-Souffle-Tests',
	#package : 'Datalog-Souffle-Tests'
}

{ #category : 'accessing' }
DLSouffleTest class >> defaultTimeLimit [

	^ 10 minutes
]

{ #category : 'accessing' }
DLSouffleTest class >> directoryOrNil [
	"A variable that names a directory that is not there is a mistake, so it is an error."

	| directory |
	directory := OSEnvironment current at: 'DATALOG_SOUFFLE_TESTS' ifAbsent: [
			             directory := 'tests/souffle' asFileReference.
			             ^ directory exists ifTrue: [ directory ] ].
	directory asFileReference exists ifFalse: [ DirectoryDoesNotExist signalWith: directory ].
	^ directory asFileReference
]

{ #category : 'reporting' }
DLSouffleTest class >> report: somePrograms of: aName on: aStream [

	| groups excluded |
	groups := somePrograms groupedBy: [ :each | each verdict ].
	(aStream << '## tests/')
		<< aName;
		lf;
		lf.
	{
		(#same -> 'give the same relations').
		(#refused -> 'are refused for the same reason').
		(#excluded -> 'are left out').
		(#different -> 'give something else') } do: [ :each |
			aStream
				<< '- ';
				print: (groups at: each key ifAbsent: [ #(  ) ]) size.
			(aStream << ' programs ')
				<< each value;
				lf ].
	aStream
		lf;
		<< '| Left out for | Programs |';
		lf;
		<< '| --- | --- |';
		lf.
	excluded := (groups at: #excluded ifAbsent: [ #(  ) ]) groupedBy: [ :each | each details ].
	excluded keys sorted do: [ :each |
			aStream << '| ' << each << ' | '.
			(excluded at: each) do: [ :program | aStream << '`' << program directory basename << '`' ] separatedBy: [ aStream << ', ' ].
			aStream
				<< ' |';
				lf ].
	aStream lf
]

{ #category : 'reporting' }
DLSouffleTest class >> reportOn: aFile [
	"Write in Markdown what happens to each program, and the word for each one that is left out."

	aFile ensureDelete.
	aFile writeStreamDo: [ :stream |
			stream
				<< '# The tests of Souffle, one by one';
				lf;
				lf.
			stream
				<< '`DLSouffleTest class >> reportOn:` writes this page. The programs are in [tests/souffle](../tests/souffle).';
				lf.
			stream
				<< 'The word beside the programs that are left out is what they use and this engine does not have.';
				lf;
				lf.
			#( 'evaluation' 'semantic' ) do: [ :each |
				self report: (DLSouffleProgram allIn: self directoryOrNil / each) of: each on: stream ] ]
]

{ #category : 'asserting' }
DLSouffleTest >> assertProgramsOf: aName [

	| programs |
	programs := DLSouffleProgram allIn:
		            (self class directoryOrNil ifNil: [ ^ self skip: 'There is no directory tests/souffle' ]) / aName.
	self denyEmpty: programs.
	self assertEmpty: (programs select: [ :each | each verdict = #different ])
]

{ #category : 'tests' }
DLSouffleTest >> testEvaluation [

	self assertProgramsOf: 'evaluation'
]

{ #category : 'tests' }
DLSouffleTest >> testSemantic [

	self assertProgramsOf: 'semantic'
]
