"
I cut the text of a program into words, and drop the comments.

	(DLScanner on: 'p(x) :- q(x), x > 1.') tokens
"
Class {
	#name : 'DLScanner',
	#superclass : 'Object',
	#instVars : [
		'text',
		'position',
		'line',
		'lineStart'
	],
	#category : 'Datalog-Core-Text',
	#package : 'Datalog-Core',
	#tag : 'Text'
}

{ #category : 'accessing' }
DLScanner class >> directives [

	^ #( 'decl' 'type' 'number_type' 'symbol_type' 'input' 'output' 'printsize' 'limitsize' 'pragma' 'plan' 'include' 'once' 'functor'
	     'comp' 'init' 'override' 'lattice' )
]

{ #category : 'instance creation' }
DLScanner class >> on: aString [

	^ self new setText: aString
]

{ #category : 'numbers' }
DLScanner >> address [
	"Four numbers with points between them are an address of the internet: one signed integer of 32 bits, as in Souffle. Answer nil for anything else."

	| end parts number |
	end := position.
	[ (text at: end ifAbsent: [ $  ]) isDigit or: [ (text at: end ifAbsent: [ $  ]) = $. ] ] whileTrue: [ end := end + 1 ].
	parts := (text copyFrom: position to: end - 1) splitOn: $..
	(parts size >= 4 and: [ (parts first: 4) allSatisfy: [ :each | each isNotEmpty ] ]) ifFalse: [ ^ nil ].
	parts := parts first: 4.
	position := position + (parts sum: [ :each | each size ]) + 3.
	number := parts inject: 0 into: [ :sum :each | sum * 256 + each asInteger ].
	^ number < (1 bitShift: 31)
		  ifTrue: [ number ]
		  ifFalse: [ number - (1 bitShift: 32) ]
]

{ #category : 'characters' }
DLScanner >> advance [

	| character |
	character := text at: position.
	position := position + 1.
	(character = Character lf or: [ character = Character cr and: [ self peek ~= Character lf ] ]) ifTrue: [
			line := line + 1.
			lineStart := position - 1 ].
	^ character
]

{ #category : 'words' }
DLScanner >> directive [
	"A point before a word can also end a rule, so only the words that are known count. Answer the word, or nil."

	| start word |
	start := position.
	(self peek: 1) ifNil: [ ^ nil ].
	(self peek: 1) isLetter ifFalse: [ ^ nil ].
	self advance.
	word := self takeWhile: [ :each | self isWordPart: each ].
	((self class directives includes: word) and: [ self peek isNil or: [ self peek isSeparator ] ]) ifTrue: [ ^ word ].
	position := start.
	^ nil
]

{ #category : 'words' }
DLScanner >> escaped [

	| place codes |
	place := self place.
	self advance.
	codes := #( $" 34 $\ 92 $a 7 $b 8 $f 12 $n 10 $r 13 $t 9 $v 11 ).
	codes pairsDo: [ :letter :code |
			self peek = letter ifTrue: [
					self advance.
					^ Character value: code ] ].
	self refuse: 'Unknown escape in a string' kind: #syntax at: place
]

{ #category : 'numbers' }
DLScanner >> integer: anInteger at: aPlace [

	self peek = $u ifFalse: [ ^ DLToken kind: #number value: anInteger place: aPlace ].
	self advance.
	^ DLToken kind: #unsigned value: anInteger place: aPlace
]

{ #category : 'numbers' }
DLScanner >> integerWithBase: anInteger at: aPlace [

	| digits |
	self
		advance;
		advance.
	digits := self takeWhile: [ :each | each asUppercase digitValue between: 0 and: anInteger - 1 ].
	digits ifEmpty: [ self refuse: 'This number has no digits' kind: #syntax at: aPlace ].
	^ self integer: (Integer readFrom: digits asUppercase base: anInteger) at: aPlace
]

{ #category : 'testing' }
DLScanner >> isLetter: aCharacter [

	^ aCharacter = $? or: [ aCharacter = $_ or: [ aCharacter isLetter and: [ aCharacter asInteger < 128 ] ] ]
]

{ #category : 'testing' }
DLScanner >> isWordPart: aCharacter [

	^ (self isLetter: aCharacter) or: [ aCharacter isDigit ]
]

{ #category : 'characters' }
DLScanner >> looksAt: aString [

	1 to: aString size do: [ :each | (self peek: each - 1) = (aString at: each) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'accessing' }
DLScanner >> next [

	| place character |
	self skipBlanks.
	place := self place.
	character := self peek ifNil: [ ^ DLToken kind: #end value: nil place: place ].
	character = $" ifTrue: [ ^ DLToken kind: #string value: self string place: place ].
	character isDigit ifTrue: [ ^ self numberAt: place ].
	(self isLetter: character) ifTrue: [ ^ self wordAt: place ].
	(character = $# and: [ position = (lineStart + 1) or: [ (text copyFrom: lineStart + 1 to: position - 1) isAllSeparators ] ])
		ifTrue: [ self refuse: 'Not supported here: preprocessor' kind: #unsupported at: place ].
	character = $. ifTrue: [ self directive ifNotNil: [ :name | ^ DLToken kind: #directive value: name place: place ] ].
	^ DLToken kind: #symbol value: (self symbolAt: place) place: place
]

{ #category : 'numbers' }
DLScanner >> numberAt: aPlace [

	| digits |
	(self looksAt: '0x') ifTrue: [ ^ self integerWithBase: 16 at: aPlace ].
	(self looksAt: '0b') ifTrue: [ ^ self integerWithBase: 2 at: aPlace ].
	self address ifNotNil: [ :number | ^ DLToken kind: #number value: number place: aPlace ].
	digits := self takeWhile: [ :each | each isDigit ].
	(self peek = $. and: [ (self peek: 1) isNotNil and: [ (self peek: 1) isDigit ] ]) ifTrue: [
			self advance.
			digits := digits , '.' , (self takeWhile: [ :each | each isDigit ]).
			^ DLToken kind: #float value: digits asNumber asFloat place: aPlace ].
	^ self integer: digits asInteger at: aPlace
]

{ #category : 'characters' }
DLScanner >> peek [

	^ self peek: 0
]

{ #category : 'characters' }
DLScanner >> peek: anInteger [
	"The character after so many others, or nil."

	^ text at: position + anInteger ifAbsent: [ nil ]
]

{ #category : 'characters' }
DLScanner >> place [

	^ DLPlace line: line column: position - lineStart
]

{ #category : 'errors' }
DLScanner >> refuse: aString kind: aSymbol at: aPlace [

	DLProgramError signalProblems: { (DLProblem kind: aSymbol text: aString node: (DLToken kind: #symbol value: '' place: aPlace)) }
]

{ #category : 'initialization' }
DLScanner >> setText: aString [

	text := aString.
	position := 1.
	line := 1.
	lineStart := 0
]

{ #category : 'words' }
DLScanner >> skipBlanks [

	[
		self takeWhile: [ :each | each isSeparator ].
		self skipComment ] whileTrue
]

{ #category : 'words' }
DLScanner >> skipComment [

	| place |
	(self looksAt: '//') ifTrue: [
			self takeWhile: [ :each | each ~= Character lf and: [ each ~= Character cr ] ].
			^ true ].
	(self looksAt: '/*') ifFalse: [ ^ false ].
	place := self place.
	self
		advance;
		advance.
	[ self looksAt: '*/' ] whileFalse: [
			self peek ifNil: [ self refuse: 'This comment has no end' kind: #syntax at: place ].
			self advance ].
	self
		advance;
		advance.
	^ true
]

{ #category : 'words' }
DLScanner >> string [

	| place |
	place := self place.
	self advance.
	^ String streamContents: [ :stream |
			  [ self peek = $" ] whileFalse: [
					  (self peek isNil or: [ self peek = Character lf ]) ifTrue: [ self refuse: 'This string has no end' kind: #syntax at: place ].
					  stream nextPut: (self peek = $\
							   ifTrue: [ self escaped ]
							   ifFalse: [ self advance ]) ].
			  self advance ]
]

{ #category : 'words' }
DLScanner >> symbolAt: aPlace [

	#( ':-' '<=' '>=' '!=' '<:' ) do: [ :each |
			(self looksAt: each) ifTrue: [
					self
						advance;
						advance.
					^ each ] ].
	('()[]{},;.:|=<>!+-*/%^$@' includes: self peek) ifFalse: [
		self refuse: 'Unexpected character ' , self peek asString kind: #syntax at: aPlace ].
	^ self advance asString
]

{ #category : 'characters' }
DLScanner >> takeWhile: aBlock [

	| start |
	start := position.
	[ self peek isNotNil and: [ aBlock value: self peek ] ] whileTrue: [ self advance ].
	^ text copyFrom: start to: position - 1
]

{ #category : 'accessing' }
DLScanner >> tokens [

	| tokens |
	tokens := OrderedCollection new.
	[ tokens isEmpty or: [ tokens last isEnd not ] ] whileTrue: [ tokens add: self next ].
	^ tokens
]

{ #category : 'words' }
DLScanner >> wordAt: aPlace [

	| word |
	word := self takeWhile: [ :each | self isWordPart: each ].
	^ word = '_'
		  ifTrue: [ DLToken kind: #symbol value: word place: aPlace ]
		  ifFalse: [ DLToken kind: #identifier value: word place: aPlace ]
]
