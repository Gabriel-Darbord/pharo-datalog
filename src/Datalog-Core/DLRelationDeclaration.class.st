"
I am a `.decl` of a text: `.decl edge(from: number, to: number) inline`. A program makes a relation from me, and a component has me once for all its instances.
"
Class {
	#name : 'DLRelationDeclaration',
	#superclass : 'DLNode',
	#instVars : [
		'name',
		'columns',
		'qualifiers'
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
DLRelationDeclaration >> columns [

	^ columns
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

	^ (DLRelation named: name madeOf: columns in: aProgram)
		  qualifiers: qualifiers;
		  place: place;
		  yourself
]

{ #category : 'initialization' }
DLRelationDeclaration >> setName: aString columns: someColumns qualifiers: someStrings [

	name := aString.
	columns := someColumns.
	qualifiers := someStrings
]

{ #category : 'copying' }
DLRelationDeclaration >> takeNamesFrom: aRenaming [

	name := aRenaming declared: name.
	columns := columns collect: [ :each | each renamedBy: aRenaming ]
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
				nextPutAll: each ]
]
