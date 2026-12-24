"
I say what a type is.

- #subset: `.type City <: symbol`
- #alias: `.type City = symbol`
- #union: `.type Place = City | Country`
"
Class {
	#name : 'DLTypeDeclaration',
	#superclass : 'DLNode',
	#instVars : [
		'name',
		'form',
		'names'
	],
	#category : 'Datalog-Core-Types',
	#package : 'Datalog-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
DLTypeDeclaration class >> name: aString form: aSymbol names: someStrings [

	^ self new setName: aString form: aSymbol names: someStrings
]

{ #category : 'accessing' }
DLTypeDeclaration >> branches [
	"Only a sum type has some."

	^ #(  )
]

{ #category : 'accessing' }
DLTypeDeclaration >> fieldLists [
	"The fields of my values, for each kind of record that I have."

	^ #(  )
]

{ #category : 'accessing' }
DLTypeDeclaration >> form [

	^ form
]

{ #category : 'testing' }
DLTypeDeclaration >> isCompound [

	^ self fieldLists isNotEmpty
]

{ #category : 'testing' }
DLTypeDeclaration >> isSubset [

	^ form = #subset
]

{ #category : 'testing' }
DLTypeDeclaration >> isUnion [

	^ form = #union
]

{ #category : 'accessing' }
DLTypeDeclaration >> name [

	^ name
]

{ #category : 'accessing' }
DLTypeDeclaration >> names [
	"The types that I am made from."

	^ names
]

{ #category : 'initialization' }
DLTypeDeclaration >> setName: aString form: aSymbol names: someStrings [

	name := aString.
	form := aSymbol.
	names := someStrings
]

{ #category : 'copying' }
DLTypeDeclaration >> takeNamesFrom: aRenaming [

	name := aRenaming declaredType: name.
	names := names collect: [ :each | aRenaming type: each ]
]

{ #category : 'converting' }
DLTypeDeclaration >> typeFrom: someTypes in: aDLTypes [
	"Answer my type, for the types of my names."

	self isUnion ifTrue: [ ^ DLUnionType named: name elements: someTypes ].
	^ self isSubset
		  ifTrue: [ DLSubsetType named: name base: someTypes first ]
		  ifFalse: [ someTypes first ]
]

{ #category : 'printing' }
DLTypeDeclaration >> writeOn: aStream [

	aStream
		nextPutAll: '.type ';
		nextPutAll: name;
		nextPutAll: (self isSubset
				 ifTrue: [ ' <: ' ]
				 ifFalse: [ ' = ' ]).
	names do: [ :each | aStream nextPutAll: each ] separatedBy: [ aStream nextPutAll: ' | ' ]
]
