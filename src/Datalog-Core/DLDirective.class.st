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
DLDirective >> extension [
	"The end of the name of the file, when the directive does not name one."

	self isJson ifTrue: [ ^ '.json' ].
	kind = #input ifTrue: [ ^ '.facts' ].
	^ self isCompressed
		  ifTrue: [ '.csv.gz' ]
		  ifFalse: [ '.csv' ]
]

{ #category : 'accessing' }
DLDirective >> fileNameFor: aRelation [
	"What `filename` says, or the name of the relation."

	^ (self parameterAt: 'filename' ifAbsent: [ aRelation name , self extension ]) asFileReference
]

{ #category : 'testing' }
DLDirective >> isCompressed [
	"Does `compress=true` ask to write in the form of gzip? As in Souffle, it says nothing for JSON."

	^ self isJson not and: [ (self parameterAt: 'compress' ifAbsent: [ 'false' ]) asString = 'true' ]
]

{ #category : 'testing' }
DLDirective >> isForTerminal [

	^ self way = 'json' or: [ self way beginsWith: 'stdout' ]
]

{ #category : 'testing' }
DLDirective >> isJson [

	^ #( 'json' 'jsonfile' ) includes: self way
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

{ #category : 'copying' }
DLDirective >> takeNamesFrom: aRenaming [

	relationName := aRenaming relation: relationName
]

{ #category : 'testing' }
DLDirective >> unsupportedPart [
	"What I ask for and the engine does not have, in a word, or nil."

	(self parameterAt: 'rfc4180' ifAbsent: [ 'false' ]) asString = 'true' ifTrue: [ ^ 'rfc4180' ].
	(kind = #input and: [ self way = 'json' ]) ifTrue: [ ^ 'input from the terminal' ].
	^ (#( 'file' 'stdout' 'stdoutprintsize' 'json' 'jsonfile' ) includes: self way) ifFalse: [ self way ]
]

{ #category : 'accessing' }
DLDirective >> way [
	"Where the facts come from or go to. `json` is JSON on the terminal, and `jsonfile` in a file."

	^ self parameterAt: 'IO' ifAbsent: [ 'file' ]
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
