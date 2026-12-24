"
I am a Pharo block used as an operation in a rule: `a apply: [ :each | each superclass ]`. I take and give any object.

The block must answer the same thing each time for the same values: an engine asks when it wants, and as often as it wants.
"
Class {
	#name : 'DLBlockFunctor',
	#superclass : 'DLFunctor',
	#instVars : [
		'block'
	],
	#category : 'Datalog-Core-Functors',
	#package : 'Datalog-Core',
	#tag : 'Functors'
}

{ #category : 'instance creation' }
DLBlockFunctor class >> on: aBlock [

	^ self new setBlock: aBlock
]

{ #category : 'accessing' }
DLBlockFunctor >> block [

	^ block
]

{ #category : 'compiling' }
DLBlockFunctor >> expressionFor: someExpressions kind: aKind in: aScope [

	| selector |
	selector := #( value value: value:value: ) at: someExpressions size + 1 ifAbsent: [ #valueWithArguments: ].
	^ DLApply
		  receiver: block
		  selector: selector
		  arguments: someExpressions
		  gathered: selector = #valueWithArguments:
]

{ #category : 'testing' }
DLBlockFunctor >> isTyped [

	^ false
]

{ #category : 'initialization' }
DLBlockFunctor >> setBlock: aBlock [

	block := aBlock.
	self
		setName: 'block'
		infix: false
		signatures: { (DLSignature selector: #valueWithArguments: arguments: (Array new: aBlock numArgs withAll: #any) result: #any) }
]
