"
I am a type that has the values of several others: `.type Place = City | Country`.
"
Class {
	#name : 'DLUnionType',
	#superclass : 'DLType',
	#instVars : [
		'elements'
	],
	#category : 'Datalog-Core-Types',
	#package : 'Datalog-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
DLUnionType class >> named: aString elements: someTypes [

	^ self new
		  name: aString;
		  elements: someTypes;
		  yourself
]

{ #category : 'accessing' }
DLUnionType >> elements [

	^ elements
]

{ #category : 'accessing' }
DLUnionType >> elements: someTypes [

	elements := someTypes
]

{ #category : 'testing' }
DLUnionType >> hasElementAbove: aType [

	^ elements anySatisfy: [ :each | aType isSubtypeOf: each ]
]

{ #category : 'testing' }
DLUnionType >> isUnder: aType [

	^ elements allSatisfy: [ :each | each isSubtypeOf: aType ]
]

{ #category : 'testing' }
DLUnionType >> isUnion [

	^ true
]

{ #category : 'accessing' }
DLUnionType >> root [

	^ elements first root
]
