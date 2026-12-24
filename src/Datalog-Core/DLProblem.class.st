"
I am something wrong in a program: a kind for the tools, a sentence for the people, and the part of the program that it is about.
"
Class {
	#name : 'DLProblem',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'text',
		'node'
	],
	#category : 'Datalog-Core-Errors',
	#package : 'Datalog-Core',
	#tag : 'Errors'
}

{ #category : 'instance creation' }
DLProblem class >> kind: aSymbol text: aString node: aNodeOrNil [

	^ self new setKind: aSymbol text: aString node: aNodeOrNil
]

{ #category : 'accessing' }
DLProblem >> kind [

	^ kind
]

{ #category : 'accessing' }
DLProblem >> node [
	"The part of the program that is wrong."

	^ node
]

{ #category : 'accessing' }
DLProblem >> place [
	"Where it is in the text, or nil."

	^ node ifNotNil: [ node place ]
]

{ #category : 'printing' }
DLProblem >> printOn: aStream [

	self place ifNotNil: [ :place |
			aStream
				print: place;
				nextPutAll: ': ' ].
	aStream nextPutAll: text.
	(self place isNil and: [ node isNotNil ]) ifTrue: [
			aStream
				nextPutAll: ', in ';
				print: node ]
]

{ #category : 'initialization' }
DLProblem >> setKind: aSymbol text: aString node: aNodeOrNil [

	kind := aSymbol.
	text := aString.
	node := aNodeOrNil
]

{ #category : 'accessing' }
DLProblem >> text [

	^ text
]
