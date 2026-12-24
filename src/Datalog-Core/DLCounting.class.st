"
I count.
"
Class {
	#name : 'DLCounting',
	#superclass : 'DLAccumulator',
	#instVars : [
		'count'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'accumulating' }
DLCounting >> add: aValue [

	count := count + 1
]

{ #category : 'accumulating' }
DLCounting >> reset [

	count := 0
]

{ #category : 'accessing' }
DLCounting >> result [

	^ count
]
