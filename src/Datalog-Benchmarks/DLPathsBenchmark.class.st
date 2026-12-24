"
I look for all the paths of a graph of 1,000 nodes and 2,000 edges made at random: which node reaches which.
"
Class {
	#name : 'DLPathsBenchmark',
	#superclass : 'DLBenchmark',
	#category : 'Datalog-Benchmarks',
	#package : 'Datalog-Benchmarks'
}

{ #category : 'accessing' }
DLPathsBenchmark >> answerName [

	^ 'path'
]

{ #category : 'running' }
DLPathsBenchmark >> loop [
	"The nodes that each node reaches."

	| next |
	next := Dictionary new.
	self facts first value do: [ :edge | (next at: edge first ifAbsentPut: [ OrderedCollection new ]) add: edge second ].
	^ next keys collect: [ :node |
			  | reached waiting |
			  reached := Set new.
			  waiting := OrderedCollection with: node.
			  [ waiting isEmpty ] whileFalse: [
					  next at: waiting removeLast ifPresent: [ :nodes |
							  nodes do: [ :each |
									  (reached includes: each) ifFalse: [
											  reached add: each.
											  waiting add: each ] ] ] ].
			  node -> reached ]
]

{ #category : 'accessing' }
DLPathsBenchmark >> makeFacts [

	| random edges |
	random := Random seed: 44.
	edges := Set new.
	[ edges size < 2000 ] whileTrue: [
			edges add: {
					(random nextInteger: 1000).
					(random nextInteger: 1000) } ].
	^ { ('edge' -> edges asArray) }
]

{ #category : 'accessing' }
DLPathsBenchmark >> rules [

	^ '.decl edge(a: number, b: number)
.decl path(a: number, b: number)
path(a, b) :- edge(a, b).
path(a, c) :- path(a, b), edge(b, c).
'
]

{ #category : 'running' }
DLPathsBenchmark >> sizeOfLoop: answers [

	^ answers sumNumbers: [ :each | each value size ]
]

{ #category : 'accessing' }
DLPathsBenchmark >> title [

	^ 'Paths of a graph'
]
