"
I say that a program was stopped because it makes new values without end, or with an end too far away. I name the rules that were growing. I also stop rules with `<=` whose facts replace each other in a circle.

	program growthLimit: 5000000

changes the number of facts that such rules may give, or replace.
"
Class {
	#name : 'DLGrowthError',
	#superclass : 'DLEvaluationError',
	#instVars : [
		'rules'
	],
	#category : 'Datalog-Core-Errors',
	#package : 'Datalog-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
DLGrowthError >> rules [
	"The rules that were still giving new facts."

	^ rules ifNil: [ rule ifNil: [ #(  ) ] ifNotNil: [ { rule } ] ]
]

{ #category : 'accessing' }
DLGrowthError >> rules: someRules [

	rules := someRules
]
