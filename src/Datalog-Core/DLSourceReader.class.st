"
I give the words of a program: those of its text, and those of the files that it includes. I do what the preprocessor of Souffle does for the lines that begin with `#`.

	(DLSourceReader on: '
		#define SIZE 3
		.decl p(x: number)
		p(SIZE).') tokens

A file is only read from the folders that I got, which a DLSourceFolders guards.

As in Souffle, the preprocessor sees the text of the program and the files of `#include`, and not the files of `.include`: no macro is replaced there.
"
Class {
	#name : 'DLSourceReader',
	#superclass : 'Object',
	#instVars : [
		'sources',
		'folders',
		'macros',
		'expansion',
		'visited',
		'count'
	],
	#category : 'Datalog-Core-Text',
	#package : 'Datalog-Core',
	#tag : 'Text'
}

{ #category : 'accessing' }
DLSourceReader class >> actions [
	"What to do for the word after a `#`."

	^ Dictionary newFromPairs:
		  #( 'define' define: 'undef' undefine: 'include' includeOfPreprocessor: 'error' stopAt: 'if' beginCondition: 'ifdef' beginCondition:
		     'ifndef' beginCondition: 'elif' changeBranch: 'else' changeBranch: 'endif' endCondition: )
]

{ #category : 'accessing' }
DLSourceReader class >> limit [
	"How many files a program can include. A file that includes itself has no other end."

	^ 1000
]

{ #category : 'instance creation' }
DLSourceReader class >> on: aString [

	^ self
		  on: aString
		  file: nil
		  folders: #(  )
		  wordSize: nil
]

{ #category : 'instance creation' }
DLSourceReader class >> on: aString file: aFileOrNil folders: someFolders wordSize: anIntegerOrNil [

	^ self new
		  setText: aString
		  file: aFileOrNil
		  folders: someFolders
		  wordSize: anIntegerOrNil
]

{ #category : 'conditions' }
DLSourceReader >> beginCondition: aToken [

	| holds |
	holds := self conditionHolds: aToken.
	sources last conditions add: aToken.
	holds ifFalse: [ self skipBranchThenTry: true ]
]

{ #category : 'conditions' }
DLSourceReader >> changeBranch: aToken [
	"The branch before was read, so the others are not."

	self noteBranch: aToken.
	self skipBranchThenTry: false
]

{ #category : 'files' }
DLSourceReader >> closeSource [

	sources removeLast.
	expansion push: sources last suspended.
	sources last suspended: #(  )
]

{ #category : 'conditions' }
DLSourceReader >> conditionHolds: aToken [

	| scanner words name |
	scanner := sources last scanner.
	(aToken value beginsWith: 'ifn') | (aToken value = 'ifdef') ifTrue: [
			name := scanner nextOfLine.
			name isIdentifier ifFalse: [ self refuse: '`#' , aToken value , '` needs a name' kind: #syntax at: aToken ].
			scanner skipRestOfLine.
			^ (macros includes: name value) = (aToken value = 'ifdef') ].
	words := self replaceDefinedIn: scanner conditionOfLine at: aToken.
	^ (DLCondition on: (DLMacroExpansion of: words macros: macros) at: aToken place) isTrue
]

{ #category : 'preprocessor' }
DLSourceReader >> define: aToken [

	| scanner name hasParameters words parameters |
	scanner := sources last scanner.
	name := scanner nextOfLine.
	name isIdentifier ifFalse: [ self refuse: '`#define` needs a name' kind: #syntax at: aToken ].
	hasParameters := scanner peek = $(.
	words := scanner restOfLine.
	hasParameters ifTrue: [
			parameters := self takeParametersFrom: words at: name.
			words := self quoteParameters: parameters in: words at: name ].
	(words isNotEmpty and: [ (words first is: '##') or: [ words last is: '##' ] ]) ifTrue: [
		self refuse: '`##` needs a word on each side' kind: #syntax at: name ].
	macros define: (DLMacro named: name value parameters: parameters body: words asArray)
]

{ #category : 'conditions' }
DLSourceReader >> endCondition: aToken [

	self haveConditionFor: aToken.
	sources last conditions removeLast.
	sources last scanner skipRestOfLine
]

{ #category : 'files' }
DLSourceReader >> enterOnceAt: aToken [
	"The second time that a file comes to its `.once`, the rest of the file is dropped."

	| source key |
	source := sources last.
	key := source file -> aToken place line.
	(visited includes: key) ifFalse: [
			visited add: key.
			^ self ].
	sources size = 1 ifFalse: [ self closeSource ]
]

{ #category : 'files' }
DLSourceReader >> follow: aToken [
	"Answer whether the word was for me."

	aToken isDirective ifFalse: [ ^ false ].
	aToken value = 'include' ifTrue: [
			self includeAt: aToken.
			^ true ].
	aToken value = 'once' ifTrue: [
			self enterOnceAt: aToken.
			^ true ].
	^ false
]

{ #category : 'conditions' }
DLSourceReader >> haveConditionFor: aToken [

	sources last conditions ifEmpty: [ self refuse: '`#' , aToken value , '` comes without an `#if`' kind: #syntax at: aToken ]
]

{ #category : 'files' }
DLSourceReader >> include: aNameToken hasMacros: aBoolean [

	| name file |
	name := aNameToken value.
	(count := count + 1) > self class limit ifTrue: [
			self
				refuse: 'The program includes more than ' , self class limit printString , ' files. Does one include itself?'
				kind: #include
				at: aNameToken ].
	folders isEmpty ifTrue: [ self refuse: 'No folder was given to read ' , name printString , ' from' kind: #include at: aNameToken ].
	file := folders find: name from: sources last folderOrNil ifNone: [ :isOutside |
			        self
				        refuse: (isOutside
						         ifTrue: [ name printString , ' leads out of the folders that were given' ]
						         ifFalse: [ 'There is no file ' , name printString ])
				        kind: #include
				        at: aNameToken ].
	sources last suspended: expansion takePending.
	sources add: (DLSource
			 on: file contents
			 file: file
			 name: name
			 hasMacros: aBoolean)
]

{ #category : 'files' }
DLSourceReader >> includeAt: aToken [

	| name |
	name := expansion next.
	name kind = #string ifFalse: [ self refuse: '`.include` needs the name of a file in quotes' kind: #syntax at: aToken ].
	self include: name hasMacros: false
]

{ #category : 'preprocessor' }
DLSourceReader >> includeOfPreprocessor: aToken [

	| words |
	words := DLMacroExpansion of: sources last scanner restOfLine macros: macros.
	(words size = 1 and: [ words first kind = #string ]) ifFalse: [
		self refuse: '`#include` needs the name of a file in quotes' kind: #syntax at: aToken ].
	self include: words first hasMacros: true
]

{ #category : 'conditions' }
DLSourceReader >> noteBranch: aToken [
	"The list remembers the `#else` in the place of its `#if`: no other branch can come after it."

	self haveConditionFor: aToken.
	sources last conditions last value = 'else' ifTrue: [
		self refuse: '`#' , aToken value , '` comes after an `#else`' kind: #syntax at: aToken ].
	aToken value = 'else' ifTrue: [
			sources last conditions
				removeLast;
				add: aToken ]
]

{ #category : 'preprocessor' }
DLSourceReader >> preprocess: aToken [
	"Do what a line that begins with `#` says. A line that only informs a compiler is dropped: `#line`, `#pragma`, and a number."

	| scanner selector |
	scanner := sources last scanner.
	(#( '' 'line' 'pragma' 'ident' 'warning' ) includes: aToken value) ifTrue: [ ^ scanner skipRestOfLine ].
	selector := self class actions
		            at: aToken value
		            ifAbsent: [ self refuse: 'Unknown line `#' , aToken value , '`' kind: #syntax at: aToken ].
	sources last hasMacros ifFalse: [
			self
				refuse: 'Souffle does not read `#' , aToken value , '` in a file of `.include`, only in one of `#include`'
				kind: #preprocessor
				at: aToken ].
	self perform: selector with: aToken
]

{ #category : 'private' }
DLSourceReader >> quoteParameters: someNames in: someTokens at: aToken [
	"Put each `#` and the parameter after it together, in one word."

	| words |
	words := OrderedCollection new.
	[ someTokens isEmpty ] whileFalse: [
			| token |
			token := someTokens removeFirst.
			(token is: '#') ifTrue: [
					| isSpaced |
					isSpaced := token isSpaced.
					token := someTokens ifEmpty: [ token ] ifNotEmpty: [ someTokens removeFirst ].
					(someNames includes: token value) ifFalse: [
						self refuse: '`#` in the macro ' , aToken value , ' needs one of its parameters' kind: #syntax at: aToken ].
					token := token quoted
						         isSpaced: isSpaced;
						         yourself ].
			words add: token ].
	^ words
]

{ #category : 'private' }
DLSourceReader >> refuse: aString kind: aSymbol at: aToken [

	DLProgramError refuse: aString kind: aSymbol at: aToken place
]

{ #category : 'preprocessor' }
DLSourceReader >> refuseParametersOf: aToken [

	self refuse: 'The parameters of the macro ' , aToken value , ' are not a list of names' kind: #syntax at: aToken
]

{ #category : 'conditions' }
DLSourceReader >> replaceDefinedIn: someTokens at: aToken [
	"`defined X` and `defined(X)` ask for the macro itself, so they come before the macros are replaced."

	| words |
	words := OrderedCollection new.
	[ someTokens isEmpty ] whileFalse: [
			| token name |
			token := someTokens removeFirst.
			(token is: 'defined') ifTrue: [
					| hasParenthesis |
					hasParenthesis := someTokens isNotEmpty and: [ someTokens first is: '(' ].
					hasParenthesis ifTrue: [ someTokens removeFirst ].
					name := someTokens ifEmpty: [ token ] ifNotEmpty: [ someTokens removeFirst ].
					(name isIdentifier and: [
						 name ~~ token and: [ hasParenthesis not or: [ someTokens isNotEmpty and: [ someTokens removeFirst is: ')' ] ] ] ])
						ifFalse: [ self refuse: '`defined` needs a name' kind: #syntax at: aToken ].
					token := DLToken
						         kind: #number
						         value: ((macros includes: name value)
								          ifTrue: [ 1 ]
								          ifFalse: [ 0 ])
						         place: token place ].
			words add: token ].
	^ words
]

{ #category : 'initialization' }
DLSourceReader >> setText: aString file: aFileOrNil folders: someFolders wordSize: anIntegerOrNil [
	"Souffle defines RAM_DOMAIN_SIZE, the number of bits of a number."

	folders := DLSourceFolders on: someFolders.
	macros := DLMacros new.
	macros define: (DLMacro
			 named: 'RAM_DOMAIN_SIZE'
			 parameters: nil
			 body: { (DLToken kind: #number value: (anIntegerOrNil ifNil: [ 64 ]) place: nil) }).
	expansion := DLMacroExpansion on: [ self word ] macros: macros.
	visited := Set new.
	count := 0.
	sources := OrderedCollection with: (DLSource
			            on: aString
			            file: aFileOrNil
			            name: nil
			            hasMacros: true)
]

{ #category : 'conditions' }
DLSourceReader >> skipBranchThenTry: aBoolean [
	"Drop the text until the branch that counts, or until the `#endif`. The `#if` in the text that is dropped have their own `#endif`."

	| source depth |
	source := sources last.
	depth := 0.
	[
		| line word |
		line := source scanner nextPreprocessorLine ifNil: [
			        self refuse: 'This `#' , source conditions last value , '` has no `#endif`' kind: #syntax at: source conditions last ].
		word := line value.
		(#( 'if' 'ifdef' 'ifndef' ) includes: word) ifTrue: [ depth := depth + 1 ].
		(depth = 0 and: [ #( 'elif' 'else' ) includes: word ]) ifTrue: [
				self noteBranch: line.
				(aBoolean and: [ word = 'else' or: [ self conditionHolds: line ] ]) ifTrue: [ ^ self ] ].
		word = 'endif' ifTrue: [
				depth = 0 ifTrue: [
						source scanner skipRestOfLine.
						^ source conditions removeLast ].
				depth := depth - 1 ] ] repeat
]

{ #category : 'preprocessor' }
DLSourceReader >> stopAt: aToken [

	self refuse: '`#error` stops the program: ' , sources last scanner takeRestOfLine trimBoth kind: #preprocessor at: aToken
]

{ #category : 'private' }
DLSourceReader >> takeParametersFrom: someTokens at: aToken [
	"The names between the parentheses. `...` can come last, and has a name of its own."

	| names |
	names := OrderedCollection new.
	someTokens removeFirst.
	(someTokens isNotEmpty and: [ someTokens first is: ')' ]) ifTrue: [
			someTokens removeFirst.
			^ names ].
	[
		| name separator |
		(self takeRestFrom: someTokens) ifTrue: [
				names add: DLMacro nameOfRest.
				^ names ].
		name := someTokens ifEmpty: [ nil ] ifNotEmpty: [ someTokens removeFirst ].
		separator := someTokens ifEmpty: [ nil ] ifNotEmpty: [ someTokens removeFirst ].
		separator isNil ifTrue: [ self refuseParametersOf: aToken ].
		(name isIdentifier and: [ (names includes: name value) not ]) ifFalse: [ self refuseParametersOf: aToken ].
		names add: name value.
		(separator is: ')') ifTrue: [ ^ names ].
		(separator is: ',') ifFalse: [ self refuseParametersOf: aToken ] ] repeat
]

{ #category : 'private' }
DLSourceReader >> takeRestFrom: someTokens [
	"Answer whether the parameters end here with `...`."

	(someTokens size >= 4 and: [ ((someTokens first: 4) collect: [ :each | each value ] as: Array) = #( '.' '.' '.' ')' ) ])
		ifFalse: [ ^ false ].
	someTokens removeFirst: 4.
	^ true
]

{ #category : 'reading' }
DLSourceReader >> tokens [

	| tokens token |
	tokens := OrderedCollection new.
	[
		token := expansion next.
		(self follow: token) ifFalse: [ tokens add: token ].
		token isEnd ] whileFalse.
	^ tokens
]

{ #category : 'preprocessor' }
DLSourceReader >> undefine: aToken [

	| name |
	name := sources last scanner nextOfLine.
	name isIdentifier ifFalse: [ self refuse: '`#undef` needs a name' kind: #syntax at: aToken ].
	sources last scanner skipRestOfLine.
	macros undefine: name value
]

{ #category : 'reading' }
DLSourceReader >> word [
	"The next word of the text that is open. A word where no macro counts hides itself."

	[
		| source token |
		source := sources last.
		token := source scanner next.
		token isPreprocessor
			ifTrue: [ self preprocess: token ]
			ifFalse: [
					token isEnd ifFalse: [
							^ (token isIdentifier and: [ source hasMacros not ])
								  ifTrue: [ token hiding: { token value } ]
								  ifFalse: [ token ] ].
					source conditions ifNotEmpty: [ :list |
						self refuse: 'This `#' , list last value , '` has no `#endif`' kind: #syntax at: list last ].
					sources size = 1 ifTrue: [ ^ token ].
					self closeSource ] ] repeat
]
