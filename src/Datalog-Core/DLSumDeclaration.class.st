"
I say what the branches of a sum type are: `.type Shape = Circle { radius: number } | Point {}`.
"
Class {
	#name : 'DLSumDeclaration',
	#superclass : 'DLTypeDeclaration',
	#instVars : [
		'branches'
	],
	#category : 'Datalog-Core-Types',
	#package : 'Datalog-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
DLSumDeclaration class >> name: aString branches: someBranches [

	^ (self name: aString form: #sum names: #(  ))
		  setBranches: someBranches;
		  yourself
]

{ #category : 'accessing' }
DLSumDeclaration >> branches [

	^ branches
]

{ #category : 'accessing' }
DLSumDeclaration >> fieldLists [

	^ branches collect: [ :each | each fields ]
]

{ #category : 'initialization' }
DLSumDeclaration >> setBranches: someBranches [

	branches := someBranches asArray
]

{ #category : 'copying' }
DLSumDeclaration >> takeNamesFrom: aRenaming [

	super takeNamesFrom: aRenaming.
	branches := branches collect: [ :each | each renamedBy: aRenaming ]
]

{ #category : 'converting' }
DLSumDeclaration >> typeFrom: someTypes in: aDLTypes [

	^ (DLSumType named: name in: aDLTypes)
		  setBranches: branches;
		  yourself
]

{ #category : 'printing' }
DLSumDeclaration >> writeOn: aStream [

	aStream
		nextPutAll: '.type ';
		nextPutAll: name;
		nextPutAll: ' = '.
	branches do: [ :each | aStream print: each ] separatedBy: [ aStream nextPutAll: ' | ' ]
]
