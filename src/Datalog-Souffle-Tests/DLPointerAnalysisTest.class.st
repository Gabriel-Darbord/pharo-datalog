"
I run a program that people really use: cclyzer++, which finds in a program compiled by LLVM what each pointer can point to. Its text is not changed. It has components, records, macros, files that include others, and compressed files.

The program is in the directory `tests/cclyzerpp` of the repository, beside the tests of Souffle. There are the facts of a few small programs in C and C++, and the relations that Souffle 2.5 gives for them. Without this directory, my tests are skipped.

	(DLPointerAnalysisTest selector: #testVirtualMethods) run
"
Class {
	#name : 'DLPointerAnalysisTest',
	#superclass : 'TestCase',
	#category : 'Datalog-Souffle-Tests',
	#package : 'Datalog-Souffle-Tests'
}

{ #category : 'private' }
DLPointerAnalysisTest >> assertAnswersFor: aName [

	| program directory facts |
	directory := self directory / 'programs' / aName.
	program := self programNamed: 'subset.project'.
	facts := FileSystem zip: directory / 'facts.zip'.
	facts open.
	program readFactsFrom: facts root.
	self deny: (program relationNamed: 'subset.var_points_to') isEmpty.
	program directives: #output do: [ :directive :relation |
			self
				assert: (String streamContents: [ :stream | (DLFactFile for: relation) writeOn: stream ]) lines sorted
				equals: (directory / (relation name , '.csv')) contents lines sorted ]
]

{ #category : 'accessing' }
DLPointerAnalysisTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'accessing' }
DLPointerAnalysisTest >> directory [

	| tests |
	tests := DLSouffleTest directoryOrNil ifNil: [ ^ self skip: 'There is no directory tests/cclyzerpp' ].
	^ tests parent / 'cclyzerpp'
]

{ #category : 'private' }
DLPointerAnalysisTest >> programNamed: aName [

	^ (DLProgram fromFile: self directory / 'datalog' / aName folders: { self directory })
		  wordSize: 32;
		  yourself
]

{ #category : 'tests' }
DLPointerAnalysisTest >> testMemoryFromTheHeap [

	self assertAnswersFor: 'malloc-context'
]

{ #category : 'tests' }
DLPointerAnalysisTest >> testTheOtherVariantIsRefused [
	"Souffle 2.5 also refuses this variant, at the same place: `Ignored execution plan for non-recursive clause in unification.dl:408:12`."

	[
		(self programNamed: 'unification.project') check.
		self fail ]
		on: DLProgramError
		do: [ :error |
				self assert: (error problems collect: [ :each | each kind ] as: Array) equals: #( plan ).
				self assert: error problems first place file equals: 'points-to/unification.dl'.
				self assert: error problems first place line equals: 408 ]
]

{ #category : 'tests' }
DLPointerAnalysisTest >> testVirtualMethods [

	self assertAnswersFor: 'virtual'
]
