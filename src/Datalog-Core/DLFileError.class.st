"
I say that a file of facts cannot be read or written: the relation, and the number of the line when one is wrong.
"
Class {
	#name : 'DLFileError',
	#superclass : 'DLError',
	#instVars : [
		'relationName',
		'line'
	],
	#category : 'Datalog-Core-Errors',
	#package : 'Datalog-Core',
	#tag : 'Errors'
}

{ #category : 'instance creation' }
DLFileError class >> relationNamed: aString line: anIntegerOrNil [

	^ self new setRelationName: aString line: anIntegerOrNil
]

{ #category : 'accessing' }
DLFileError >> line [
	"The number of the line that is wrong, or nil when it is the whole file."

	^ line
]

{ #category : 'accessing' }
DLFileError >> relationName [

	^ relationName
]

{ #category : 'initialization' }
DLFileError >> setRelationName: aString line: anIntegerOrNil [

	relationName := aString.
	line := anIntegerOrNil
]
