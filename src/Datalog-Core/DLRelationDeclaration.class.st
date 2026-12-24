"
I am a `.decl` of a text: `.decl edge(from: number, to: number) inline`. A program makes a relation from me, and a component has me once for all its instances.
"
Class {
	#name : 'DLRelationDeclaration',
	#superclass : 'DLNode',
	#instVars : [
		'name',
		'columns',
		'qualifiers',
		'choices'
	],
	#category : 'Datalog-Core-Text',
	#package : 'Datalog-Core',
	#tag : 'Text'
}

{ #category : 'instance creation' }
DLRelationDeclaration class >> name: aString columns: someColumns qualifiers: someStrings [

	^ self new setName: aString columns: someColumns qualifiers: someStrings
]

{ #category : 'accessing' }
DLRelationDeclaration >> choices: someArrays [
	"The names of the columns of each key after `choice-domain`."

	choices := someArrays
]

{ #category : 'accessing' }
DLRelationDeclaration >> columns [

	^ columns
]

{ #category : 'testing' }
DLRelationDeclaration >> isDelta [

	^ false
]

{ #category : 'testing' }
DLRelationDeclaration >> isOverridable [
	"Can another component replace my rules?"

	^ qualifiers includes: 'overridable'
]

{ #category : 'accessing' }
DLRelationDeclaration >> name [

	^ name
]

{ #category : 'accessing' }
DLRelationDeclaration >> qualifiers [
	"The words after the columns, but for those about files."

	^ qualifiers
]

{ #category : 'converting' }
DLRelationDeclaration >> relationIn: aProgram [

	| relation |
	relation := DLRelation named: name madeOf: columns in: aProgram.
	relation
		qualifiers: qualifiers;
		place: place;
		choices: choices.
	^ relation
]

{ #category : 'initialization' }
DLRelationDeclaration >> setName: aString columns: someColumns qualifiers: someStrings [

	name := aString.
	columns := someColumns.
	qualifiers := someStrings.
	choices := #(  )
]

{ #category : 'copying' }
DLRelationDeclaration >> takeNamesFrom: aRenaming [

	name := aRenaming declared: name.
	columns := columns collect: [ :each | each renamedBy: aRenaming ]
]

{ #category : 'printing' }
DLRelationDeclaration >> writeChoicesOn: aStream [

	choices ifEmpty: [ ^ self ].
	aStream nextPutAll: ' choice-domain '.
	choices
		do: [ :names |
				aStream nextPut: $(.
				names do: [ :each | aStream nextPutAll: each ] separatedBy: [ aStream nextPutAll: ', ' ].
				aStream nextPut: $) ]
		separatedBy: [ aStream nextPutAll: ', ' ]
]

{ #category : 'printing' }
DLRelationDeclaration >> writeOn: aStream [

	aStream
		nextPutAll: '.decl ';
		nextPutAll: name;
		nextPut: $(.
	columns do: [ :each | aStream print: each ] separatedBy: [ aStream nextPutAll: ', ' ].
	aStream nextPut: $).
	qualifiers do: [ :each |
			aStream
				space;
				nextPutAll: each ].
	self writeChoicesOn: aStream
]
