"
I find the files that a program includes, and only in the folders that the user gave.

	(DLSourceFolders on: { FileLocator home / 'analysis' }) find: 'lists.dl' from: nil ifNone: [ :isOutside | nil ]

I look beside the file that includes, then in each folder. A name can go up with `..` and a file can be a link, so I follow the path to the real file first, and refuse it when it is in none of the folders.
"
Class {
	#name : 'DLSourceFolders',
	#superclass : 'Object',
	#instVars : [
		'folders'
	],
	#category : 'Datalog-Core-Text',
	#package : 'Datalog-Core',
	#tag : 'Text'
}

{ #category : 'instance creation' }
DLSourceFolders class >> on: someFolders [

	^ self new setFolders: someFolders
]

{ #category : 'accessing' }
DLSourceFolders >> find: aString from: aFolderOrNil ifNone: aBlock [
	"Answer the file with this name. The block gets whether the name leads out of the folders."

	| isOutside |
	isOutside := false.
	(self placesOf: aString from: aFolderOrNil) do: [ :each |
			| file |
			file := self realFileOf: each.
			(file isNotNil and: [ self holds: file ])
				ifFalse: [ isOutside := true ]
				ifTrue: [ file isFile ifTrue: [ ^ file ] ] ].
	^ aBlock value: isOutside
]

{ #category : 'accessing' }
DLSourceFolders >> holds: aFile [

	^ folders anySatisfy: [ :each | each = aFile or: [ each contains: aFile ] ]
]

{ #category : 'accessing' }
DLSourceFolders >> isEmpty [

	^ folders isEmpty
]

{ #category : 'private' }
DLSourceFolders >> placesOf: aString from: aFolderOrNil [

	| path starts |
	path := Path from: aString.
	path isAbsolute ifTrue: [ ^ folders collect: [ :each | each fileSystem referenceTo: path ] ].
	starts := aFolderOrNil ifNil: [ folders ] ifNotNil: [ { aFolderOrNil } , folders ].
	^ starts collect: [ :each |
		  each fileSystem referenceTo: (path segments inject: each path into: [ :sum :segment | sum / segment ]) ]
]

{ #category : 'private' }
DLSourceFolders >> realFileOf: aFile [
	"Follow the links and the `..` of a path, from its beginning. Nil when the links go round."

	| done links rest |
	done := aFile fileSystem root.
	rest := OrderedCollection withAll: aFile absolutePath segments.
	links := 0.
	[ rest isEmpty ] whileFalse: [
			| segment next |
			segment := rest removeFirst.
			segment = '..'
				ifTrue: [ done := done parent ]
				ifFalse: [
						(#( '.' '' ) includes: segment) ifFalse: [
								next := done / segment.
								next isSymlink
									ifFalse: [ done := next ]
									ifTrue: [
											| target |
											(links := links + 1) > 40 ifTrue: [ ^ nil ].
											target := self targetOf: next.
											target isAbsolute ifTrue: [ done := aFile fileSystem root ].
											rest addAllFirst: target segments ] ] ] ].
	^ done
]

{ #category : 'initialization' }
DLSourceFolders >> setFolders: someFolders [

	folders := OrderedCollection new.
	someFolders do: [ :each | (self realFileOf: each asFileReference) ifNotNil: [ :folder | folders add: folder ] ]
]

{ #category : 'private' }
DLSourceFolders >> targetOf: aLink [
	"The path that a link says, which can be relative to its folder. #targetPath makes it relative to the folder of the image."

	^ Path from: aLink symlinkEntry statAttributes first
]
