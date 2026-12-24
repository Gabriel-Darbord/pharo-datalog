"
I am a Set that spreads the hashes of my elements.

A Set puts an element at the place that its hash says, or at the next free one. The hashes of many compiled methods are neighbours, so a Set with all the methods of the image has to try thousands of places for one of them. I multiply the hash first.
"
Class {
	#name : 'DLObjectSet',
	#superclass : 'Set',
	#category : 'Datalog-Core-Storage',
	#package : 'Datalog-Core',
	#tag : 'Storage'
}

{ #category : 'instance creation' }
DLObjectSet class >> from: aCollection [
	"Answer the collection when it is a set already: nothing is copied."

	^ ({
		   Set.
		   self } includes: aCollection class)
		  ifTrue: [ aCollection ]
		  ifFalse: [ self withAll: aCollection ]
]

{ #category : 'private' }
DLObjectSet >> scanFor: anObject [

	| index start |
	index := start := anObject hash hashMultiply \\ array size + 1.
	[
		| element |
		element := array at: index.
		(element isNil or: [ element enclosedElement = anObject ]) ifTrue: [ ^ index ].
		(index := index \\ array size + 1) = start ] whileFalse.
	self errorNoFreeSpace
]

{ #category : 'private' }
DLObjectSet >> scanForEmptySlotFor: anObject [

	| index start |
	index := start := anObject hash hashMultiply \\ array size + 1.
	[
		(array at: index) ifNil: [ ^ index ].
		(index := index \\ array size + 1) = start ] whileFalse.
	self errorNoFreeSpace
]
