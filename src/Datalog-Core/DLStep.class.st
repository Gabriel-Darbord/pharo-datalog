"
I do one part of a rule for a frame, the array that holds the values of the variables, and send the frame to the next step for each solution that I find.

#run: answers whether a solution reached the end. A step that looks for something that does not matter to the end can then stop at the first one.
"
Class {
	#name : 'DLStep',
	#superclass : 'Object',
	#instVars : [
		'next',
		'literal'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'accessing' }
DLStep >> literal [
	"The part of the rule that I do."

	^ literal
]

{ #category : 'accessing' }
DLStep >> literal: aLiteral [

	literal := aLiteral
]

{ #category : 'accessing' }
DLStep >> next [

	^ next
]

{ #category : 'accessing' }
DLStep >> next: aStep [

	next := aStep
]

{ #category : 'evaluating' }
DLStep >> prepare [
	"A new run of the plan begins."

	next ifNotNil: [ next prepare ]
]

{ #category : 'printing' }
DLStep >> printOn: aStream [

	aStream nextPutAll: self way.
	literal ifNotNil: [
			aStream
				space;
				print: literal ]
]

{ #category : 'evaluating' }
DLStep >> run: aFrame [

	self subclassResponsibility
]

{ #category : 'enumerating' }
DLStep >> stepsDo: aBlock [

	aBlock value: self.
	next ifNotNil: [ next stepsDo: aBlock ]
]

{ #category : 'printing' }
DLStep >> way [
	"In a few words, how I do my part."

	^ 'check'
]
