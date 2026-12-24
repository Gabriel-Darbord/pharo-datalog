"
I am a place in the text of a program: a line and a column, both from 1. For a text that another one includes, I name its file, and for a copy of a rule in an instance of a component, the instance.
"
Class {
	#name : 'DLPlace',
	#superclass : 'Object',
	#instVars : [
		'line',
		'column',
		'instance',
		'file'
	],
	#category : 'Datalog-Core-Text',
	#package : 'Datalog-Core',
	#tag : 'Text'
}

{ #category : 'instance creation' }
DLPlace class >> line: anInteger column: anotherInteger [

	^ self new setLine: anInteger column: anotherInteger
]

{ #category : 'instance creation' }
DLPlace class >> line: anInteger column: anotherInteger file: aStringOrNil [

	^ self new
		  setLine: anInteger column: anotherInteger;
		  setFile: aStringOrNil;
		  yourself
]

{ #category : 'accessing' }
DLPlace >> column [

	^ column
]

{ #category : 'accessing' }
DLPlace >> file [
	"The name of the file, as the `.include` says it, or nil in the text of the program itself."

	^ file
]

{ #category : 'copying' }
DLPlace >> in: aString [
	"Answer the same place, in an instance of the component that is there."

	^ self copy setInstance: aString
]

{ #category : 'accessing' }
DLPlace >> instance [
	"The name of the instance of a component, or nil."

	^ instance
]

{ #category : 'accessing' }
DLPlace >> line [

	^ line
]

{ #category : 'printing' }
DLPlace >> printOn: aStream [

	file ifNotNil: [
			aStream
				nextPutAll: file;
				nextPutAll: ', ' ].
	aStream
		nextPutAll: 'line ';
		print: line;
		nextPutAll: ', column ';
		print: column.
	instance ifNotNil: [
			aStream
				nextPutAll: ', in the instance ';
				nextPutAll: instance ]
]

{ #category : 'initialization' }
DLPlace >> setFile: aStringOrNil [

	file := aStringOrNil
]

{ #category : 'initialization' }
DLPlace >> setInstance: aString [

	instance := aString
]

{ #category : 'initialization' }
DLPlace >> setLine: anInteger column: anotherInteger [

	line := anInteger.
	column := anotherInteger
]
