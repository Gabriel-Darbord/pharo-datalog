"
I am a `.comp` of a text, as it is written: its types, relations, rules, files, and the components and instances in it.

	.comp Graph<T> {
		.decl edge(a: T, b: T)
		.decl path(a: T, b: T)
		path(a, b) :- edge(a, b).
		path(a, c) :- path(a, b), edge(b, c).
	}
	.init calls = Graph<symbol>

I am never changed for an instance: `DLInstantiator` makes copies of my parts, with names such as `calls.edge`.

A text is read as one more of me, without a name, around everything that is in no component.
"
Class {
	#name : 'DLComponentDeclaration',
	#superclass : 'DLNode',
	#instVars : [
		'name',
		'parameters',
		'bases',
		'enclosing',
		'types',
		'relations',
		'directives',
		'rules',
		'components',
		'instantiations',
		'overridden'
	],
	#category : 'Datalog-Core-Components',
	#package : 'Datalog-Core',
	#tag : 'Components'
}

{ #category : 'instance creation' }
DLComponentDeclaration class >> name: aString parameters: someStrings [

	^ self new setName: aString parameters: someStrings
]

{ #category : 'adding' }
DLComponentDeclaration >> addBase: aReference [

	bases add: aReference
]

{ #category : 'adding' }
DLComponentDeclaration >> addComponent: aDeclaration [
	"What is only in a text is in no component."

	name ifNotNil: [ aDeclaration enclosing: self ].
	components add: aDeclaration
]

{ #category : 'adding' }
DLComponentDeclaration >> addDirective: aDirective [

	directives add: aDirective
]

{ #category : 'adding' }
DLComponentDeclaration >> addInstantiation: anInstantiation [

	instantiations add: anInstantiation
]

{ #category : 'adding' }
DLComponentDeclaration >> addOverridden: aString [

	overridden add: aString
]

{ #category : 'adding' }
DLComponentDeclaration >> addRelation: aDeclaration [

	relations add: aDeclaration
]

{ #category : 'adding' }
DLComponentDeclaration >> addRule: aRule [

	rules add: aRule
]

{ #category : 'adding' }
DLComponentDeclaration >> addType: aDeclaration [

	types add: aDeclaration
]

{ #category : 'accessing' }
DLComponentDeclaration >> bases [
	"The components that I inherit from."

	^ bases
]

{ #category : 'accessing' }
DLComponentDeclaration >> bindingsFor: someStrings in: aDictionary [
	"Answer what my parameters stand for, when these names are given for them. A name can itself be a parameter of the component that gives it."

	parameters size = someStrings size ifFalse: [ ^ aDictionary ].
	^ Dictionary newFromKeys: parameters andValues: (someStrings collect: [ :each | aDictionary at: each ifAbsent: [ each ] ])
]

{ #category : 'accessing' }
DLComponentDeclaration >> components [

	^ components
]

{ #category : 'accessing' }
DLComponentDeclaration >> directives [

	^ directives
]

{ #category : 'accessing' }
DLComponentDeclaration >> enclosing [
	"The component in which I am declared, or nil."

	^ enclosing
]

{ #category : 'accessing' }
DLComponentDeclaration >> enclosing: aDeclarationOrNil [

	enclosing := aDeclarationOrNil
]

{ #category : 'initialization' }
DLComponentDeclaration >> initialize [

	super initialize.
	parameters := #(  ).
	bases := OrderedCollection new.
	types := OrderedCollection new.
	relations := OrderedCollection new.
	directives := OrderedCollection new.
	rules := OrderedCollection new.
	components := OrderedCollection new.
	instantiations := OrderedCollection new.
	overridden := Set new
]

{ #category : 'accessing' }
DLComponentDeclaration >> instantiations [

	^ instantiations
]

{ #category : 'accessing' }
DLComponentDeclaration >> name [
	"Nil when I stand for a whole text."

	^ name
]

{ #category : 'accessing' }
DLComponentDeclaration >> overridden [
	"The names of the relations whose inherited rules I leave out."

	^ overridden
]

{ #category : 'accessing' }
DLComponentDeclaration >> parameters [

	^ parameters
]

{ #category : 'accessing' }
DLComponentDeclaration >> relations [

	^ relations
]

{ #category : 'accessing' }
DLComponentDeclaration >> rules [
	"With the facts, which are rules without a body."

	^ rules
]

{ #category : 'initialization' }
DLComponentDeclaration >> setName: aString parameters: someStrings [

	name := aString.
	parameters := someStrings
]

{ #category : 'accessing' }
DLComponentDeclaration >> types [

	^ types
]

{ #category : 'printing' }
DLComponentDeclaration >> writeOn: aStream [

	aStream nextPutAll: '.comp '.
	(DLComponentReference componentName: (name ifNil: [ '' ]) arguments: parameters) writeOn: aStream
]
