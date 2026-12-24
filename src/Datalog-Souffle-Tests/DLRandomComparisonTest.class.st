"
I compare the engine with the program `souffle` on programs made at random: plain ones, those of DLRandomRichProgram, and those with a choice. I run only when the environment variable `DATALOG_SOUFFLE_SHELL` says how to run Souffle, as in `DLRandomComparison`. `DATALOG_RANDOM_PROGRAMS` is the number of the programs, 200 by default.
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

{ #category : 'running' }
DLRandomComparisonTest >> compare: aComparisonClass with: aWriter [

	| count comparison |
	DLRandomComparison shellOrNil ifNil: [ ^ self skip: 'DATALOG_SOUFFLE_SHELL does not say how to run Souffle' ].
	count := (OSEnvironment current at: 'DATALOG_RANDOM_PROGRAMS' ifAbsent: [ '200' ]) asInteger.
	comparison := aComparisonClass in: FileLocator temp / 'datalog-random' seeds: (1 to: count).
	aWriter ifNotNil: [ comparison writer: aWriter ].
	comparison compare.
	self assertEmpty: comparison differences.
	self assert: comparison rewritten <= (count // 1000).
	self assert: comparison refused equals: 0.
	self assert: comparison answering > (count // 2).
	comparison deletePrograms
]

{ #category : 'tests' }
DLRandomComparisonTest >> testRightChoices [
	"A choice has several right answers. Souffle judges those of the engine."

	self compare: DLRandomChoiceComparison with: nil
]

{ #category : 'tests' }
DLRandomComparisonTest >> testSameAnswers [

	self compare: DLRandomComparison with: nil
]

{ #category : 'tests' }
DLRandomComparisonTest >> testSameAnswersOfRichPrograms [
	"Records, sum types, components and subsumption, beside recursion, negation and aggregates."

	self compare: DLRandomComparison with: DLRandomRichProgram
]
