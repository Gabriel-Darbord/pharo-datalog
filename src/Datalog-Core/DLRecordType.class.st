"
I am the type of records: `.type List = [ head: number, tail: List ]`. `nil` is one of my values.
"
Class {
	#name : 'DLRecordType',
	#superclass : 'DLCompoundType',
	#instVars : [
		'fields'
	],
	#category : 'Datalog-Core-Types',
	#package : 'Datalog-Core',
	#tag : 'Types'
}

{ #category : 'accessing' }
DLRecordType >> fields [

	^ fields
]

{ #category : 'accessing' }
DLRecordType >> fieldsOf: aTagOrNil [

	^ aTagOrNil ifNil: [ fields ] ifNotNil: [ nil ]
]

{ #category : 'testing' }
DLRecordType >> hasNil [

	^ true
]

{ #category : 'testing' }
DLRecordType >> isRecord [

	^ true
]

{ #category : 'converting' }
DLRecordType >> open: anObject do: aBlock ifNot: anotherBlock [

	(anObject isKindOf: DLTaggedRecord) ifTrue: [ ^ anotherBlock value ].
	^ aBlock value: nil value: fields value: (self valuesOf: anObject for: fields ifNot: [ ^ anotherBlock value ])
]

{ #category : 'initialization' }
DLRecordType >> setFields: someColumns [

	fields := someColumns
]
