"
I read and write the facts of a relation as lines of text, in the form that Soufflé uses: a fact on each line, and a tab between its values.

	| road |
	road := DLProgram new relation: 'road' columns: { 'from' -> 'symbol'. 'km' -> 'number' }.
	(DLFactFile for: road)
		delimiter: ',';
		readFrom: 'Lille,225' readStream.
	road asArray ""#( #( 'Lille' 225 ) )""

The type of a column says what a text stands for. In a column without a type, it stays a string.

A string is written as it is. One with a delimiter or an end of line in it cannot be read back.
"
Class {
	#name : 'DLFactFile',
	#superclass : 'Object',
	#instVars : [
		'relation',
		'delimiter',
		'headers',
		'patterns',
		'isCompressed'
	],
	#category : 'Datalog-Core-Files',
	#package : 'Datalog-Core',
	#tag : 'Files'
}

{ #category : 'instance creation' }
DLFactFile class >> for: aRelation [

	^ self new setRelation: aRelation
]

{ #category : 'instance creation' }
DLFactFile class >> for: aRelation directive: aDirective [
	"The parameters are those of Souffle: `delimiter`, `headers` and `compress`, or `format` for a file in JSON."

	aDirective isJson ifTrue: [
			^ (DLJsonFile for: aRelation)
				  isNamed: (aDirective parameterAt: 'format' ifAbsent: [ 'list' ]) = 'object';
				  yourself ].
	^ (self for: aRelation)
		  delimiter: (aDirective parameterAt: 'delimiter' ifAbsent: [ String tab ]);
		  headers: (aDirective parameterAt: 'headers' ifAbsent: [ 'false' ]) asString = 'true';
		  isCompressed: aDirective isCompressed;
		  yourself
]

{ #category : 'accessing' }
DLFactFile >> delimiter: aString [
	"What stands between two values: a tab, unless I am told otherwise."

	delimiter := aString
]

{ #category : 'reading' }
DLFactFile >> factIn: aString line: anInteger [

	| parts |
	relation arity = 0 ifTrue: [ ^ #(  ) ].
	parts := self split: aString.
	parts size < relation arity ifTrue: [ self refuse: aString line: anInteger ].
	^ (1 to: relation arity) collect: [ :each |
		  self valueOf: (parts at: each) kind: (relation kinds at: each) ifNot: [ self refuse: aString line: anInteger ] ]
]

{ #category : 'accessing' }
DLFactFile >> headers: aBoolean [
	"Is the first line the names of the columns?"

	headers := aBoolean
]

{ #category : 'initialization' }
DLFactFile >> isCompressed: aBoolean [
	"Do I write in the form of gzip?"

	isCompressed := aBoolean
]

{ #category : 'testing' }
DLFactFile >> isRecord: aKindOrNil [

	^ aKindOrNil isNotNil and: [ (DLTypes primitives includes: aKindOrNil) not ]
]

{ #category : 'private' }
DLFactFile >> patternFor: aKind [
	"What a number looks like. It is made once for a file, which can have many numbers."

	^ patterns at: aKind ifAbsentPut: [
			  (aKind = #float
				   ifTrue: [ '[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)([eE][+-]?[0-9]+)?|[+-]?([iI][nN][fF]([iI][nN][iI][tT][yY])?|[nN][aA][nN])' ]
				   ifFalse: [ '[+-]?(0x[0-9a-fA-F]+|0b[01]+|[0-9]+)' ]) asRegex ]
]

{ #category : 'reading' }
DLFactFile >> readFile: aFile [
	"As Souffle, I see by its first bytes that a file is compressed with gzip."

	| isCompressed bytes |
	isCompressed := (aFile binaryReadStreamDo: [ :stream | (stream next: 2) asByteArray ]) = #[ 16r1F 16r8B ].
	isCompressed ifFalse: [ ^ aFile readStreamDo: [ :stream | self readFrom: stream ] ].
	bytes := aFile binaryReadStreamDo: [ :stream | stream upToEnd ].
	self readFrom: (self unpack: bytes from: aFile) utf8Decoded readStream
]

{ #category : 'reading' }
DLFactFile >> readFrom: aStream [
	"Add a fact to the relation for each line."

	| line text |
	headers ifTrue: [ aStream upTo: Character lf ].
	line := headers asBit.
	[ aStream atEnd ] whileFalse: [
			line := line + 1.
			text := aStream upTo: Character lf.
			(text isNotEmpty and: [ text last = Character cr ]) ifTrue: [ text := text allButLast ].
			relation addTuple: (self factIn: text line: line) ]
]

{ #category : 'reading' }
DLFactFile >> refuse: aString line: anInteger [

	(DLFileError relationNamed: relation name line: anInteger) signal: (String streamContents: [ :stream |
				 stream
					 nextPutAll: 'Line ';
					 print: anInteger;
					 nextPutAll: ' is not a fact of ';
					 print: relation;
					 nextPutAll: ': ';
					 nextPutAll: aString ])
]

{ #category : 'initialization' }
DLFactFile >> setRelation: aRelation [

	relation := aRelation.
	delimiter := String tab.
	headers := false.
	isCompressed := false.
	patterns := Dictionary new
]

{ #category : 'private' }
DLFactFile >> split: aString [
	"A comma between two values of a record does not end the record."

	| parts depth start |
	((delimiter includes: $,) and: [ relation kinds anySatisfy: [ :each | self isRecord: each ] ]) ifFalse: [
		^ aString splitOn: delimiter ].
	parts := OrderedCollection new.
	depth := 0.
	start := 1.
	aString withIndexDo: [ :each :index |
			('[(' includes: each) ifTrue: [ depth := depth + 1 ].
			('])' includes: each) ifTrue: [ depth := depth - 1 ].
			(depth = 0 and: [ index >= start and: [ aString includesSubstring: delimiter at: index ] ]) ifTrue: [
					parts add: (aString copyFrom: start to: index - 1).
					start := index + delimiter size ] ].
	^ parts
		  add: (aString copyFrom: start to: aString size);
		  yourself
]

{ #category : 'writing' }
DLFactFile >> textOf: aValue [
	"A float that is a small integer has no point, as in Souffle."

	aValue isFloat ifFalse: [ ^ aValue asString ].
	aValue isFinite ifFalse: [ ^ (relation program arithmeticFor: #symbol) convert: aValue ].
	^ (aValue abs < 1.0e9 and: [ aValue fractionPart = 0.0 ])
		  ifTrue: [ aValue truncated asString ]
		  ifFalse: [ aValue asString ]
]

{ #category : 'private' }
DLFactFile >> unpack: someBytes from: aFile [
	"The stream of Pharo has no error of its own for bytes that are not what they say."

	^ [ (GZipReadStream on: someBytes) upToEnd asByteArray ]
		  on: Error
		  do: [ (DLFileError relationNamed: relation name line: nil) signal: aFile pathString , ' cannot be unpacked' ]
]

{ #category : 'reading' }
DLFactFile >> valueOf: aString kind: aKindOrNil ifNot: aBlock [
	"The whole text must be the number, or the record."

	| text |
	(aKindOrNil isNil or: [ aKindOrNil = #symbol ]) ifTrue: [ ^ aString ].
	(self isRecord: aKindOrNil) ifTrue: [
		^ (DLRecordReader for: self in: relation program) read: aString kind: aKindOrNil ifNot: aBlock ].
	text := aString trimBoth.
	((self patternFor: aKindOrNil) matches: text) ifFalse: [ ^ aBlock value ].
	^ [ (relation program arithmeticFor: aKindOrNil) convert: text ]
		  on: DLEvaluationError
		  do: [ :error | error return: aBlock value ]
]

{ #category : 'writing' }
DLFactFile >> write: someValues on: aStream [

	someValues ifEmpty: [ aStream nextPutAll: '()' ].
	someValues do: [ :each | self writeValue: each on: aStream ] separatedBy: [ aStream nextPutAll: delimiter ].
	aStream lf
]

{ #category : 'private' }
DLFactFile >> write: aRecord on: aStream between: aCharacter and: anotherCharacter [

	aStream nextPut: aCharacter.
	1 to: aRecord size do: [ :each |
			each > 1 ifTrue: [ aStream nextPutAll: ', ' ].
			self writeValue: (aRecord at: each) on: aStream ].
	aStream nextPut: anotherCharacter
]

{ #category : 'writing' }
DLFactFile >> writeFile: aFile [

	aFile ensureDelete.
	isCompressed ifFalse: [ ^ aFile writeStreamDo: [ :stream | self writeOn: stream ] ].
	aFile binaryWriteStreamDo: [ :stream |
			(GZipWriteStream on: stream)
				nextPutAll: (String streamContents: [ :text | self writeOn: text ]) utf8Encoded;
				close ]
]

{ #category : 'writing' }
DLFactFile >> writeOn: aStream [

	headers ifTrue: [ self write: (relation columns collect: [ :each | each name ]) on: aStream ].
	relation do: [ :each | self write: each on: aStream ]
]

{ #category : 'writing' }
DLFactFile >> writeTitledOn: aStream [
	"As Souffle shows a relation in a terminal."

	aStream
		nextPutAll: '---------------';
		lf;
		nextPutAll: relation name;
		lf.
	headers ifTrue: [ self write: (relation columns collect: [ :each | each name ]) on: aStream ].
	aStream
		nextPutAll: '===============';
		lf.
	relation do: [ :each | self write: each on: aStream ].
	aStream
		nextPutAll: '===============';
		lf
]

{ #category : 'private' }
DLFactFile >> writeValue: aValue on: aStream [

	aValue ifNil: [ ^ aStream nextPutAll: 'nil' ].
	(aValue isKindOf: DLRecord) ifFalse: [ ^ aStream nextPutAll: (self textOf: aValue) ].
	aValue tag
		ifNil: [
				self
					write: aValue
					on: aStream
					between: $[
					and: $] ]
		ifNotNil: [ :tag |
				aStream
					nextPut: $$;
					nextPutAll: tag.
				aValue isEmpty ifFalse: [
						self
							write: aValue
							on: aStream
							between: $(
							and: $) ] ]
]
