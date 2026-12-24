"
I make a record from the values of my arguments.
"
Class {
	#name : 'DLMakeRecord',
	#superclass : 'DLExpression',
	#instVars : [
		'records',
		'arguments'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLMakeRecord >> setRecords: aDLRecords arguments: someExpressions [

	records := aDLRecords.
	arguments := someExpressions asArray
]

{ #category : 'evaluation' }
DLMakeRecord >> valueIn: aFrame [

	^ records withAll: (arguments collect: [ :each | each valueIn: aFrame ])
]
