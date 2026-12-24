"
I am the type of all numbers, or all strings. Each primitive type has one: the constants of a program are only of the root type until something says more.
"
Class {
	#name : 'DLRootType',
	#superclass : 'DLType',
	#category : 'Datalog-Core-Types',
	#package : 'Datalog-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
DLRootType class >> named: aSymbol [

	^ self new
		  name: aSymbol;
		  yourself
]

{ #category : 'testing' }
DLRootType >> isRoot [

	^ true
]

{ #category : 'accessing' }
DLRootType >> root [

	^ self
]
