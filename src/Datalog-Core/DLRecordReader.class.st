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

	| text value |
	text := aString readStream.
	value := self readFrom: text kind: aKind ifNot: aBlock.
	text atEnd ifFalse: [ ^ aBlock value ].
	^ value
]

{ #category : 'private' }
DLRecordReader >> readFields: someFields until: aCharacter [

	| values |
	values := Array new: someFields size.
	someFields withIndexDo: [ :each :index |
			index > 1 ifTrue: [ self expect: $, ].
			values at: index put: (self readKind: (program types kindOf: each typeName) until: aCharacter) ].
	self expect: aCharacter.
	^ values
]

{ #category : 'reading' }
DLRecordReader >> readFrom: aStream kind: aKind ifNot: aBlock [
	"Read the value that comes next, and leave the stream after it."

	stream := aStream.
	failure := [ ^ aBlock value ].
	^ self readRecord: (program arithmeticFor: aKind) type
]

{ #category : 'private' }
DLRecordReader >> readKind: aKindOrNil until: aCharacter [
	"The character ends the record that the value is in."

	stream skipSeparators.
	(aKindOrNil isNil or: [ aKindOrNil = #symbol ]) ifTrue: [ ^ self readSymbolUntil: aCharacter ].
	(DLTypes primitives includes: aKindOrNil) ifFalse: [ ^ self readRecord: (program arithmeticFor: aKindOrNil) type ].
	^ file valueOf: (self upToCommaOr: aCharacter) trimRight kind: aKindOrNil ifNot: failure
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
	aType isSum ifFalse: [
			stream skipSeparators.
			self peekForNil ifTrue: [ ^ nil ].
			self expect: $[.
			^ program records tag: nil withAll: (self readFields: aType fields until: $]) ].
	self expect: $$.
	tag := self readName.
	fields := (aType fieldsOf: tag) ifNil: [ self fail ].
	fields ifEmpty: [ ^ program records tag: tag withAll: #(  ) ].
	self expect: $(.
	^ program records tag: tag withAll: (self readFields: fields until: $))
]

{ #category : 'private' }
DLRecordReader >> readSymbolUntil: aCharacter [

	(stream peekFor: $") ifFalse: [ ^ self upToCommaOr: aCharacter ].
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
DLRecordReader >> upToCommaOr: aCharacter [
	"A text without quotes ends at the first of these, whatever is in it. Other brackets are characters like the others, as in Souffle."

	^ String streamContents: [ :text |
			  [
				  stream atEnd ifTrue: [ self fail ].
				  stream peek = $, or: [ stream peek = aCharacter ] ] whileFalse: [ text nextPut: stream next ] ]
]
