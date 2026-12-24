"
I make the instances of the components of a text, and add everything to a program.

	DLInstantiator add: aDeclaration to: aProgram

The rules of an instance are copies of those of its component, at the same place in the text, with the full names of the relations. So a proof in the instance `calls` shows `calls.path(a, b) :- calls.edge(a, b).`, and an error names the line and the instance.

The names, the types and the rules are those that Souffle gives. The first component that needs itself without end stops everything with an error, and so does a text that asks for too many instances.
"
Class {
	#name : 'DLInstantiator',
	#superclass : 'Object',
	#instVars : [
		'unit',
		'lookup',
		'relationNames',
		'typeNames',
		'types',
		'relations',
		'directives',
		'rules',
		'count',
		'program'
	],
	#category : 'Datalog-Core-Components',
	#package : 'Datalog-Core',
	#tag : 'Components'
}

{ #category : 'instance creation' }
DLInstantiator class >> add: aDeclaration to: aProgram [

	(self new setUnit: aDeclaration program: aProgram) add
]

{ #category : 'accessing' }
DLInstantiator class >> countLimit [
	"A short text can ask for more instances than any computer can make: two in each component, and one component in the other."

	^ 100000
]

{ #category : 'accessing' }
DLInstantiator class >> depthLimit [
	"As in Souffle."

	^ 100
]

{ #category : 'instantiating' }
DLInstantiator >> add [
	"The program changes only when nothing is wrong in the components."

	(DLComponentChecker for: unit in: program lookup: lookup) check.
	unit instantiations do: [ :each |
			self
				instantiate: each
				from: nil
				in: nil
				bindings: Dictionary new ].
	self fillProgram
]

{ #category : 'private' }
DLInstantiator >> checkDirectives: someDirectives [
	"As Souffle does in components, and nowhere else: refuse to do the same with a relation as the first of its directives, but for `.output`."

	| firsts problems |
	firsts := Dictionary new.
	problems := OrderedCollection new.
	someDirectives do: [ :each |
			firsts
				at: each relationName
				ifPresent: [ :first |
						(first kind = each kind and: [ each kind ~= #output ]) ifTrue: [
							problems add:
								(DLProblem kind: #redefinition text: 'There is already an .' , each kind , ' for ' , each relationName node: each) ] ]
				ifAbsent: [ firsts at: each relationName put: each ] ].
	problems ifNotEmpty: [ DLProgramError signalProblems: problems ]
]

{ #category : 'instantiating' }
DLInstantiator >> collect: aDeclaration in: anInstance bindings: aDictionary overridden: aSet [
	"Take the parts of the component and of those that it inherits from. The set has the names of the relations whose rules are replaced."

	aDeclaration bases do: [ :each |
			| base bindings |
			self countOneFor: each in: anInstance.
			base := lookup baseFor: each of: aDeclaration bindings: aDictionary.
			base ifNil: [ self refuseMissing: each bindings: aDictionary in: anInstance ].
			bindings := base bindingsFor: each arguments in: aDictionary.
			self instantiatePartsOf: base in: anInstance bindings: bindings.
			self
				collect: base
				in: anInstance
				bindings: bindings
				overridden: aSet , aDeclaration overridden ].
	self takePartsOf: aDeclaration overridden: aSet renaming: (DLRenaming
			 in: anInstance
			 bindings: aDictionary
			 relationNames: relationNames
			 typeNames: typeNames)
]

{ #category : 'errors' }
DLInstantiator >> countOneFor: aReference in: anInstance [

	count := count + 1.
	count > self class countLimit ifTrue: [ self refuse: aReference because: 'This text asks for too many instances' in: anInstance ]
]

{ #category : 'private' }
DLInstantiator >> fillProgram [
	"A relation that tells the rounds of another one has its columns: it is made after the others."

	| declarations ownDirectives |
	ownDirectives := self renamed: directives.
	self checkDirectives: ownDirectives.
	unit types , (self renamed: types) do: [ :each | program addTypeDeclaration: each ].
	declarations := unit relations , (self renamed: relations).
	(declarations reject: [ :each | each isDelta ]) , (declarations select: [ :each | each isDelta ]) do: [ :each |
		program declare: (each relationIn: program) ].
	unit directives , ownDirectives do: [ :each | program addDirective: each ].
	unit components do: [ :each | program addComponentDeclaration: each ].
	unit rules , (self renamed: rules) do: [ :each |
			each isFact
				ifTrue: [ program addFact: each ]
				ifFalse: [ program addRule: each ] ]
]

{ #category : 'instantiating' }
DLInstantiator >> instantiate: anInstantiation from: aDeclarationOrNil in: anInstanceOrNil bindings: aDictionary [
	"The first component is the one where the `.init` is, and the bindings are those of its parameters."

	| declaration instance bindings |
	instance := DLInstance named: anInstantiation instanceName in: anInstanceOrNil.
	self countOneFor: anInstantiation in: instance.
	instance depth > self class depthLimit ifTrue: [
		self refuse: anInstantiation because: 'Too many instances in each other, as for a component that contains itself' in: instance ].
	declaration := lookup find: anInstantiation componentName from: aDeclarationOrNil bindings: aDictionary.
	declaration ifNil: [ self refuseMissing: anInstantiation bindings: aDictionary in: instance ].
	bindings := declaration bindingsFor: anInstantiation arguments in: aDictionary.
	self instantiatePartsOf: declaration in: instance bindings: bindings.
	self
		collect: declaration
		in: instance
		bindings: bindings
		overridden: Set new
]

{ #category : 'instantiating' }
DLInstantiator >> instantiatePartsOf: aDeclaration in: anInstance bindings: aDictionary [

	aDeclaration instantiations do: [ :each |
			self
				instantiate: each
				from: aDeclaration
				in: anInstance
				bindings: aDictionary ]
]

{ #category : 'errors' }
DLInstantiator >> refuse: aReference because: aString in: anInstance [

	DLProgramError signalProblems: { (DLProblem kind: #component text: aString node: (aReference copy
				  place: (aReference place in: anInstance name);
				  yourself)) }
]

{ #category : 'errors' }
DLInstantiator >> refuseMissing: aReference bindings: aDictionary in: anInstance [

	| name |
	name := aReference componentName.
	self refuse: aReference because: 'There is no component ' , (aDictionary at: name ifAbsent: [ name ]) in: anInstance
]

{ #category : 'private' }
DLInstantiator >> renamed: someAssociations [

	^ someAssociations collect: [ :each | each key renamedBy: each value ]
]

{ #category : 'initialization' }
DLInstantiator >> setUnit: aDeclaration program: aProgram [

	unit := aDeclaration.
	program := aProgram.
	lookup := DLComponentLookup among: program componentDeclarations , unit components.
	relationNames := Set new.
	typeNames := Set new.
	count := 0.
	types := OrderedCollection new.
	relations := OrderedCollection new.
	directives := OrderedCollection new.
	rules := OrderedCollection new
]

{ #category : 'instantiating' }
DLInstantiator >> takePartsOf: aDeclaration overridden: aSet renaming: aRenaming [
	"The parts are renamed only when all the names are known."

	aDeclaration types do: [ :each |
			typeNames add: (aRenaming declaredType: each name).
			each branches do: [ :branch | typeNames add: (aRenaming declaredType: branch name) ].
			types add: each -> aRenaming ].
	aDeclaration relations do: [ :each |
			relationNames add: (aRenaming declared: each name).
			relations add: each -> aRenaming ].
	aDeclaration directives do: [ :each | directives add: each -> aRenaming ].
	aDeclaration rules do: [ :each |
		(aSet includes: (each heads first relationName copyUpTo: $.)) ifFalse: [ rules add: each -> aRenaming ] ]
]
