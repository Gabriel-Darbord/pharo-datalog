"
I am a DLApply that gives all the values of my arguments in one array: for `cat`, `min` and `max`, which take any number of them.
"
Class {
	#name : 'DLApplyGathered',
	#superclass : 'DLApply',
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'evaluating' }
DLApplyGathered >> valueIn: aFrame [

	^ receiver perform: selector with: (arguments collect: [ :each | each valueIn: aFrame ])
]
