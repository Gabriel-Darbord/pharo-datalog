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
		'headers'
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
	"The parameters are those of Souffle: `delimiter` and `headers`."

	^ (self for: aRelation)
		  delimiter: (aDirective parameterAt: 'delimiter' ifAbsent: [ String tab ]);
		  headers: (aDirective parameterAt: 'headers' ifAbsent: [ 'false' ]) asString = 'true';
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
	parts := aString splitOn: delimiter.
	parts size < relation arity ifTrue: [ self refuse: aString line: anInteger ].
	^ (1 to: relation arity) collect: [ :each |
		  self valueOf: (parts at: each) kind: (relation kinds at: each) ifNot: [ self refuse: aString line: anInteger ] ]
]

{ #category : 'accessing' }
DLFactFile >> headers: aBoolean [
	"Is the first line the names of the columns?"

	headers := aBoolean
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
			relation add: (self factIn: text line: line) ]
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
	headers := false
]

{ #category : 'writing' }
DLFactFile >> textOf: aValue [
	"A float that is a small integer has no point, as in Souffle."

	^ (aValue isFloat and: [ aValue abs < 1.0e9 and: [ aValue fractionPart = 0.0 ] ])
		  ifTrue: [ aValue truncated asString ]
		  ifFalse: [ aValue asString ]
]

{ #category : 'reading' }
DLFactFile >> valueOf: aString kind: aKindOrNil ifNot: aBlock [
	"The whole text must be the number."

	| text |
	(aKindOrNil isNil or: [ aKindOrNil = #symbol ]) ifTrue: [ ^ aString ].
	text := aString trimBoth.
	((aKindOrNil = #float
		  ifTrue: [ '[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)([eE][+-]?[0-9]+)?|[+-]?(inf|nan)' ]
		  ifFalse: [ '[+-]?(0x[0-9a-fA-F]+|0b[01]+|[0-9]+)' ]) asRegex matches: text) ifFalse: [ ^ aBlock value ].
	^ [ (relation program arithmeticFor: aKindOrNil) convert: text ]
		  on: DLEvaluationError
		  do: [ :error | error return: aBlock value ]
]

{ #category : 'writing' }
DLFactFile >> write: someValues on: aStream [

	someValues ifEmpty: [ aStream nextPutAll: '()' ].
	someValues do: [ :each | aStream nextPutAll: (self textOf: each) ] separatedBy: [ aStream nextPutAll: delimiter ].
	aStream lf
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
