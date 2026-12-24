"
I know the macros of a program at a point of its text.

A few lines of `#define` can stand for more words than any memory holds, each macro with two times the one before. So I count the words that the macros give, and refuse to go past a limit.
"
Class {
	#name : 'DLMacros',
	#superclass : 'Object',
	#instVars : [
		'macros',
		'count'
	],
	#category : 'Datalog-Core-Text',
	#package : 'Datalog-Core',
	#tag : 'Text'
}

{ #category : 'accessing' }
DLMacros class >> limit [
	"How many words the macros of a program can give."

	^ 1000000
]

{ #category : 'counting' }
DLMacros >> count: anInteger at: aPlace [

	count := count + anInteger.
	count > self class limit ifTrue: [
		DLProgramError refuse: 'The macros give more than ' , self class limit printString , ' words' kind: #preprocessor at: aPlace ]
]

{ #category : 'accessing' }
DLMacros >> define: aMacro [

	macros at: aMacro name put: aMacro
]

{ #category : 'accessing' }
DLMacros >> includes: aString [

	^ macros includesKey: aString
]

{ #category : 'initialization' }
DLMacros >> initialize [

	super initialize.
	macros := Dictionary new.
	count := 0
]

{ #category : 'accessing' }
DLMacros >> macroFor: aToken [
	"The macro that the word uses, or nil. `__LINE__` and `__FILE__` are macros that are always there."

	aToken value = '__LINE__' ifTrue: [ ^ self macroFor: aToken giving: aToken place line kind: #number ].
	aToken value = '__FILE__' ifTrue: [ ^ self macroFor: aToken giving: (aToken place file ifNil: [ '' ]) kind: #string ].
	^ macros at: aToken value ifAbsent: [ nil ]
]

{ #category : 'private' }
DLMacros >> macroFor: aToken giving: anObject kind: aSymbol [

	^ DLMacro named: aToken value parameters: nil body: { (DLToken kind: aSymbol value: anObject place: aToken place) }
]

{ #category : 'accessing' }
DLMacros >> undefine: aString [

	macros removeKey: aString ifAbsent: [ ]
]
