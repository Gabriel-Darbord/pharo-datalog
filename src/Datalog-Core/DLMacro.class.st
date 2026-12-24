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

{ #category : 'instance creation' }
DLMacro class >> named: aString parameters: someNamesOrNil body: someTokens [

	^ self new setName: aString parameters: someNamesOrNil body: someTokens
]

{ #category : 'replacing' }
DLMacro >> at: anIndex isJoined: aBoolean arguments: someArguments expanded: aBlock place: aPlace [
	"The words for the word at the index. An argument beside `##` stays as it is written."

	| token argument |
	token := body at: anIndex.
	argument := (parameters isNotNil and: [ token isIdentifier ])
		            ifTrue: [ parameters indexOf: token value ]
		            ifFalse: [ 0 ].
	argument = 0 ifTrue: [ ^ { (token at: aPlace hidden: nil) } ].
	^ aBoolean
		  ifTrue: [ someArguments at: argument ]
		  ifFalse: [ aBlock value: (someArguments at: argument) ]
]

{ #category : 'replacing' }
DLMacro >> isJoinAt: anIndex [

	^ (body at: anIndex ifAbsent: [ ^ false ]) is: '##'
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
	^ someTokens allButLast , { (words first at: aPlace hidden: nil) } , otherTokens allButFirst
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

{ #category : 'initialization' }
DLMacro >> setName: aString parameters: someNamesOrNil body: someTokens [

	name := aString.
	parameters := someNamesOrNil.
	body := someTokens
]

{ #category : 'testing' }
DLMacro >> takes: anInteger [
	"Can I have so many arguments? With no parameter, the parentheses are there with nothing in them, which reads as one argument."

	^ anInteger = (parameters size max: 1)
]

{ #category : 'testing' }
DLMacro >> takesArguments [

	^ parameters isNotNil
]

{ #category : 'replacing' }
DLMacro >> wordsWith: someArguments expanded: aBlock at: aPlace [
	"The words to put in the place of a use of the macro. The block answers an argument with its own macros replaced."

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
				        place: aPlace.
			[ self isJoinAt: index + 1 ] whileTrue: [
					index := index + 2.
					part := self
						        join: part
						        with: (self
								         at: index
								         isJoined: true
								         arguments: someArguments
								         expanded: aBlock
								         place: aPlace)
						        at: aPlace ].
			words addAll: part.
			index := index + 1 ].
	^ words
]
