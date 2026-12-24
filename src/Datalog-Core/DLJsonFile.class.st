"
I read and write the facts of a relation in JSON, as Souffle does with `IO=json` and `IO=jsonfile`.
A fact is a list, and so is a record. With `format=object`, both have the names of their columns or fields. I read the two forms.

	| program |
	program := DLProgram fromString: '.type List = [ head: number, tail: List ]
	.decl list(l: List)
	list([1, [2, nil]]).'.
	String streamContents: [ :stream | (DLJsonFile for: (program relationNamed: 'list')) writeOn: stream ]
"
Class {
	#name : 'DLJsonFile',
	#superclass : 'DLFactFile',
	#instVars : [
		'isNamed'
	],
	#category : 'Datalog-Core-Files',
	#package : 'Datalog-Core',
	#tag : 'Files'
}

{ #category : 'private' }
DLJsonFile >> factIn: anObject [
	"A list, or the values by the names of the columns."

	anObject isDictionary ifFalse: [ ^ anObject ifNil: [ #(  ) ] ].
	anObject size = relation arity ifFalse: [ self refuse: anObject printString , ' has not one value for each column' ].
	^ relation columns collect: [ :each |
		  anObject at: each name ifAbsent: [ self refuse: anObject printString , ' has no ' , each name ] ]
]

{ #category : 'accessing' }
DLJsonFile >> isNamed: aBoolean [
	"Do I write the names of the columns and of the fields?"

	isNamed := aBoolean
]

{ #category : 'reading' }
DLJsonFile >> readFrom: aStream [

	| facts |
	facts := [ STONJSON fromStream: aStream ]
		         on: Error
		         do: [ :error | self refuse: error messageText ].
	facts isArray ifFalse: [ self refuse: 'it is not a list of facts' ].
	facts do: [ :each |
			[ relation add: (self factIn: each) ]
				on: DLError
				do: [ :error | self refuse: error messageText ] ]
]

{ #category : 'private' }
DLJsonFile >> refuse: aString [

	^ (DLFileError relationNamed: relation name line: nil) signal: 'The JSON for ' , relation name , ' cannot be used: ' , aString
]

{ #category : 'initialization' }
DLJsonFile >> setRelation: aRelation [

	super setRelation: aRelation.
	isNamed := false
]

{ #category : 'private' }
DLJsonFile >> write: someValues fields: someFields on: aStream [

	aStream nextPut: (isNamed
			 ifTrue: [ ${ ]
			 ifFalse: [ $[ ]).
	someFields withIndexDo: [ :field :index |
			index > 1 ifTrue: [ aStream nextPutAll: ', ' ].
			isNamed ifTrue: [
					self writeString: field name on: aStream.
					aStream nextPutAll: ': ' ].
			self writeValue: (someValues at: index) of: field on: aStream ].
	aStream nextPut: (isNamed
			 ifTrue: [ $} ]
			 ifFalse: [ $] ])
]

{ #category : 'private' }
DLJsonFile >> writeControl: aCharacter on: aStream [

	aStream nextPut: $\.
	#( 8 $b 9 $t 10 $n 12 $f 13 $r ) pairsDo: [ :code :letter | aCharacter asInteger = code ifTrue: [ ^ aStream nextPut: letter ] ].
	aStream
		nextPut: $u;
		nextPutAll: (aCharacter asInteger printPaddedWith: $0 to: 4 base: 16) asLowercase
]

{ #category : 'private' }
DLJsonFile >> writeFact: someValues on: aStream [

	someValues ifEmpty: [
			^ aStream
				  nextPutAll: 'null';
				  lf ].
	self write: someValues fields: relation columns on: aStream
]

{ #category : 'writing' }
DLJsonFile >> writeOn: aStream [

	| isFirst |
	isFirst := true.
	aStream nextPut: $[.
	relation do: [ :each |
			isFirst ifFalse: [
					aStream
						nextPut: $,;
						lf ].
			isFirst := false.
			self writeFact: each on: aStream ].
	aStream
		nextPut: $];
		lf
]

{ #category : 'private' }
DLJsonFile >> writeString: aString on: aStream [

	aStream nextPut: $".
	aString do: [ :each |
			('"\' includes: each)
				ifTrue: [
						aStream
							nextPut: $\;
							nextPut: each ]
				ifFalse: [
						each asInteger < 32
							ifTrue: [ self writeControl: each on: aStream ]
							ifFalse: [ aStream nextPut: each ] ] ].
	aStream nextPut: $"
]

{ #category : 'writing' }
DLJsonFile >> writeTitledOn: aStream [
	"JSON has no place for a title."

	self writeOn: aStream
]

{ #category : 'private' }
DLJsonFile >> writeValue: aValue of: aField on: aStream [
	"JSON has no infinity and no NaN. Souffle writes null too."

	(aValue isNil or: [ aValue isFloat and: [ aValue isFinite not ] ]) ifTrue: [ ^ aStream nextPutAll: 'null' ].
	aValue isNumber ifTrue: [ ^ aStream nextPutAll: (self textOf: aValue) ].
	aValue isString ifTrue: [ ^ self writeString: aValue on: aStream ].
	((aValue isKindOf: DLRecord) and: [ aValue tag isNil and: [ aField hasType ] ]) ifFalse: [
		self refuse: 'it has no form for ' , aValue printString ].
	self write: aValue fields: (relation program types typeNamed: aField typeName) fields on: aStream
]
