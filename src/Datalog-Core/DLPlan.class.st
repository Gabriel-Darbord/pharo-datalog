"
I am a clause ready to run: a chain of steps, and the size of the frame that they share.

My inputs are the places of the frame that must be filled first. A plan that answers ""does this rule give this fact?"" has the values of the fact there.
"
Class {
	#name : 'DLPlan',
	#superclass : 'Object',
	#instVars : [
		'clause',
		'start',
		'size',
		'inputs'
	],
	#category : 'Datalog-Core-Planning',
	#package : 'Datalog-Core',
	#tag : 'Planning'
}

{ #category : 'instance creation' }
DLPlan class >> clause: aClause start: aStep size: anInteger inputs: someRegisters [

	^ self new
		  setClause: aClause
		  start: aStep
		  size: anInteger
		  inputs: someRegisters
]

{ #category : 'accessing' }
DLPlan >> clause [

	^ clause
]

{ #category : 'printing' }
DLPlan >> printOn: aStream [

	self steps do: [ :each | aStream print: each ] separatedBy: [ aStream nextPutAll: ', ' ]
]

{ #category : 'running' }
DLPlan >> run [
	"Give the sink every fact of the clause. Answer whether there was one."

	^ self runWith: #(  )
]

{ #category : 'running' }
DLPlan >> runWith: aTuple [
	"The tuple has the values of my inputs. Answer whether there is a solution. The error of an object that does not understand an operation, or of a block, becomes one that names the rule."

	| frame |
	frame := Array new: size.
	inputs withIndexDo: [ :register :index | frame at: register put: (aTuple at: index) ].
	start prepare.
	^ [
		  [ start run: frame ]
			  on: Error - DLError
			  do: [ :error | (DLEvaluationError new cause: error) signal ] ]
		  on: DLEvaluationError
		  do: [ :error |
				  error rule ifNil: [ error rule: clause rule ].
				  error pass ]
]

{ #category : 'initialization' }
DLPlan >> setClause: aClause start: aStep size: anInteger inputs: someRegisters [

	clause := aClause.
	start := aStep.
	size := anInteger.
	inputs := someRegisters
]

{ #category : 'accessing' }
DLPlan >> steps [

	^ Array streamContents: [ :stream | start stepsDo: [ :each | stream nextPut: each ] ]
]
