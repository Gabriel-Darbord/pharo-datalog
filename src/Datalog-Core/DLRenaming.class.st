"
I say how the parts of a component are called in one of its instances. I know the types given for its parameters, and the full names of everything that the instances declare.

A component has several of me in one instance when it inherits: each component has its own parameters.
"
Class {
	#name : 'DLRenaming',
	#superclass : 'Object',
	#instVars : [
		'instance',
		'bindings',
		'relationNames',
		'typeNames'
	],
	#category : 'Datalog-Core-Components',
	#package : 'Datalog-Core',
	#tag : 'Components'
}

{ #category : 'instance creation' }
DLRenaming class >> in: anInstance bindings: aDictionary relationNames: aSet typeNames: anotherSet [

	^ self new
		  setInstance: anInstance
		  bindings: aDictionary
		  relationNames: aSet
		  typeNames: anotherSet
]

{ #category : 'names' }
DLRenaming >> declared: aString [
	"The full name of something that the component declares."

	^ instance nameOf: aString
]

{ #category : 'names' }
DLRenaming >> declaredType: aString [
	"The full name of a type that the component declares. When this is the name of a parameter, Souffle takes the name given for it."

	^ self declared: (bindings at: aString ifAbsent: [ aString ])
]

{ #category : 'names' }
DLRenaming >> place: aPlaceOrNil [

	^ aPlaceOrNil ifNotNil: [ aPlaceOrNil in: instance name ]
]

{ #category : 'names' }
DLRenaming >> relation: aString [

	^ instance find: aString among: relationNames
]

{ #category : 'initialization' }
DLRenaming >> setInstance: anInstance bindings: aDictionary relationNames: aSet typeNames: anotherSet [

	instance := anInstance.
	bindings := aDictionary.
	relationNames := aSet.
	typeNames := anotherSet
]

{ #category : 'names' }
DLRenaming >> type: aString [
	"In a declaration, a type can be a parameter."

	^ self typeInRule: (bindings at: aString ifAbsent: [ aString ])
]

{ #category : 'names' }
DLRenaming >> typeInRule: aString [
	"In a rule, Souffle does not know the parameters. A branch of a sum type has its name among those of the types."

	^ instance find: aString among: typeNames
]
