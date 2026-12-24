"
I compare the relations about code with what the image says itself, and the questions with loops written by hand.
"
Class {
	#name : 'DLCodeTest',
	#superclass : 'TestCase',
	#instVars : [
		'code'
	],
	#category : 'Datalog-Code-Tests',
	#package : 'Datalog-Code-Tests'
}

{ #category : 'tests' }
DLCodeTest >> ask: aBlock equals: aCollection [

	self assertCollection: (code ask: aBlock) hasSameElements: aCollection
]

{ #category : 'accessing' }
DLCodeTest >> defaultTimeLimit [

	^ 5 minutes
]

{ #category : 'by hand' }
DLCodeTest >> from: anObject by: aBlock [
	"Everything that is found from the object, by going on from what is found."

	| found waiting |
	found := Set new.
	waiting := OrderedCollection with: anObject.
	[ waiting isEmpty ] whileFalse: [
			(aBlock value: waiting removeFirst) do: [ :each |
					(found includes: each) ifFalse: [
							found add: each.
							waiting add: each ] ] ].
	^ found
]

{ #category : 'by hand' }
DLCodeTest >> methodsReachedFrom: aMethod [

	| implementors found selectors waiting |
	implementors := code methods groupedBy: [ :each | each selector ].
	found := Set new.
	selectors := Set new.
	waiting := OrderedCollection with: aMethod.
	[ waiting isEmpty ] whileFalse: [
			(code selectorsNamedBy: waiting removeFirst) do: [ :selector |
					(selectors includes: selector) ifFalse: [
							selectors add: selector.
							(implementors at: selector ifAbsent: [ #(  ) ]) do: [ :each |
									(found includes: each) ifFalse: [
											found add: each.
											waiting add: each ] ] ] ] ].
	^ found
]

{ #category : 'by hand' }
DLCodeTest >> packagesUsed [
	"What the relation `uses` says, with loops: the packages that each package uses."

	| used add |
	used := Dictionary new.
	add := [ :user :package | user = package ifFalse: [ (used at: user ifAbsentPut: [ Set new ]) add: package ] ].
	code methods do: [ :method |
			| user |
			user := method package.
			add value: user value: method methodClass package.
			(code classesNamedBy: method) do: [ :each | add value: user value: each package ] ].
	code classes do: [ :class |
			class superclass ifNotNil: [ :parent | add value: class package value: parent package ].
			class traitComposition traits do: [ :trait | add value: class package value: trait package ] ].
	^ used
]

{ #category : 'running' }
DLCodeTest >> setUp [

	super setUp.
	code := DLCode new
]

{ #category : 'tests' }
DLCodeTest >> testClassesInheritingASender [

	| expected |
	expected := OrderedCollection new.
	code methods do: [ :method |
			(method messages includes: #shouldNotImplement) ifTrue: [
					method methodClass allSubclassesDo: [ :class |
							(class lookupSelector: method selector) == method ifTrue: [
									expected add: {
											class.
											method } ] ] ] ].
	self assertCollection: (code classesInheritingASenderOf: #shouldNotImplement) hasSameElements: expected
]

{ #category : 'tests' }
DLCodeTest >> testExtensionsBelongToTheirPackage [

	| package |
	package := PackageOrganizer default packageNamed: 'Kernel-Extended-Tests' ifAbsent: [ (DLProgram >> #ask:) package ].
	self
		ask: [ :m |
				(code relationNamed: 'definedIn') @ {
					m.
					package } ]
		equals: (code methods select: [ :each | each package = package ])
]

{ #category : 'tests' }
DLCodeTest >> testImplementors [

	self
		ask: [ :m |
				(code relationNamed: 'method') @ {
					m.
					DLTerm any.
					#do: } ]
		equals: (SystemNavigation default allImplementorsOf: #do:)
]

{ #category : 'tests' }
DLCodeTest >> testIncompleteClasses [

	| expected |
	expected := OrderedCollection new.
	code methods do: [ :method |
			method isAbstract ifTrue: [
					method methodClass withAllSubclassesDo: [ :class |
							(class subclasses isEmpty and: [ (class lookupSelector: method selector) == method ]) ifTrue: [
									expected add: {
											class.
											method selector } ] ] ] ].
	self assertCollection: code incompleteClasses hasSameElements: expected
]

{ #category : 'tests' }
DLCodeTest >> testPackageCircles [
	"Two packages are in a circle when each is found from the other."

	| used found groups |
	used := self packagesUsed.
	found := Dictionary new.
	code packages do: [ :each | found at: each put: (self from: each by: [ :package | used at: package ifAbsent: [ #(  ) ] ]) ].
	groups := code packages
		          select: [ :each | (found at: each) includes: each ]
		          thenCollect: [ :each | (found at: each) select: [ :other | (found at: other) includes: each ] ].
	self denyEmpty: groups.
	self assertCollection: code packageCircles hasSameElements: groups asSet
]

{ #category : 'tests' }
DLCodeTest >> testReachedMethods [

	| start |
	start := DLCodeSample methods first.
	self assertCollection: (code methodsReachedFrom: start) hasSameElements: (self methodsReachedFrom: start)
]

{ #category : 'tests' }
DLCodeTest >> testReachedThroughASymbol [

	| start reached |
	start := DLCodeSymbolSample >> #sampleSymbolIn:.
	reached := DLCodeSymbolSample >> #sampleReached.
	self assertCollection: (code methodsReachedFrom: start) includesAll: { reached }.
	self assert: (code holds: [
				 (code relationNamed: 'calls') @ {
					 start.
					 reached } ])
]

{ #category : 'tests' }
DLCodeTest >> testReferences [

	{
		OrderedCollection.
		DLProgram } do: [ :class |
			self
				ask: [ :m |
						(code relationNamed: 'refers') @ {
							m.
							class } ]
				equals: (SystemNavigation default allReferencesTo: class binding) ]
]

{ #category : 'tests' }
DLCodeTest >> testSenders [
	"The image counts a symbol as a sender too."

	#( #printOn: #halt #ifTrue: #+ ) do: [ :selector |
			self
				ask: [ :m |
						(code relationNamed: 'names') @ {
							m.
							selector } ]
				equals: (SystemNavigation default allSendersOf: selector) ]
]

{ #category : 'tests' }
DLCodeTest >> testSentSelectors [

	{
		(OrderedCollection >> #removeFirst).
		(Collection >> #detect:ifNone:) } do: [ :method |
			self
				ask: [ :s |
						(code relationNamed: 'sends') @ {
							method.
							s } ]
				equals: method messages ]
]

{ #category : 'tests' }
DLCodeTest >> testSubclasses [

	{
		Collection.
		Magnitude.
		TestCase.
		Error } do: [ :class |
			self
				ask: [ :c |
						(code relationNamed: 'inherits') @ {
							c.
							class } ]
				equals: class allSubclasses ]
]

{ #category : 'tests' }
DLCodeTest >> testSuperclasses [

	{
		OrderedCollection.
		SmallInteger.
		self class.
		Metaclass class } do: [ :class |
			self
				ask: [ :c |
						(code relationNamed: 'inherits') @ {
							class.
							c } ]
				equals: class allSuperclasses ]
]

{ #category : 'tests' }
DLCodeTest >> testTraits [

	self
		ask: [ :c |
				(code relationNamed: 'trait') @ {
					c.
					TSortable } ]
		equals: (self class environment allClassesAndTraits select: [ :each | each traitComposition traits includes: TSortable ])
]

{ #category : 'tests' }
DLCodeTest >> testUnderstoodMethods [

	{
		OrderedCollection.
		OrderedCollection class.
		Set } do: [ :class |
			self
				ask: [ :s :m |
						(code relationNamed: 'understands') @ {
							class.
							s.
							m } ]
				equals: (class allSelectors collect: [ :each |
							 {
								 each.
								 (class lookupSelector: each) } ]) ]
]

{ #category : 'tests' }
DLCodeTest >> testUnreachedMethods [
	"No other method may name these selectors, not even this test."

	self assertCollection: (code unreachedMethodsOf: DLCodeSample package) hasSameElements: DLCodeSample methods
]

{ #category : 'tests' }
DLCodeTest >> testWhyAMethodIsReached [
	"The proof starts at the method, and needs only what it reaches, not the calls of the whole image."

	| proof |
	proof := (code relationNamed: 'reaches') why: {
			         (OrderedCollection >> #removeFirst).
			         (Object >> #halt) }.
	self assert: proof fact last identicalTo: Object >> #halt.
	self assert: proof premises first relation name equals: 'reachesSelector'.
	self deny: (code relationNamed: 'reachesSelector') component isComputed
]
