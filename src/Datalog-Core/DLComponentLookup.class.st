"
I find the component with a name, seen from inside another one: among those that it declares, then among those of the components it inherits from, then the same in the component around it, and at last among those that are in no component.
"
Class {
	#name : 'DLComponentLookup',
	#superclass : 'Object',
	#instVars : [
		'globals',
		'resolving'
	],
	#category : 'Datalog-Core-Components',
	#package : 'Datalog-Core',
	#tag : 'Components'
}

{ #category : 'instance creation' }
DLComponentLookup class >> among: someDeclarations [

	^ self new setGlobals: someDeclarations
]

{ #category : 'accessing' }
DLComponentLookup >> baseFor: aReference of: aDeclaration bindings: aDictionary [
	"Answer a component that this one inherits from, or nil. A name whose search needs the same name again has no answer."

	(resolving includes: aReference) ifTrue: [ ^ nil ].
	resolving add: aReference.
	^ [ self find: aReference componentName from: aDeclaration enclosing bindings: aDictionary ] ensure: [
		  resolving remove: aReference ]
]

{ #category : 'accessing' }
DLComponentLookup >> find: aString from: aDeclarationOrNil bindings: aDictionary [
	"Answer a declaration, or nil when there is none. The name can be a parameter, which the bindings say."

	^ self
		  find: aString
		  from: aDeclarationOrNil
		  bindings: aDictionary
		  seen: IdentitySet new
]

{ #category : 'private' }
DLComponentLookup >> find: aString from: aDeclarationOrNil bindings: aDictionary seen: aSet [

	| name scope |
	name := aDictionary at: aString ifAbsent: [ aString ].
	scope := aDeclarationOrNil.
	[ scope isNil ] whileFalse: [
			scope components detect: [ :each | each name = name ] ifFound: [ :each | ^ each ].
			(aSet includes: scope) ifTrue: [ ^ nil ].
			aSet add: scope.
			scope bases do: [ :each |
					(self baseFor: each of: scope bindings: aDictionary) ifNotNil: [ :base |
							(self
								 find: aString
								 from: base
								 bindings: aDictionary
								 seen: aSet) ifNotNil: [ :found | ^ found ] ] ].
			scope := scope enclosing ].
	^ globals detect: [ :each | each name = name ] ifNone: [ nil ]
]

{ #category : 'initialization' }
DLComponentLookup >> setGlobals: someDeclarations [

	globals := someDeclarations.
	resolving := IdentitySet new
]
