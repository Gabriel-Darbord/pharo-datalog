"
I say what is wrong in a program, all at once. No question is answered before it is put right.
"
Class {
	#name : 'DLProgramError',
	#superclass : 'DLError',
	#instVars : [
		'problems'
	],
	#category : 'Datalog-Core-Errors',
	#package : 'Datalog-Core',
	#tag : 'Errors'
}

{ #category : 'signaling' }
DLProgramError class >> signalProblems: someProblems [

	^ self new
		  problems: someProblems;
		  signal
]

{ #category : 'accessing' }
DLProgramError >> messageText [

	^ String lf join: (problems collect: [ :each | each printString ])
]

{ #category : 'accessing' }
DLProgramError >> problems [

	^ problems
]

{ #category : 'accessing' }
DLProgramError >> problems: someProblems [

	problems := someProblems
]
