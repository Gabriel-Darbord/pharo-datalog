"
I compare the engine with the program `souffle` on programs made at random. I run only when the environment variable `DATALOG_SOUFFLE_SHELL` says how to run Soufflé, as in `DLRandomComparison`. `DATALOG_RANDOM_PROGRAMS` is the number of the programs, 200 by default.
"
Class {
	#name : 'DLRandomComparisonTest',
	#superclass : 'TestCase',
	#category : 'Datalog-Souffle-Tests',
	#package : 'Datalog-Souffle-Tests'
}

{ #category : 'accessing' }
DLRandomComparisonTest class >> defaultTimeLimit [

	^ 30 minutes
]

{ #category : 'tests' }
DLRandomComparisonTest >> testSameAnswers [

	| count comparison |
	DLRandomComparison shellOrNil ifNil: [ ^ self skip: 'DATALOG_SOUFFLE_SHELL does not say how to run Souffle' ].
	count := (OSEnvironment current at: 'DATALOG_RANDOM_PROGRAMS' ifAbsent: [ '200' ]) asInteger.
	comparison := DLRandomComparison in: FileLocator temp / 'datalog-random' seeds: (1 to: count).
	comparison compare.
	self assertEmpty: comparison differences.
	self assert: comparison refused equals: 0.
	self assert: comparison answering > (count // 2).
	comparison deletePrograms
]
