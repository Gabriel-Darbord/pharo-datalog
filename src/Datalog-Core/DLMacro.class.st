"
I am what a `#define` says: a name, the words to put in its place, and the names of the parameters when there are some. A macro without a list of parameters has nil there, which is not the same as an empty list: `#define A() 1` is used as `A()`.
"
Class {
	#name : 'DLMacro',
	#superclass : 'Object',
	#instVars : [
		'name',
		'parameters',
		'body'
	],
	#category : 'Datalog-Core-Text',
	#package : 'Datalog-Core',
	#tag : 'Text'
}

{ #category : 'accessing' }
DLMacro class >> nameOfRest [
	"How the words of a macro name the arguments that `...` takes."

	^ '__VA_ARGS__'
]

{ #category : 'instance creation' }
DLMacro class >> named: aString parameters: someNamesOrNil body: someTokens [

	^ self new setName: aString parameters: someNamesOrNil body: someTokens
]

{ #category : 'accessing' }
DLMacro >> argumentsFrom: someArguments [
	"The arguments one for each parameter, or nil when there are too few or too many. `...` can stand for nothing. With no parameter, the parentheses are there with nothing in them, which reads as one argument."

	(self isOpen and: [ someArguments size = (parameters size - 1) ]) ifTrue: [ ^ someArguments copyWith: #(  ) ].
	^ someArguments size = (parameters size max: 1) ifTrue: [ someArguments ]
]

{ #category : 'replacing' }
DLMacro >> at: anIndex isJoined: aBoolean arguments: someArguments expanded: aBlock place: aPlace [
	"The words for the word at the index. An argument beside `##` stays as it is written."

	| token argument |
	token := body at: anIndex.
	token isQuoted ifTrue: [ ^ { (self quote: (someArguments at: (parameters indexOf: token value)) for: token at: aPlace) } ].
	argument := (parameters isNotNil and: [ token isIdentifier ])
		            ifTrue: [ parameters indexOf: token value ]
		            ifFalse: [ 0 ].
	argument = 0 ifTrue: [ ^ { (token at: aPlace hidden: nil) } ].
	^ self
		  put: (aBoolean
				   ifTrue: [ someArguments at: argument ]
				   ifFalse: [ aBlock value: (someArguments at: argument) ])
		  inPlaceOf: token
]

{ #category : 'testing' }
DLMacro >> isFull: anInteger [
	"With so many arguments begun, does a comma belong to the last one?"

	^ self isOpen and: [ anInteger = parameters size ]
]

{ #category : 'replacing' }
DLMacro >> isJoinAt: anIndex [

	^ (body at: anIndex ifAbsent: [ ^ false ]) is: '##'
]

{ #category : 'testing' }
DLMacro >> isOpen [
	"Do I end with `...`, which takes all the arguments that are left?"

	^ parameters isNotNil and: [ parameters isNotEmpty and: [ parameters last = self class nameOfRest ] ]
]

{ #category : 'replacing' }
DLMacro >> join: someTokens with: otherTokens at: aPlace [
	"The last word of the first list and the first word of the second one become one word. An empty argument joins with nothing."

	| words |
	someTokens ifEmpty: [ ^ otherTokens ].
	otherTokens ifEmpty: [ ^ someTokens ].
	words := (DLScanner on: someTokens last text , otherTokens first text) tokens.
	words size = 2 ifFalse: [
			DLProgramError
				refuse:
				'`##` in the macro ' , name , ' joins ' , someTokens last text , ' and ' , otherTokens first text , ', which is not one word'
				kind: #syntax
				at: aPlace ].
	^ someTokens allButLast , (self put: { (words first at: aPlace hidden: nil) } inPlaceOf: someTokens last)
	  , otherTokens allButFirst
]

{ #category : 'accessing' }
DLMacro >> name [

	^ name
]

{ #category : 'accessing' }
DLMacro >> parameters [
	"The names, or nil when the macro is only a name."

	^ parameters
]

{ #category : 'private' }
DLMacro >> put: someTokens inPlaceOf: aToken [
	"The blank before the first word is the one before the word that goes away."

	| words |
	(someTokens isEmpty or: [ someTokens first isSpaced = aToken isSpaced ]) ifTrue: [ ^ someTokens ].
	words := someTokens copy.
	words at: 1 put: (words first copy
			 isSpaced: aToken isSpaced;
			 yourself).
	^ words
]

{ #category : 'private' }
DLMacro >> quote: someTokens for: aToken at: aPlace [
	"The text of an argument as one string. Many blanks between two words count as one."

	| string |
	string := String streamContents: [ :stream |
			          someTokens withIndexDo: [ :each :index |
					          (index > 1 and: [ each isSpaced ]) ifTrue: [ stream space ].
					          stream nextPutAll: each text ] ].
	^ (DLToken kind: #string value: string place: aPlace)
		  isSpaced: aToken isSpaced;
		  yourself
]

{ #category : 'initialization' }
DLMacro >> setName: aString parameters: someNamesOrNil body: someTokens [

	name := aString.
	parameters := someNamesOrNil.
	body := someTokens
]

{ #category : 'testing' }
DLMacro >> takesArguments [

	^ parameters isNotNil
]

{ #category : 'accessing' }
DLMacro >> wordsWith: someArguments expanded: aBlock for: aToken [
	"The words to put in the place of a use of the macro, which is the word. The block answers an argument with its own macros replaced."

	| words index |
	words := OrderedCollection new.
	index := 1.
	[ index <= body size ] whileTrue: [
			| part |
			part := self
				        at: index
				        isJoined: (self isJoinAt: index + 1)
				        arguments: someArguments
				        expanded: aBlock
				        place: aToken place.
			[ self isJoinAt: index + 1 ] whileTrue: [
					index := index + 2.
					part := self
						        join: part
						        with: (self
								         at: index
								         isJoined: true
								         arguments: someArguments
								         expanded: aBlock
								         place: aToken place)
						        at: aToken place ].
			words addAll: part.
			index := index + 1 ].
	^ self put: words inPlaceOf: aToken
]
