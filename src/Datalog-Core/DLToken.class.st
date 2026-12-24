"
I am a word of the text of a program.

My kind is one of

- #identifier, #string, #number, #unsigned and #float, with the value
- #directive, for `.decl` and the other words that begin with a point
- #symbol, for the rest: operators, and parentheses
- #end, after the last word
"
Class {
	#name : 'DLToken',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'value',
		'place'
	],
	#category : 'Datalog-Core-Text',
	#package : 'Datalog-Core',
	#tag : 'Text'
}

{ #category : 'instance creation' }
DLToken class >> kind: aSymbol value: anObject place: aPlace [

	^ self new setKind: aSymbol value: anObject place: aPlace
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

{ #category : 'testing' }
DLToken >> isIdentifier [

	^ kind = #identifier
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

{ #category : 'evaluating' }
DLToken >> value [

	^ value
]
