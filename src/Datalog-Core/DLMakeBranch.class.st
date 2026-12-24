"
I make a value of a sum type.
"
Class {
	#name : 'DLMakeBranch',
	#superclass : 'DLMakeRecord',
	#instVars : [
		'tag'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLMakeBranch >> setTag: aString [

	tag := aString
]

{ #category : 'evaluating' }
DLMakeBranch >> valueIn: aFrame [

	^ records tag: tag withAll: (arguments collect: [ :each | each valueIn: aFrame ])
]
