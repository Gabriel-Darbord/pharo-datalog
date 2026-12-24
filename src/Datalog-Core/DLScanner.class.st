"
I cut a text into words, and drop the comments.

	(DLScanner on: 'p(x) :- q(x), x > 1.') tokens

I know nothing of macros and of other files: a DLSourceReader asks me for the words one after the other. For a line that begins with `#`, it asks for the rest of the line, where a few more symbols have a meaning.
"
Class {
	#name : 'DLScanner',
	#superclass : 'Object',
	#instVars : [
		'text',
		'position',
		'line',
		'lineStart',
		'file',
		'mode'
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

{ #category : 'instance creation' }
DLScanner class >> on: aString file: aNameOrNil [

	^ (self on: aString)
		  file: aNameOrNil;
		  yourself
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

{ #category : 'private' }
DLScanner >> characters [
	"The symbols of one character."

	mode = #macro ifTrue: [ ^ '()[]{},;.:|=<>!+-*/%^$@#' ].
	mode = #condition ifTrue: [ ^ '()|=<>!+-*/%^&~' ].
	^ '()[]{},;.:|=<>!+-*/%^$@'
]

{ #category : 'lines of the preprocessor' }
DLScanner >> conditionOfLine [
	"The words until the end of the line, with the operators of an `#if`."

	^ self restOfLineAs: #condition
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

{ #category : 'accessing' }
DLScanner >> file: aNameOrNil [
	"The name that the places say."

	file := aNameOrNil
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

{ #category : 'lines of the preprocessor' }
DLScanner >> isAtHash [
	"Is there a `#` here, with nothing before it on the line?"

	^ self peek = $# and: [ position = (lineStart + 1) or: [ (text copyFrom: lineStart + 1 to: position - 1) isAllSeparators ] ]
]

{ #category : 'private' }
DLScanner >> isBlank: aCharacter [
	"The end of a line is not a blank when only the line counts."

	^ aCharacter isSeparator and: [ mode isNil or: [ (self isEndOfLine: aCharacter) not ] ]
]

{ #category : 'private' }
DLScanner >> isEndOfLine: aCharacter [

	^ aCharacter = Character lf or: [ aCharacter = Character cr ]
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

	| start isSpaced |
	start := position.
	self skipBlanks.
	isSpaced := position > start.
	^ (self tokenAt: self place)
		  isSpaced: isSpaced;
		  yourself
]

{ #category : 'lines of the preprocessor' }
DLScanner >> nextOfLine [
	"The next word of a line that begins with `#`. At the end of the line, it is the end."

	| token |
	mode := #macro.
	token := self next.
	mode := nil.
	^ token
]

{ #category : 'lines of the preprocessor' }
DLScanner >> nextPreprocessorLine [
	"Skip the text until the next line that begins with `#`. Answer the word after it, or nil when there is none."

	[
		self skipBlanks.
		self peek ifNil: [ ^ nil ].
		self isAtHash ifTrue: [ ^ self next ].
		self skipRestOfLine ] repeat
]

{ #category : 'numbers' }
DLScanner >> numberAt: aPlace [

	| start |
	start := position.
	^ (self valueOfNumberAt: aPlace)
		  text: (text copyFrom: start to: position - 1);
		  yourself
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

	^ DLPlace line: line column: position - lineStart file: file
]

{ #category : 'lines of the preprocessor' }
DLScanner >> preprocessorAt: aPlace [

	| word |
	self advance.
	mode := #macro.
	self skipBlanks.
	mode := nil.
	word := (self peek isNotNil and: [ self isLetter: self peek ])
		        ifTrue: [ self takeWhile: [ :each | self isWordPart: each ] ]
		        ifFalse: [ '' ].
	^ DLToken kind: #preprocessor value: word place: aPlace
]

{ #category : 'errors' }
DLScanner >> refuse: aString kind: aSymbol at: aPlace [

	DLProgramError refuse: aString kind: aSymbol at: aPlace
]

{ #category : 'lines of the preprocessor' }
DLScanner >> restOfLine [
	"The words until the end of the line, with the operators of a `#define`."

	^ self restOfLineAs: #macro
]

{ #category : 'lines of the preprocessor' }
DLScanner >> restOfLineAs: aSymbol [

	| tokens token |
	tokens := OrderedCollection new.
	mode := aSymbol.
	[
		token := self next.
		token isEnd ] whileFalse: [ tokens add: token ].
	mode := nil.
	^ tokens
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
		self takeWhile: [ :each | self isBlank: each ].
		self skipLineBreak or: [ self skipComment ] ] whileTrue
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

{ #category : 'private' }
DLScanner >> skipLineBreak [
	"A `\` at the end of a line joins it with the next one."

	(self peek = $\ and: [ (self peek: 1) isNotNil and: [ self isEndOfLine: (self peek: 1) ] ]) ifFalse: [ ^ false ].
	self
		advance;
		advance.
	((self peek: -1) = Character cr and: [ self peek = Character lf ]) ifTrue: [ self advance ].
	^ true
]

{ #category : 'lines of the preprocessor' }
DLScanner >> skipRestOfLine [
	"The text can be anything: an `#if` can hide what is not Datalog."

	[ self peek isNil or: [ self isEndOfLine: self peek ] ] whileFalse: [
			(self skipLineBreak or: [ self skipComment ]) ifFalse: [
				(self advance = $" and: [ self peek isNotNil ]) ifTrue: [ self skipRestOfString ] ] ]
]

{ #category : 'lines of the preprocessor' }
DLScanner >> skipRestOfString [

	[ self peek isNil or: [ self isEndOfLine: self peek ] ] whileFalse: [
			| character |
			character := self advance.
			character = $" ifTrue: [ ^ self ].
			(character = $\ and: [ self peek isNotNil and: [ (self isEndOfLine: self peek) not ] ]) ifTrue: [ self advance ] ]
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

	self symbols do: [ :each |
			(self looksAt: each) ifTrue: [
					self
						advance;
						advance.
					^ each ] ].
	(self characters includes: self peek) ifFalse: [
		self refuse: 'Unexpected character ' , self peek asString kind: #syntax at: aPlace ].
	^ self advance asString
]

{ #category : 'private' }
DLScanner >> symbols [
	"The symbols of two characters."

	mode = #macro ifTrue: [ ^ #( '##' ':-' '<=' '>=' '!=' '<:' ) ].
	mode = #condition ifTrue: [ ^ #( '&&' '||' '==' '!=' '<=' '>=' '<<' '>>' ) ].
	^ #( ':-' '<=' '>=' '!=' '<:' )
]

{ #category : 'lines of the preprocessor' }
DLScanner >> takeRestOfLine [

	| start |
	start := position.
	self skipRestOfLine.
	^ text copyFrom: start to: position - 1
]

{ #category : 'characters' }
DLScanner >> takeWhile: aBlock [

	| start |
	start := position.
	[ self peek isNotNil and: [ aBlock value: self peek ] ] whileTrue: [ self advance ].
	^ text copyFrom: start to: position - 1
]

{ #category : 'private' }
DLScanner >> tokenAt: aPlace [

	| character start |
	character := self peek ifNil: [ ^ DLToken kind: #end value: nil place: aPlace ].
	(mode isNotNil and: [ self isEndOfLine: character ]) ifTrue: [ ^ DLToken kind: #end value: nil place: aPlace ].
	character = $" ifTrue: [
			start := position.
			^ (DLToken kind: #string value: self string place: aPlace)
				  text: (text copyFrom: start to: position - 1);
				  yourself ].
	character isDigit ifTrue: [ ^ self numberAt: aPlace ].
	(self isLetter: character) ifTrue: [ ^ self wordAt: aPlace ].
	(mode isNil and: [ self isAtHash ]) ifTrue: [ ^ self preprocessorAt: aPlace ].
	character = $. ifTrue: [ self directive ifNotNil: [ :name | ^ DLToken kind: #directive value: name place: aPlace ] ].
	^ DLToken kind: #symbol value: (self symbolAt: aPlace) place: aPlace
]

{ #category : 'accessing' }
DLScanner >> tokens [

	| tokens |
	tokens := OrderedCollection new.
	[ tokens isEmpty or: [ tokens last isEnd not ] ] whileTrue: [ tokens add: self next ].
	^ tokens
]

{ #category : 'numbers' }
DLScanner >> valueOfNumberAt: aPlace [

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

{ #category : 'words' }
DLScanner >> wordAt: aPlace [

	| word |
	word := self takeWhile: [ :each | self isWordPart: each ].
	^ word = '_'
		  ifTrue: [ DLToken kind: #symbol value: word place: aPlace ]
		  ifFalse: [ DLToken kind: #identifier value: word place: aPlace ]
]
