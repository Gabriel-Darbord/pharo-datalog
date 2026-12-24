"
I say what is in a record: `.type List = [ head: number, tail: List ]`.
"
Class {
	#name : 'DLRecordDeclaration',
	#superclass : 'DLTypeDeclaration',
	#instVars : [
		'fields'
	],
	#category : 'Datalog-Core-Types',
	#package : 'Datalog-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
DLRecordDeclaration class >> name: aString fields: someColumns [

	^ (self name: aString form: #record names: #(  ))
		  setFields: someColumns;
		  yourself
]

{ #category : 'accessing' }
DLRecordDeclaration >> fieldLists [

	^ { fields }
]

{ #category : 'accessing' }
DLRecordDeclaration >> fields [

	^ fields
]

{ #category : 'initialization' }
DLRecordDeclaration >> setFields: someColumns [

	fields := someColumns asArray
]

{ #category : 'copying' }
DLRecordDeclaration >> takeNamesFrom: aRenaming [

	super takeNamesFrom: aRenaming.
	fields := fields collect: [ :each | each renamedBy: aRenaming ]
]

{ #category : 'converting' }
DLRecordDeclaration >> typeFrom: someTypes in: aDLTypes [

	^ (DLRecordType named: name in: aDLTypes)
		  setFields: fields;
		  yourself
]

{ #category : 'printing' }
DLRecordDeclaration >> writeOn: aStream [

	aStream
		nextPutAll: '.type ';
		nextPutAll: name;
		nextPutAll: ' = ['.
	fields do: [ :each | aStream print: each ] separatedBy: [ aStream nextPutAll: ', ' ].
	aStream nextPut: $]
]
