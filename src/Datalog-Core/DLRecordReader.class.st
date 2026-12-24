"
I read one record, or one value of a sum type, in a line of a file of facts: `[1, [2, nil]]`, `$Circle(3)`, `$Empty`.
The type says what comes next. A string ends at the next comma or at the end of its record. One with a comma in it is between quotes, with a backslash before a quote.
"
Class {
	#name : 'DLRecordReader',
	#superclass : 'Object',
	#instVars : [
		'file',
		'program',
		'stream',
		'failure'
	],
	#category : 'Datalog-Core-Files',
	#package : 'Datalog-Core',
	#tag : 'Files'
}

{ #category : 'instance creation' }
DLRecordReader class >> for: aFactFile in: aProgram [
	"The file reads the numbers."

	^ self new
		  setFile: aFactFile program: aProgram;
		  yourself
]

{ #category : 'private' }
DLRecordReader >> expect: aCharacter [

	stream skipSeparators.
	(stream peekFor: aCharacter) ifFalse: [ self fail ]
]

{ #category : 'private' }
DLRecordReader >> fail [

	^ failure value
]

{ #category : 'private' }
DLRecordReader >> next [

	^ stream next ifNil: [ self fail ]
]

{ #category : 'private' }
DLRecordReader >> peekForNil [

	| start |
	start := stream position.
	(stream next: (3 min: stream size - start)) = 'nil' ifTrue: [ ^ true ].
	stream position: start.
	^ false
]

{ #category : 'reading' }
DLRecordReader >> read: aString kind: aKind ifNot: aBlock [
	"The whole text must be the value."

	| value |
	stream := aString readStream.
	failure := [ ^ aBlock value ].
	value := self readKind: aKind.
	stream atEnd ifFalse: [ self fail ].
	^ value
]

{ #category : 'private' }
DLRecordReader >> readFields: someFields until: aCharacter [

	| values |
	values := Array new: someFields size.
	someFields withIndexDo: [ :each :index |
			index > 1 ifTrue: [ self expect: $, ].
			values at: index put: (self readKind: (program types kindOf: each typeName)) ].
	self expect: aCharacter.
	^ values
]

{ #category : 'private' }
DLRecordReader >> readKind: aKindOrNil [

	| text |
	stream skipSeparators.
	(aKindOrNil isNil or: [ aKindOrNil = #symbol ]) ifTrue: [ ^ self readSymbol ].
	(DLTypes primitives includes: aKindOrNil) ifFalse: [ ^ self readRecord: (program arithmeticFor: aKindOrNil) type ].
	text := self upToEndOfValue trimRight.
	^ file valueOf: text kind: aKindOrNil ifNot: failure
]

{ #category : 'private' }
DLRecordReader >> readName [

	^ String streamContents: [ :name |
			  [ stream atEnd not and: [ stream peek isAlphaNumeric or: [ '_?.' includes: stream peek ] ] ] whileTrue: [
				  name nextPut: stream next ] ]
]

{ #category : 'private' }
DLRecordReader >> readRecord: aType [

	| tag fields |
	aType isSum
		ifTrue: [
				self expect: $$.
				tag := self readName.
				fields := (aType fieldsOf: tag) ifNil: [ self fail ].
				fields ifEmpty: [ ^ program records tag: tag withAll: #(  ) ].
				self expect: $( ]
		ifFalse: [
				self peekForNil ifTrue: [ ^ nil ].
				fields := aType fields.
				self expect: $[ ].
	^ program records tag: tag withAll: (self readFields: fields until: (aType isSum
				    ifTrue: [ $) ]
				    ifFalse: [ $] ]))
]

{ #category : 'private' }
DLRecordReader >> readSymbol [

	(stream peekFor: $") ifFalse: [ ^ self upToEndOfValue ].
	^ String streamContents: [ :symbol |
			  | next |
			  [ (next := self next) = $" ] whileFalse: [
					  symbol nextPut: (next = $\
							   ifTrue: [ self next ]
							   ifFalse: [ next ]) ] ]
]

{ #category : 'initialization' }
DLRecordReader >> setFile: aFactFile program: aProgram [

	file := aFactFile.
	program := aProgram
]

{ #category : 'private' }
DLRecordReader >> upToEndOfValue [
	"A text without quotes ends at the first of these, whatever is in it."

	^ String streamContents: [ :text |
			  [
				  stream atEnd ifTrue: [ self fail ].
				  ',])' includes: stream peek ] whileFalse: [ text nextPut: stream next ] ]
]
