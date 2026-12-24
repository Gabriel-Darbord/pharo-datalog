"
I give a program to each test, and short ways to say what a relation holds.
"
Class {
	#name : 'DLTestCase',
	#superclass : 'TestCase',
	#instVars : [
		'program'
	],
	#category : 'Datalog-Tests-Core',
	#package : 'Datalog-Tests',
	#tag : 'Core'
}

{ #category : 'testing' }
DLTestCase class >> isAbstract [

	^ self == DLTestCase
]

{ #category : 'asserting' }
DLTestCase >> assert: aName gives: someFacts [
	"The relation holds these facts, no other, and each once."

	self assertCollection: (program relationNamed: aName) asArray hasSameElements: someFacts
]

{ #category : 'running' }
DLTestCase >> setUp [

	super setUp.
	program := DLProgram new
]

{ #category : 'asserting' }
DLTestCase >> should: aBlock report: someKinds [

	| kinds |
	kinds := [
		         aBlock value.
		         #(  ) ]
		         on: DLProgramError
		         do: [ :error | error problems collect: [ :each | each kind ] as: Array ].
	self assert: kinds equals: someKinds
]
