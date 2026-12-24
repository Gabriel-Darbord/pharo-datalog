"
I am a place in the text of a program: a line and a column, both from 1.
"
Class {
	#name : 'DLPlace',
	#superclass : 'Object',
	#instVars : [
		'line',
		'column'
	],
	#category : 'Datalog-Core-Text',
	#package : 'Datalog-Core',
	#tag : 'Text'
}

{ #category : 'instance creation' }
DLPlace class >> line: anInteger column: anotherInteger [

	^ self new setLine: anInteger column: anotherInteger
]

{ #category : 'accessing' }
DLPlace >> column [

	^ column
]

{ #category : 'accessing' }
DLPlace >> line [

	^ line
]

{ #category : 'printing' }
DLPlace >> printOn: aStream [

	aStream
		nextPutAll: 'line ';
		print: line;
		nextPutAll: ', column ';
		print: column
]

{ #category : 'initialization' }
DLPlace >> setLine: anInteger column: anotherInteger [

	line := anInteger.
	column := anotherInteger
]
