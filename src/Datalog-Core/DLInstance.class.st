"
I am an instance of a component, by its name: `calls`, or `calls.inner` for an instance in another one.

A name in a component is looked for in its instance first, and then in each instance around it: in `calls.inner`, the relation `edge` is `calls.inner.edge`, or else `calls.edge`, or else `edge`.
"
Class {
	#name : 'DLInstance',
	#superclass : 'Object',
	#instVars : [
		'name',
		'outer'
	],
	#category : 'Datalog-Core-Components',
	#package : 'Datalog-Core',
	#tag : 'Components'
}

{ #category : 'instance creation' }
DLInstance class >> named: aString in: anInstanceOrNil [

	^ self new setName: aString outer: anInstanceOrNil
]

{ #category : 'accessing' }
DLInstance >> depth [
	"How many instances are there around me, me included?"

	^ outer ifNil: [ 1 ] ifNotNil: [ outer depth + 1 ]
]

{ #category : 'accessing' }
DLInstance >> find: aString among: someNames [
	"Answer the full name that this name stands for in me. A name that no instance declares stays as it is."

	| full |
	full := self nameOf: aString.
	(someNames includes: full) ifTrue: [ ^ full ].
	^ outer ifNil: [ aString ] ifNotNil: [ outer find: aString among: someNames ]
]

{ #category : 'accessing' }
DLInstance >> name [

	^ name
]

{ #category : 'accessing' }
DLInstance >> nameOf: aString [
	"The full name of what is declared in me with this name."

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: name;
				  nextPut: $.;
				  nextPutAll: aString ]
]

{ #category : 'printing' }
DLInstance >> printOn: aStream [

	aStream nextPutAll: name
]

{ #category : 'initialization' }
DLInstance >> setName: aString outer: anInstanceOrNil [

	outer := anInstanceOrNil.
	name := outer ifNil: [ aString ] ifNotNil: [ outer nameOf: aString ]
]
