"
I am a type with fewer values than another one: `.type City <: symbol`. Nothing says which ones, but a program does not mix them by mistake.
"
Class {
	#name : 'DLSubsetType',
	#superclass : 'DLType',
	#instVars : [
		'base'
	],
	#category : 'Datalog-Core-Types',
	#package : 'Datalog-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
DLSubsetType class >> named: aString base: aType [

	^ self new
		  name: aString;
		  base: aType;
		  yourself
]

{ #category : 'accessing' }
DLSubsetType >> base: aType [

	base := aType
]

{ #category : 'testing' }
DLSubsetType >> isUnder: aType [

	^ base isSubtypeOf: aType
]

{ #category : 'accessing' }
DLSubsetType >> root [

	^ base root
]
