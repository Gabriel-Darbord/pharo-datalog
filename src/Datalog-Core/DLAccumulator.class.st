"
I put values together for an aggregate. I begin again at each #reset.
"
Class {
	#name : 'DLAccumulator',
	#superclass : 'Object',
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'accumulating' }
DLAccumulator >> add: aValue [

	self subclassResponsibility
]

{ #category : 'testing' }
DLAccumulator >> hasResult [

	^ true
]

{ #category : 'accumulating' }
DLAccumulator >> reset [

	self subclassResponsibility
]

{ #category : 'accessing' }
DLAccumulator >> result [

	self subclassResponsibility
]
