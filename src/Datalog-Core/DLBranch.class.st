"
I am one of the branches of a sum type, with the fields of its values: `Circle { radius: number }`.
"
Class {
	#name : 'DLBranch',
	#superclass : 'DLNode',
	#instVars : [
		'name',
		'fields'
	],
	#category : 'Datalog-Core-Types',
	#package : 'Datalog-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
DLBranch class >> name: aString fields: someColumns [

	^ self new setName: aString asString fields: someColumns
]

{ #category : 'accessing' }
DLBranch >> fields [

	^ fields
]

{ #category : 'accessing' }
DLBranch >> name [

	^ name
]

{ #category : 'initialization' }
DLBranch >> setName: aString fields: someColumns [

	name := aString.
	fields := someColumns
]

{ #category : 'copying' }
DLBranch >> takeNamesFrom: aRenaming [

	name := aRenaming declaredType: name.
	fields := fields collect: [ :each | each renamedBy: aRenaming ]
]

{ #category : 'printing' }
DLBranch >> writeOn: aStream [

	aStream
		nextPutAll: name;
		nextPutAll: ' {'.
	fields do: [ :each | aStream print: each ] separatedBy: [ aStream nextPutAll: ', ' ].
	aStream nextPut: $}
]
