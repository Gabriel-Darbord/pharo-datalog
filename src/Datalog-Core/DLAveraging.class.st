"
I compute a mean, as a float. Without any value there is none.
"
Class {
	#name : 'DLAveraging',
	#superclass : 'DLAccumulator',
	#instVars : [
		'total',
		'count'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'accumulating' }
DLAveraging >> add: aValue [

	total := total + aValue.
	count := count + 1
]

{ #category : 'testing' }
DLAveraging >> hasResult [

	^ count > 0
]

{ #category : 'accumulating' }
DLAveraging >> reset [

	total := 0.0.
	count := 0
]

{ #category : 'accessing' }
DLAveraging >> result [

	^ total / count
]
