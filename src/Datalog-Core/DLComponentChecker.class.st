"
I say what is wrong in the components of a text before an instance is made: a component that is not there, a wrong number of parameters, a component that inherits from itself, an `.override` of what cannot be replaced, and two things with one name.
"
Class {
	#name : 'DLComponentChecker',
	#superclass : 'Object',
	#instVars : [
		'program',
		'unit',
		'lookup',
		'problems'
	],
	#category : 'Datalog-Core-Components',
	#package : 'Datalog-Core',
	#tag : 'Components'
}

{ #category : 'instance creation' }
DLComponentChecker class >> for: aDeclaration in: aProgram lookup: aLookup [

	^ self new setUnit: aDeclaration program: aProgram lookup: aLookup
]

{ #category : 'private' }
DLComponentChecker >> add: aString at: aNode [

	problems add: (DLProblem kind: #component text: aString node: aNode)
]

{ #category : 'private' }
DLComponentChecker >> ancestorsOf: aDeclaration [
	"With the component itself when it inherits from itself."

	| found next |
	found := IdentitySet new.
	next := OrderedCollection with: aDeclaration.
	[ next isEmpty ] whileFalse: [
			next removeFirst bases do: [ :each |
					(lookup find: each componentName from: aDeclaration enclosing bindings: Dictionary new) ifNotNil: [ :base |
							(found includes: base) ifFalse: [
									found add: base.
									next add: base ] ] ] ].
	^ found
]

{ #category : 'checking' }
DLComponentChecker >> check [

	unit components do: [ :each | self checkComponent: each ].
	unit instantiations do: [ :each |
			self
				checkReference: each
				from: nil
				bindings: Dictionary new
				at: each ].
	self checkNames.
	problems ifNotEmpty: [ DLProgramError signalProblems: problems asArray ]
]

{ #category : 'checking' }
DLComponentChecker >> checkComponent: aDeclaration [
	"What a parameter stands for is known only in an instance."

	| bindings ancestors |
	bindings := Dictionary newFromKeys: aDeclaration parameters andValues: aDeclaration parameters.
	aDeclaration bases do: [ :each |
			self
				checkReference: each
				from: aDeclaration enclosing
				bindings: bindings
				at: aDeclaration ].
	ancestors := self ancestorsOf: aDeclaration.
	self checkOverriddenOf: aDeclaration ancestors: ancestors.
	(ancestors includes: aDeclaration) ifTrue: [
		self add: 'The component ' , aDeclaration name , ' inherits from itself' at: aDeclaration ].
	aDeclaration components do: [ :each | self checkComponent: each ].
	aDeclaration instantiations do: [ :each |
			self
				checkReference: each
				from: aDeclaration
				bindings: bindings
				at: each ]
]

{ #category : 'checking' }
DLComponentChecker >> checkNames [
	"A component and an instance need a name that nothing else has."

	| names |
	names := Set new.
	program relations , unit relations , program typeDeclarations , unit types , program componentDeclarations do: [ :each |
		names add: each name ].
	unit components do: [ :each | self checkNew: each name among: names at: each ].
	unit instantiations do: [ :each | self checkNew: each instanceName among: names at: each ]
]

{ #category : 'private' }
DLComponentChecker >> checkNew: aString among: aSet at: aNode [

	(aSet includes: aString)
		ifTrue: [ problems add: (DLProblem kind: #redefinition text: 'There is already something with the name ' , aString node: aNode) ]
		ifFalse: [ aSet add: aString ]
]

{ #category : 'checking' }
DLComponentChecker >> checkOverriddenOf: aDeclaration ancestors: someDeclarations [

	aDeclaration relations do: [ :each |
			(aDeclaration overridden includes: each name) ifTrue: [
				self add: 'The component ' , aDeclaration name , ' declares ' , each name , ' itself, and cannot override it' at: aDeclaration ] ].
	someDeclarations do: [ :ancestor |
			ancestor relations do: [ :each |
					((aDeclaration overridden includes: each name) and: [ each isOverridable not ]) ifTrue: [
						self
							add: 'The relation ' , each name , ' of the component ' , ancestor name , ' is not declared `overridable`'
							at: aDeclaration ] ] ]
]

{ #category : 'checking' }
DLComponentChecker >> checkReference: aReference from: aDeclarationOrNil bindings: aDictionary at: aNode [

	| found |
	(aDictionary includesKey: aReference componentName) ifTrue: [ ^ self ].
	found := lookup find: aReference componentName from: aDeclarationOrNil bindings: aDictionary.
	found ifNil: [ ^ self add: 'There is no component ' , aReference componentName at: aNode ].
	found parameters size = aReference arguments size ifFalse: [
			self
				add: (String streamContents: [ :stream |
							 stream
								 nextPutAll: 'The component ';
								 nextPutAll: found name;
								 nextPutAll: ' has ';
								 print: found parameters size;
								 nextPutAll: ' parameters, not ';
								 print: aReference arguments size ])
				at: aNode ]
]

{ #category : 'initialization' }
DLComponentChecker >> setUnit: aDeclaration program: aProgram lookup: aLookup [

	unit := aDeclaration.
	program := aProgram.
	lookup := aLookup.
	problems := OrderedCollection new
]
