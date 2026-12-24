"
I am a sum type, a choice between several kinds of records: `.type Shape = Circle { radius: number } | Point {}`.
"
Class {
	#name : 'DLSumType',
	#superclass : 'DLCompoundType',
	#instVars : [
		'branches'
	],
	#category : 'Datalog-Core-Types',
	#package : 'Datalog-Core',
	#tag : 'Types'
}

{ #category : 'accessing' }
DLSumType >> branches [

	^ branches
]

{ #category : 'accessing' }
DLSumType >> fieldsOf: aTagOrNil [

	^ branches detect: [ :each | each name = aTagOrNil ] ifFound: [ :branch | branch fields ] ifNone: [ nil ]
]

{ #category : 'testing' }
DLSumType >> isSum [

	^ true
]

{ #category : 'converting' }
DLSumType >> open: anObject do: aBlock ifNot: anotherBlock [
	"A name with its values, a name alone, or a value of a sum type."

	| tag values fields |
	tag := nil.
	(anObject isKindOf: DLRecord) ifTrue: [
			tag := anObject tag.
			values := anObject ].
	anObject isString ifTrue: [
			tag := anObject.
			values := #(  ) ].
	(anObject isKindOf: Association) ifTrue: [
			tag := anObject key.
			values := anObject value ].
	fields := self fieldsOf: tag.
	fields ifNil: [ ^ anotherBlock value ].
	^ aBlock value: tag asString value: fields value: (self valuesOf: values for: fields ifNot: [ ^ anotherBlock value ])
]

{ #category : 'initialization' }
DLSumType >> setBranches: someBranches [

	branches := someBranches
]
