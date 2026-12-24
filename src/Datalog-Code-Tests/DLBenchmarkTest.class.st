"
I check that the engine and the loop written by hand give as many answers in each benchmark. I measure nothing.
"
Class {
	#name : 'DLBenchmarkTest',
	#superclass : 'TestCase',
	#category : 'Datalog-Code-Tests',
	#package : 'Datalog-Code-Tests'
}

{ #category : 'helpers' }
DLBenchmarkTest >> check: aBenchmark [

	self assert: (aBenchmark engine relationNamed: aBenchmark answerName) size equals: (aBenchmark sizeOfLoop: aBenchmark loop)
]

{ #category : 'accessing' }
DLBenchmarkTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'tests' }
DLBenchmarkTest >> testCalls [

	self check: DLCallsBenchmark new
]

{ #category : 'tests' }
DLBenchmarkTest >> testPaths [

	self check: DLPathsBenchmark new
]
