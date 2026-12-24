"
I make the records of a program, and keep one of each: two equal records are then the same object, and comparing two long lists costs nothing.
I hold them weakly. A record that no fact has any more is gone.
"
Class {
	#name : 'DLRecords',
	#superclass : 'Object',
	#instVars : [
		'known',
		'open'
	],
	#category : 'Datalog-Core-Records',
	#package : 'Datalog-Core',
	#tag : 'Records'
}

{ #category : 'initialization' }
DLRecords >> initialize [

	super initialize.
	known := WeakSet new.
	open := IdentitySet new
]

{ #category : 'private' }
DLRecords >> keep: aRecord [
	"Answer the one that I have already, if any."

	^ known like: aRecord ifAbsent: [ known add: aRecord ]
]

{ #category : 'accessing' }
DLRecords >> tag: aString withAll: someObjects [
	"With nil for a tag, a plain record."

	^ self keep: (aString ifNil: [ DLRecord withAll: someObjects ] ifNotNil: [ DLTaggedRecord tag: aString withAll: someObjects ])
]

{ #category : 'converting' }
DLRecords >> whileReading: anObject do: aBlock ifInItself: anotherBlock [
	"An Array that contains itself has no end: give up at the second time."

	(open includes: anObject) ifTrue: [ ^ anotherBlock value ].
	open add: anObject.
	^ aBlock ensure: [ open remove: anObject ]
]

{ #category : 'accessing' }
DLRecords >> withAll: someObjects [

	^ self keep: (DLRecord withAll: someObjects)
]
