"
I replace the macros in a stream of words. My source is a block that answers the next word, or nil after the last one.

I follow the algorithm of the C standard as Dave Prosser wrote it: each word that a macro gives remembers this macro, and is not replaced by it again. The words that a macro gives have the place where the program uses the macro. The words of its arguments keep their own.
"
Class {
	#name : 'DLMacroExpansion',
	#superclass : 'Object',
	#instVars : [
		'macros',
		'source',
		'pending'
	],
	#category : 'Datalog-Core-Text',
	#package : 'Datalog-Core',
	#tag : 'Text'
}

{ #category : 'instance creation' }
DLMacroExpansion class >> of: someTokens macros: someMacros [
	"Answer the words, with their macros replaced."

	| expansion words |
	expansion := self on: [ nil ] macros: someMacros.
	expansion push: someTokens.
	words := OrderedCollection new.
	[ expansion next ifNil: [ ^ words ] ifNotNil: [ :token | words add: token ] ] repeat
]

{ #category : 'instance creation' }
DLMacroExpansion class >> on: aBlock macros: someMacros [

	^ self new setSource: aBlock macros: someMacros
]

{ #category : 'private' }
DLMacroExpansion >> argumentsOf: aMacro after: aToken [
	"The arguments of a macro, and then the parenthesis that closes them. Nil when no parenthesis follows: the word is then no use of the macro."

	| depth token arguments |
	token := self word ifNil: [ ^ nil ].
	(token is: '(') ifFalse: [
			pending addFirst: token.
			^ nil ].
	depth := 0.
	arguments := OrderedCollection with: OrderedCollection new.
	[
		token := self word.
		(token isNil or: [ token isEnd ]) ifTrue: [
			DLProgramError refuse: 'The arguments of the macro ' , aToken value , ' have no end' kind: #syntax at: aToken place ].
		(depth = 0 and: [ token is: ')' ]) ifTrue: [
				arguments add: token.
				^ arguments ].
		(depth = 0 and: [ (token is: ',') and: [ (aMacro isFull: arguments size) not ] ])
			ifTrue: [ arguments add: OrderedCollection new ]
			ifFalse: [
					(token is: '(') ifTrue: [ depth := depth + 1 ].
					(token is: ')') ifTrue: [ depth := depth - 1 ].
					arguments last add: token ] ] repeat
]

{ #category : 'replacing' }
DLMacroExpansion >> next [
	"The next word that is no use of a macro, or nil."

	[
		| token |
		token := self word ifNil: [ ^ nil ].
		token isIdentifier ifFalse: [ ^ token ].
		(token isHiddenFrom: token value) ifTrue: [ ^ token ].
		(macros macroFor: token) ifNil: [ ^ token ] ifNotNil: [ :macro | (self replace: token with: macro) ifFalse: [ ^ token ] ] ]
		repeat
]

{ #category : 'replacing' }
DLMacroExpansion >> push: someTokens [

	pending addAllFirst: someTokens
]

{ #category : 'private' }
DLMacroExpansion >> refuseArgumentsOf: aMacro at: aToken [

	| count |
	count := aMacro isOpen
		         ifTrue: [ 'at least ' , (aMacro parameters size - 1) printString ]
		         ifFalse: [ aMacro parameters size printString ].
	DLProgramError refuse: 'The macro ' , aMacro name , ' needs ' , count , ' arguments' kind: #syntax at: aToken place
]

{ #category : 'replacing' }
DLMacroExpansion >> replace: aToken with: aMacro [
	"Answer whether the word was a use of the macro."

	| arguments names words |
	names := aToken hidden ifNil: [ #(  ) ].
	aMacro takesArguments
		ifFalse: [ arguments := #(  ) ]
		ifTrue: [
				arguments := self argumentsOf: aMacro after: aToken.
				arguments ifNil: [ ^ false ].
				names := names intersection: (arguments removeLast hidden ifNil: [ #(  ) ]).
				arguments := (aMacro argumentsFrom: arguments) ifNil: [ self refuseArgumentsOf: aMacro at: aToken ] ].
	names := names copyWith: aMacro name.
	words := aMacro wordsWith: arguments expanded: [ :argument | self class of: argument macros: macros ] for: aToken.
	macros count: words size at: aToken place.
	self push: (words collect: [ :each | each hiding: names ]).
	^ true
]

{ #category : 'initialization' }
DLMacroExpansion >> setSource: aBlock macros: someMacros [

	source := aBlock.
	macros := someMacros.
	pending := OrderedCollection new
]

{ #category : 'accessing' }
DLMacroExpansion >> takePending [
	"Give away the words that wait: a file comes before them."

	| words |
	words := pending.
	pending := OrderedCollection new.
	^ words
]

{ #category : 'private' }
DLMacroExpansion >> word [

	^ pending ifEmpty: [ source value ] ifNotEmpty: [ pending removeFirst ]
]
