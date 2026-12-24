"
I am a value written in a rule. In a rule written in Pharo it can be any object.

My kind tells how a number was written: #float for `1.0`, #unsigned for `1u`, #symbol for a string, and nil for `1`, which takes its type from its place.
"
Class {
	#name : 'DLConstant',
	#superclass : 'DLTerm',
	#instVars : [
		'value',
		'kind'
	],
	#category : 'Datalog-Core-Terms',
	#package : 'Datalog-Core',
	#tag : 'Terms'
}

{ #category : 'instance creation' }
DLConstant class >> value: anObject [

	^ self new
		  value: anObject;
		  yourself
]

{ #category : 'instance creation' }
DLConstant class >> value: anObject kind: aSymbolOrNil [

	^ self new
		  value: anObject;
		  kind: aSymbolOrNil;
		  yourself
]

{ #category : 'visiting' }
DLConstant >> accept: aVisitor [

	^ aVisitor visitConstant: self
]

{ #category : 'compiling' }
DLConstant >> expressionIn: aScope [

	^ DLValue new
		  value: value;
		  yourself
]

{ #category : 'testing' }
DLConstant >> isConstant [

	^ true
]

{ #category : 'testing' }
DLConstant >> isSimple [

	^ true
]

{ #category : 'accessing' }
DLConstant >> kind [

	^ kind
]

{ #category : 'accessing' }
DLConstant >> kind: aSymbolOrNil [

	kind := aSymbolOrNil
]

{ #category : 'typing' }
DLConstant >> possibleKinds [
	"What my value can be in the text of a rule. A whole number can be a number of any type until its place says more."

	kind ifNotNil: [ ^ { kind } ].
	value isString ifTrue: [ ^ #( symbol ) ].
	value isFloat ifTrue: [ ^ #( float ) ].
	^ value isInteger
		  ifTrue: [ DLFunctor numericKinds ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'typing' }
DLConstant >> typedAs: aKind [

	kind := aKind.
	kind = #float ifTrue: [ value := value asFloat ]
]

{ #category : 'evaluating' }
DLConstant >> value [

	^ value
]

{ #category : 'accessing' }
DLConstant >> value: anObject [

	value := anObject
]

{ #category : 'printing' }
DLConstant >> writeOn: aStream [
	"A string, a number and a record print as in the text of a rule. Any other object prints itself between < and >, which no parser reads back."

	value ifNil: [ ^ aStream nextPutAll: 'nil' ].
	value isString ifTrue: [ ^ self writeString: value on: aStream ].
	value isInteger ifTrue: [
			aStream print: value.
			^ kind = #unsigned ifTrue: [ aStream nextPut: $u ] ].
	(value isFloat or: [ value isKindOf: DLRecord ]) ifTrue: [ ^ aStream print: value ].
	aStream
		nextPut: $<;
		print: value;
		nextPut: $>
]

{ #category : 'printing' }
DLConstant >> writeString: aString on: aStream [

	aStream nextPut: $".
	aString do: [ :each |
			each
				caseOf: {
						([ $" ] -> [ aStream nextPutAll: '\"' ]).
						([ $\ ] -> [ aStream nextPutAll: '\\' ]).
						([ Character lf ] -> [ aStream nextPutAll: '\n' ]).
						([ Character cr ] -> [ aStream nextPutAll: '\r' ]).
						([ Character tab ] -> [ aStream nextPutAll: '\t' ]) }
				otherwise: [ aStream nextPut: each ] ].
	aStream nextPut: $"
]
