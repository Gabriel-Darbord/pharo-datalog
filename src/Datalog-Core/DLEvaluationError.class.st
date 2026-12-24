"
I say that a rule could not be evaluated, and which one: a division by zero, a string that is not a number.
"
Class {
	#name : 'DLEvaluationError',
	#superclass : 'DLError',
	#instVars : [
		'rule'
	],
	#category : 'Datalog-Core-Errors',
	#package : 'Datalog-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
DLEvaluationError >> messageText [

	^ rule ifNil: [ super messageText ] ifNotNil: [ super messageText , ', in the rule ' , rule printString ]
]

{ #category : 'accessing' }
DLEvaluationError >> rule [

	^ rule
]

{ #category : 'accessing' }
DLEvaluationError >> rule: aRule [

	rule := aRule
]
