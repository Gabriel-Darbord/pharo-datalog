"
I am the name of a component with the types for its parameters, as `Graph<symbol>` in

	.comp Calls : Graph<symbol> { }
"
Class {
	#name : 'DLComponentReference',
	#superclass : 'DLNode',
	#instVars : [
		'componentName',
		'arguments'
	],
	#category : 'Datalog-Core-Components',
	#package : 'Datalog-Core',
	#tag : 'Components'
}

{ #category : 'instance creation' }
DLComponentReference class >> componentName: aString arguments: someStrings [

	^ self new setComponentName: aString arguments: someStrings
]

{ #category : 'accessing' }
DLComponentReference >> arguments [
	"The names given for the parameters."

	^ arguments
]

{ #category : 'accessing' }
DLComponentReference >> componentName [

	^ componentName
]

{ #category : 'initialization' }
DLComponentReference >> setComponentName: aString arguments: someStrings [

	componentName := aString.
	arguments := someStrings
]

{ #category : 'printing' }
DLComponentReference >> writeOn: aStream [

	aStream nextPutAll: componentName.
	arguments ifEmpty: [ ^ self ].
	aStream nextPut: $<.
	arguments do: [ :each | aStream nextPutAll: each ] separatedBy: [ aStream nextPutAll: ', ' ].
	aStream nextPut: $>
]
