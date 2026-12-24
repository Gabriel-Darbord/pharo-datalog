"
I am the end of a plan that looks for one solution, and I keep the values that it gives to the variables.
"
Class {
	#name : 'DLKeep',
	#superclass : 'DLStep',
	#instVars : [
		'scope',
		'values'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'evaluating' }
DLKeep >> run: aFrame [

	values := scope valuesIn: aFrame.
	^ true
]

{ #category : 'initialization' }
DLKeep >> scope: aScope [

	scope := aScope
]

{ #category : 'accessing' }
DLKeep >> values [
	"The values of the variables, by name."

	^ values
]
