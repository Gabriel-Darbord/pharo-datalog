"
I take a known record apart. I compare those of its values that are known already, and put the others in the frame. I stop at `nil`, and at a record of another branch.
"
Class {
	#name : 'DLOpenRecord',
	#superclass : 'DLStep',
	#instVars : [
		'source',
		'tag',
		'size',
		'tests',
		'places',
		'registers'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLOpenRecord >> places: someIndexes registers: someRegisters tests: someAssociations [
	"The new values are at the places, and go to the registers. Each test is an association between a place and an expression, and is done after that: `[x, x]` has the first x in a register, and the second in a test."

	places := someIndexes.
	registers := someRegisters.
	tests := someAssociations
]

{ #category : 'evaluation' }
DLOpenRecord >> run: aFrame [

	| record |
	record := source valueIn: aFrame.
	((record isKindOf: DLRecord) and: [ record is: tag size: size ]) ifFalse: [ ^ false ].
	1 to: places size do: [ :each | aFrame at: (registers at: each) put: (record at: (places at: each)) ].
	1 to: tests size do: [ :each |
			| test one other |
			test := tests at: each.
			one := record at: test key.
			other := test value valueIn: aFrame.
			(one == other or: [ one = other ]) ifFalse: [ ^ false ] ].
	^ next run: aFrame
]

{ #category : 'initialization' }
DLOpenRecord >> source: anExpression tag: aStringOrNil size: anInteger [

	source := anExpression.
	tag := aStringOrNil.
	size := anInteger
]

{ #category : 'printing' }
DLOpenRecord >> way [

	^ 'open'
]
