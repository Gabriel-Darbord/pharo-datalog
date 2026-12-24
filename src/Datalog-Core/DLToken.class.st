"
I am a word of the text of a program.

My kind is one of

- #identifier, #string, #number, #unsigned and #float, with the value
- #directive, for `.decl` and the other words that begin with a point
- #symbol, for the rest: operators, and parentheses
- #preprocessor, for a line that begins with `#`, with the word after it
- #end, after the last word, or after the last one of a line

A number also keeps its text, because `##` in a macro joins texts. A word that comes from a macro knows in #hidden the macros that must leave it as it is: so a macro that contains its own name has an end.
"
Class {
	#name : 'DLToken',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'value',
		'place',
		'text',
		'hidden'
	],
	#category : 'Datalog-Core-Text',
	#package : 'Datalog-Core',
	#tag : 'Text'
}

{ #category : 'instance creation' }
DLToken class >> kind: aSymbol value: anObject place: aPlace [

	^ self new setKind: aSymbol value: anObject place: aPlace
]

{ #category : 'macros' }
DLToken >> at: aPlace hidden: someNames [

	^ self copy setPlace: aPlace hidden: someNames
]

{ #category : 'accessing' }
DLToken >> hidden [
	"The names of the macros that leave me as I am, or nil."

	^ hidden
]

{ #category : 'macros' }
DLToken >> hiding: someNames [
	"Answer the same word, which these macros also leave as it is."

	^ self at: place hidden: (hidden ifNil: [ someNames ] ifNotNil: [ hidden union: someNames ])
]

{ #category : 'testing' }
DLToken >> is: aString [
	"Am I this symbol, or this word?"

	^ (kind = #symbol or: [ kind = #identifier ]) and: [ value = aString ]
]

{ #category : 'testing' }
DLToken >> isDirective [

	^ kind = #directive
]

{ #category : 'testing' }
DLToken >> isEnd [

	^ kind = #end
]

{ #category : 'macros' }
DLToken >> isHiddenFrom: aString [

	^ hidden isNotNil and: [ hidden includes: aString ]
]

{ #category : 'testing' }
DLToken >> isIdentifier [

	^ kind = #identifier
]

{ #category : 'testing' }
DLToken >> isPreprocessor [

	^ kind = #preprocessor
]

{ #category : 'accessing' }
DLToken >> kind [

	^ kind
]

{ #category : 'accessing' }
DLToken >> place [

	^ place
]

{ #category : 'printing' }
DLToken >> printOn: aStream [

	self isEnd ifTrue: [ ^ aStream nextPutAll: 'the end of the text' ].
	kind = #string ifTrue: [ ^ aStream print: value ].
	aStream nextPutAll: value asString
]

{ #category : 'initialization' }
DLToken >> setKind: aSymbol value: anObject place: aPlace [

	kind := aSymbol.
	value := anObject.
	place := aPlace
]

{ #category : 'macros' }
DLToken >> setPlace: aPlace hidden: someNamesOrNil [

	place := aPlace.
	hidden := someNamesOrNil
]

{ #category : 'accessing' }
DLToken >> text [
	"How I am written, for `##` in a macro."

	kind = #directive ifTrue: [ ^ '.' , value ].
	kind = #string ifTrue: [ ^ value printString ].
	^ text ifNil: [ value asString ]
]

{ #category : 'accessing' }
DLToken >> text: aString [

	text := aString
]

{ #category : 'evaluating' }
DLToken >> value [

	^ value
]
