"
I add. Without any value, the sum is 0.
"
Class {
	#name : 'DLSumming',
	#superclass : 'DLAccumulator',
	#instVars : [
		'arithmetic',
		'zero',
		'total'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'accumulating' }
DLSumming >> add: aValue [

	total := arithmetic plus: total with: aValue
]

{ #category : 'initialization' }
DLSumming >> arithmetic: anArithmetic zero: aNumber [

	arithmetic := anArithmetic.
	zero := aNumber
]

{ #category : 'accumulating' }
DLSumming >> reset [

	total := zero
]

{ #category : 'accessing' }
DLSumming >> result [

	^ total
]
