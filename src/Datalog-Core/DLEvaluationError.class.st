"
I say that a rule could not be evaluated, and which one: a division by zero, a string that is not a number.
An object in the facts may not understand an operation, and a block of a rule may fail. Then #cause is the error of Pharo.
	| program |
	program := DLProgram fromString: '.decl a(x) .decl b(x) a(""one""). b(x + 1) :- a(x).'.
	[ program ask: 'b(x)' ] on: DLEvaluationError do: [ :error | error cause ]
"
Class {
	#name : 'DLEvaluationError',
	#superclass : 'DLError',
	#instVars : [
		'rule',
		'cause'
	],
	#category : 'Datalog-Core-Errors',
	#package : 'Datalog-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
DLEvaluationError >> cause [
	"The error of Pharo that stopped the rule, or nil."

	^ cause
]

{ #category : 'accessing' }
DLEvaluationError >> cause: anError [

	cause := anError.
	self messageText: anError description
]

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
