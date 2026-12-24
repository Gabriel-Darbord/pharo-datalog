"
I am a `.decl` that makes a relation from the rounds of another one: `.decl news = debug_delta(path)`. My columns are known only when the other relation is.
"
Class {
	#name : 'DLDeltaDeclaration',
	#superclass : 'DLRelationDeclaration',
	#instVars : [
		'sourceName'
	],
	#category : 'Datalog-Core-Text',
	#package : 'Datalog-Core',
	#tag : 'Text'
}

{ #category : 'testing' }
DLDeltaDeclaration >> isDelta [

	^ true
]

{ #category : 'converting' }
DLDeltaDeclaration >> relationIn: aProgram [
	"When there is no such relation, the check says so."

	| source |
	source := aProgram relationNamed: sourceName ifAbsent: [ nil ].
	^ (DLDeltaRelation
		   named: name
		   madeOf: (source ifNil: [ #(  ) ] ifNotNil: [ source columns copyWith: (DLColumn name: '<iteration>' typeName: 'unsigned') ])
		   in: aProgram)
		  qualifiers: qualifiers;
		  place: place;
		  sourceName: sourceName;
		  yourself
]

{ #category : 'initialization' }
DLDeltaDeclaration >> sourceName: aString [

	sourceName := aString
]

{ #category : 'copying' }
DLDeltaDeclaration >> takeNamesFrom: aRenaming [

	super takeNamesFrom: aRenaming.
	sourceName := aRenaming relation: sourceName
]

{ #category : 'printing' }
DLDeltaDeclaration >> writeOn: aStream [

	aStream
		nextPutAll: '.decl ';
		nextPutAll: name;
		nextPutAll: ' = debug_delta(';
		nextPutAll: sourceName;
		nextPut: $)
]
