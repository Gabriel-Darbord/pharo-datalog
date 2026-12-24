"
I am an `.input`, an `.output`, a `.printsize` or a `.limitsize` of a program: the relation, and the parameters between parentheses.
"
Class {
	#name : 'DLDirective',
	#superclass : 'DLNode',
	#instVars : [
		'kind',
		'relationName',
		'parameters'
	],
	#category : 'Datalog-Core-Text',
	#package : 'Datalog-Core',
	#tag : 'Text'
}

{ #category : 'instance creation' }
DLDirective class >> kind: aSymbol relationName: aString parameters: aDictionary [

	^ self new setKind: aSymbol relationName: aString parameters: aDictionary
]

{ #category : 'accessing' }
DLDirective >> fileNameOr: aString [

	^ (self parameterAt: 'filename' ifAbsent: [ aString ]) asFileReference
]

{ #category : 'testing' }
DLDirective >> isForTerminal [

	^ (self parameterAt: 'IO' ifAbsent: [ 'file' ]) beginsWith: 'stdout'
]

{ #category : 'testing' }
DLDirective >> isLimit [

	^ kind = #limitsize
]

{ #category : 'accessing' }
DLDirective >> kind [
	"#input, #output, #printsize or #limitsize."

	^ kind
]

{ #category : 'accessing' }
DLDirective >> parameterAt: aString ifAbsent: aBlock [

	^ parameters at: aString ifAbsent: aBlock
]

{ #category : 'accessing' }
DLDirective >> parameters [

	^ parameters
]

{ #category : 'accessing' }
DLDirective >> relationName [

	^ relationName
]

{ #category : 'initialization' }
DLDirective >> setKind: aSymbol relationName: aString parameters: aDictionary [

	kind := aSymbol.
	relationName := aString.
	parameters := aDictionary
]

{ #category : 'accessing' }
DLDirective >> sizeLimit [
	"The number of a `.limitsize`, or nil when it has none."

	| text |
	text := self parameterAt: 'n' ifAbsent: [ '' ].
	^ (text isNotEmpty and: [ text isAllDigits ]) ifTrue: [ text asInteger ]
]

{ #category : 'testing' }
DLDirective >> unsupportedPart [
	"What I ask for and the engine does not have, in a word, or nil."

	| way |
	(self parameterAt: 'compress' ifAbsent: [ 'false' ]) asString = 'true' ifTrue: [ ^ 'compressed file' ].
	(self parameterAt: 'rfc4180' ifAbsent: [ 'false' ]) asString = 'true' ifTrue: [ ^ 'rfc4180' ].
	way := self parameterAt: 'IO' ifAbsent: [ 'file' ].
	^ (#( 'file' 'stdout' 'stdoutprintsize' ) includes: way) ifFalse: [ way ]
]

{ #category : 'printing' }
DLDirective >> writeOn: aStream [

	aStream
		nextPut: $.;
		nextPutAll: kind;
		space;
		nextPutAll: relationName.
	parameters ifEmpty: [ ^ self ].
	aStream nextPut: $(.
	parameters associations
		do: [ :each |
				aStream
					nextPutAll: each key;
					nextPut: $=;
					nextPutAll: each value asString ]
		separatedBy: [ aStream nextPutAll: ', ' ].
	aStream nextPut: $)
]
