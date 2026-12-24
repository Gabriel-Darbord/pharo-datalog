"
I am a text that a DLSourceReader is reading: the program, or a file that it includes. I know my file, whether the macros are replaced in me, and the `#if` that have no `#endif` yet: for each, its word, and whether its `#else` came.
"
Class {
	#name : 'DLSource',
	#superclass : 'Object',
	#instVars : [
		'scanner',
		'file',
		'conditions',
		'hasMacros',
		'suspended'
	],
	#category : 'Datalog-Core-Text',
	#package : 'Datalog-Core',
	#tag : 'Text'
}

{ #category : 'instance creation' }
DLSource class >> on: aString file: aFileOrNil name: aNameOrNil hasMacros: aBoolean [

	^ self new setScanner: (DLScanner on: aString file: aNameOrNil) file: aFileOrNil hasMacros: aBoolean
]

{ #category : 'accessing' }
DLSource >> conditions [

	^ conditions
]

{ #category : 'accessing' }
DLSource >> file [

	^ file
]

{ #category : 'accessing' }
DLSource >> folderOrNil [
	"Where a file that this text includes is looked for first."

	^ file ifNotNil: [ file parent ]
]

{ #category : 'accessing' }
DLSource >> hasMacros [

	^ hasMacros
]

{ #category : 'accessing' }
DLSource >> scanner [

	^ scanner
]

{ #category : 'initialization' }
DLSource >> setScanner: aScanner file: aFileOrNil hasMacros: aBoolean [

	scanner := aScanner.
	file := aFileOrNil.
	hasMacros := aBoolean.
	conditions := OrderedCollection new.
	suspended := #(  )
]

{ #category : 'accessing' }
DLSource >> suspended [
	"The words that a macro gave after an `.include`. They come after the words of the file."

	^ suspended
]

{ #category : 'accessing' }
DLSource >> suspended: someTokens [

	suspended := someTokens
]
