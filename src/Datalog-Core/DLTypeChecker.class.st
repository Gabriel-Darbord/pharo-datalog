"
I say what is wrong with the types that were found for the terms of a clause.
"
Class {
	#name : 'DLTypeChecker',
	#superclass : 'DLNodeVisitor',
	#instVars : [
		'typing',
		'denied',
		'confused'
	],
	#category : 'Datalog-Core-Types',
	#package : 'Datalog-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
DLTypeChecker class >> on: aTyping [

	^ self new setTyping: aTyping
]

{ #category : 'private' }
DLTypeChecker >> checkSizeOf: aRecordTerm for: aType [

	| expected |
	expected := (aType fieldsOf: aRecordTerm tag) size.
	expected = aRecordTerm arguments size ifTrue: [ ^ true ].
	self report: aRecordTerm reason: (String streamContents: [ :stream |
				 stream
					 nextPutAll: 'has ';
					 print: aRecordTerm arguments size;
					 nextPutAll: ' values, and ';
					 print: expected;
					 nextPutAll: ' are needed' ]).
	^ false
]

{ #category : 'initialization' }
DLTypeChecker >> initialize [

	super initialize.
	denied := OrderedCollection new.
	confused := Set new
]

{ #category : 'reporting' }
DLTypeChecker >> report: aNode prints: aString types: someTypes instead: aType [

	typing
		report: (String streamContents: [ :stream |
					 stream
						 print: aNode;
						 space;
						 nextPutAll: aString.
					 someTypes do: [ :each | stream print: each ] separatedBy: [ stream nextPutAll: ' or ' ].
					 stream
						 nextPutAll: ', and its column is of type ';
						 print: aType ])
		at: aNode
]

{ #category : 'reporting' }
DLTypeChecker >> report: aNode reason: aString [

	typing
		report: (String streamContents: [ :stream |
					 stream
						 print: aNode;
						 space;
						 nextPutAll: aString ])
		at: aNode
]

{ #category : 'initialization' }
DLTypeChecker >> setTyping: aTyping [

	typing := aTyping
]

{ #category : 'visiting' }
DLTypeChecker >> visitAggregate: anAggregate [

	(typing is: anAggregate ofKind: (typing knownOf: anAggregate)) ifFalse: [
		self report: anAggregate reason: 'needs numbers of one type' ]
]

{ #category : 'visiting' }
DLTypeChecker >> visitAtom: anAtom [
	"A value goes from the body to the head: its type must be the one of the column, or a subtype. A denied atom only asks whether it is there."

	| isDenied |
	isDenied := denied includes: anAtom.
	typing argumentsOf: anAtom do: [ :argument :type |
			| types |
			types := typing typesOf: argument.
			(types isEmptyOrNil or: [
					 types allSatisfy: [ :each |
							 isDenied
								 ifTrue: [ each root == type root ]
								 ifFalse: [ (each isSubtypeOf: type) or: [ each isRoot and: [ type isSubtypeOf: each ] ] ] ] ]) ifFalse: [
					self
						report: argument
						prints: 'is of type '
						types: types
						instead: type ] ]
]

{ #category : 'visiting' }
DLTypeChecker >> visitBranch: aBranchTerm [

	| type |
	(typing typeWithBranch: aBranchTerm tag) ifNil: [ ^ self report: aBranchTerm reason: 'names a branch that no type declares' ].
	type := typing onlyTypeOf: aBranchTerm.
	(type isNil or: [ type isSum not ]) ifTrue: [ ^ self report: aBranchTerm reason: 'is no value of the type that is needed here' ].
	(self checkSizeOf: aBranchTerm for: type) ifFalse: [ ^ self ].
	aBranchTerm arguments withIndexDo: [ :each :index |
			(type typeAt: index of: aBranchTerm tag) ifNotNil: [ :field |
					(typing typesOf: each) ifNotNil: [ :types |
							(types allSatisfy: [ :one | one isSubtypeOf: field ]) ifFalse: [
									self
										report: each
										prints: 'is of type '
										types: types
										instead: field ] ] ] ]
]

{ #category : 'visiting' }
DLTypeChecker >> visitCall: aCall [

	(aCall functor isTyped and: [ (typing knownOf: aCall) isNil ]) ifFalse: [ ^ self ].
	self report: aCall reason: ((aCall functor signaturesFor: aCall arguments size)
			 ifEmpty: [ 'has a wrong number of arguments' ]
			 ifNotEmpty: [ 'has arguments of types that do not go together' ])
]

{ #category : 'visiting' }
DLTypeChecker >> visitCast: aCast [

	(typing typeNamed: aCast typeName) ifNil: [ ^ self report: aCast reason: 'names a type that nothing declares' ].
	(typing typesOf: aCast) size = 1 ifFalse: [ self report: aCast reason: 'cannot be of this type' ]
]

{ #category : 'visiting' }
DLTypeChecker >> visitComparison: aComparison [
	"When a type is not clear, the terms themselves are reported. Without any type, nothing binds them, and this is reported too."

	| left right |
	left := typing typesOf: aComparison left.
	right := typing typesOf: aComparison right.
	(left isNil or: [ right isNil ]) ifTrue: [ ^ self ].
	(left size = 1 and: [ right size = 1 ]) ifFalse: [ ^ self ].
	(aComparison isOrder and: [ (left anyOne isEquivalentTo: right anyOne) not ]) ifTrue: [
		^ self report: aComparison reason: 'compares different types' ].
	(aComparison isOrder and: [ left anyOne isPrimitive not ]) ifTrue: [
		^ self report: aComparison left reason: 'is a record, and records have no order' ].
	aComparison isAboutText ifFalse: [ ^ self ].
	aComparison children do: [ :each | (typing is: each ofKind: #symbol) ifFalse: [ self report: each reason: 'is not a string' ] ]
]

{ #category : 'visiting' }
DLTypeChecker >> visitConstant: aConstant [

	| kind |
	kind := typing knownOf: aConstant.
	kind ifNil: [ ^ self report: aConstant reason: 'has no type that fits here' ].
	((typing is: aConstant ofKind: kind) and: [ typing holds: aConstant value as: kind ]) ifFalse: [
		self report: aConstant reason: 'is no value of the type that is needed here' ]
]

{ #category : 'visiting' }
DLTypeChecker >> visitNegation: aNegation [

	denied add: aNegation atom
]

{ #category : 'visiting' }
DLTypeChecker >> visitNil: aNil [

	| types |
	types := typing typesOf: aNil.
	(types isEmptyOrNil or: [ types anySatisfy: [ :each | each isRecord not ] ]) ifTrue: [
		self report: aNil reason: 'is no value of the type that is needed here' ]
]

{ #category : 'visiting' }
DLTypeChecker >> visitRecord: aRecordTerm [

	| type |
	type := typing onlyTypeOf: aRecordTerm.
	(type isNil or: [ type isRecord not ]) ifTrue: [ ^ self report: aRecordTerm reason: 'has no type of record that fits here' ].
	self checkSizeOf: aRecordTerm for: type
]

{ #category : 'visiting' }
DLTypeChecker >> visitVariable: aVariable [
	"Told once for a name, at its first place."

	(typing typesOf: aVariable) ifNotNil: [ :types |
			(types isEmpty and: [ (confused includes: aVariable name) not ]) ifTrue: [
					confused add: aVariable name.
					self report: aVariable reason: 'is used with types that exclude each other' ] ]
]
