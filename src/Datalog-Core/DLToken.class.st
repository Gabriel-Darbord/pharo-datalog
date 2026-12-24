"
I am a word of the text of a program.

My kind is one of

- #identifier, #string, #number, #unsigned and #float, with the value
- #directive, for `.decl` and the other words that begin with a point
- #symbol, for the rest: operators, and parentheses
- #preprocessor, for a line that begins with `#`, with the word after it
- #quoted, for a parameter after `#` in a macro, with the name of the parameter
- #end, after the last word, or after the last one of a line

A number and a string also keep their text, because `#` and `##` in a macro work with texts. I also know whether a blank comes before me, which `#` shows. A word that comes from a macro knows in #hidden the macros that must leave it as it is: so a macro that contains its own name has an end.
"
Class {
	#name : 'DLToken',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'value',
		'place',
		'text',
		'hidden',
		'isSpaced'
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

{ #category : 'testing' }
DLToken >> isQuoted [

	^ kind = #quoted
]

{ #category : 'accessing' }
DLToken >> isSpaced [
	"Is there a blank before me?"

	^ isSpaced == true
]

{ #category : 'accessing' }
DLToken >> isSpaced: aBoolean [

	isSpaced := aBoolean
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

{ #category : 'testing' }
DLToken >> quoted [
	"Answer the same word, as it is after a `#` in a macro."

	^ (self class kind: #quoted value: value place: place)
		  isSpaced: isSpaced;
		  yourself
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
	"How I am written, for `#` and `##` in a macro."

	kind = #directive ifTrue: [ ^ '.' , value ].
	text ifNotNil: [ ^ text ].
	kind = #string ifFalse: [ ^ value asString ].
	^ String streamContents: [ :stream |
			  stream nextPut: $".
			  value do: [ :each |
					  ('"\' includes: each) ifTrue: [ stream nextPut: $\ ].
					  stream nextPut: each ].
			  stream nextPut: $" ]
]

{ #category : 'accessing' }
DLToken >> text: aString [

	text := aString
]

{ #category : 'evaluating' }
DLToken >> value [

	^ value
]
