"
I am `true` or `false`.
"
Class {
	#name : 'DLTruth',
	#superclass : 'DLLiteral',
	#instVars : [
		'value'
	],
	#category : 'Datalog-Core-Literals',
	#package : 'Datalog-Core',
	#tag : 'Literals'
}

{ #category : 'instance creation' }
DLTruth class >> value: aBoolean [

	^ self new
		  value: aBoolean;
		  yourself
]

{ #category : 'testing' }
DLTruth >> isTruth [

	^ true
]

{ #category : 'combining' }
DLTruth >> not [

	^ self copy
		  value: value not;
		  yourself
]

{ #category : 'evaluating' }
DLTruth >> value [

	^ value
]

{ #category : 'accessing' }
DLTruth >> value: aBoolean [

	value := aBoolean
]

{ #category : 'printing' }
DLTruth >> writeOn: aStream [

	aStream print: value
]
