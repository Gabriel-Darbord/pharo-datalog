"
I hold the types that are left for each term of a clause, and what each node of the clause demands of them.

`nil` stands for all types.
"
Class {
	#name : 'DLTypeConstraints',
	#superclass : 'DLNodeVisitor',
	#instVars : [
		'typing',
		'sets',
		'constraints',
		'isChanged',
		'sinks'
	],
	#category : 'Datalog-Core-Types',
	#package : 'Datalog-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
DLTypeConstraints class >> on: aTyping [

	^ self new setTyping: aTyping
]

{ #category : 'demanding' }
DLTypeConstraints >> bound: aNode by: aType [

	constraints add: [
		self set: aNode to: ((self typesOf: aNode) ifNil: [ Set with: aType ] ifNotNil: [ :types | self common: types with: { aType } ]) ]
]

{ #category : 'private' }
DLTypeConstraints >> bound: aNode byField: anIndex of: aRecordTerm [
	"The record says nothing before it has a type itself. Then only those with enough fields are left."

	constraints add: [
			(self typesOf: aRecordTerm) ifNotNil: [ :types |
					| fitting found |
					fitting := types select: [ :each | each isRecord and: [ each fields size >= anIndex ] ].
					self set: aRecordTerm to: fitting.
					found := fitting collect: [ :each | each typeAt: anIndex of: nil ].
					(found includes: nil) ifFalse: [
						self set: aNode to: ((self typesOf: aNode) ifNil: [ found ] ifNotNil: [ :former | self common: former with: found ]) ] ] ]
]

{ #category : 'demanding' }
DLTypeConstraints >> bound: aNode byNode: anotherNode [

	constraints add: [
			(self typesOf: anotherNode) ifNotNil: [ :upper |
				self set: aNode to: ((self typesOf: aNode) ifNil: [ upper ] ifNotNil: [ :types | self common: types with: upper ]) ] ]
]

{ #category : 'testing' }
DLTypeConstraints >> can: aCall be: aSignature [

	aSignature takesAnything ifFalse: [
		aCall arguments withIndexDo: [ :each :index | (self can: each beOfKind: (aSignature argumentAt: index)) ifFalse: [ ^ false ] ] ].
	^ self can: aCall beOfKind: aSignature result
]

{ #category : 'testing' }
DLTypeConstraints >> can: aNode beOfKind: aKind [

	| types |
	types := self typesOf: aNode.
	^ types isNil or: [ types anySatisfy: [ :each | each kind = aKind ] ]
]

{ #category : 'demanding' }
DLTypeConstraints >> chooseVersionOf: aCall [
	"Leave out the versions that cannot be. When there is only one left, it says the types."

	| candidates isWidened |
	candidates := aCall functor signaturesFor: aCall arguments size.
	isWidened := aCall isOperator.
	constraints add: [
			candidates := candidates select: [ :each | self can: aCall be: each ].
			candidates ifEmpty: [ self set: aCall to: Set new ].
			candidates size = 1 ifTrue: [
					| signature result |
					signature := candidates first.
					result := typing rootOf: signature result.
					signature takesAnything ifFalse: [
							aCall arguments withIndexDo: [ :each :index |
								self set: each to: (self typesOf: each under: (typing rootOf: (signature argumentAt: index))) ] ].
					self set: aCall to: (isWidened
							 ifTrue: [ self typesOf: aCall under: result ]
							 ifFalse: [ Set with: result ]).
					isWidened := true ] ]
]

{ #category : 'private' }
DLTypeConstraints >> common: someTypes with: otherTypes [

	| common |
	common := Set new.
	someTypes do: [ :each | otherTypes do: [ :other | common addAll: (each largestCommonWith: other) ] ].
	^ common
]

{ #category : 'initialization' }
DLTypeConstraints >> initialize [

	super initialize.
	sets := Dictionary new.
	constraints := OrderedCollection new.
	sinks := OrderedCollection new
]

{ #category : 'demanding' }
DLTypeConstraints >> keep: aNode underAny: someTypes [

	constraints add: [
		self set: aNode to: ((self typesOf: aNode) ifNil: [ someTypes asSet ] ifNotNil: [ self typesOf: aNode underAny: someTypes ]) ]
]

{ #category : 'demanding' }
DLTypeConstraints >> keepRootsOf: aNode and: anotherNode [
	"The types of both must have the same root. Like Souffle, I refuse a union here: the type to choose is not clear."

	constraints add: [
			| roots others common |
			roots := self rootsOf: aNode.
			others := self rootsOf: anotherNode.
			common := (roots ifNil: [ others ]) ifNotNil: [ :found | found intersection: (others ifNil: [ found ]) ].
			common ifNotNil: [
					self set: aNode to: (roots ifNil: [ common ] ifNotNil: [ self typesOf: aNode underAny: common ]).
					self set: anotherNode to: (others ifNil: [ common ] ifNotNil: [ self typesOf: anotherNode underAny: common ]) ] ]
]

{ #category : 'private' }
DLTypeConstraints >> rootsOf: aNode [

	^ (self typesOf: aNode) ifNotNil: [ :types |
		  types reject: [ :each | each isUnion or: [ each isPrimitive not ] ] thenCollect: [ :each | each root ] ]
]

{ #category : 'private' }
DLTypeConstraints >> set: aNode to: someTypes [

	(self typesOf: aNode) = someTypes ifTrue: [ ^ self ].
	sets at: aNode typeKey put: someTypes.
	isChanged := true
]

{ #category : 'initialization' }
DLTypeConstraints >> setTyping: aTyping [

	typing := aTyping
]

{ #category : 'solving' }
DLTypeConstraints >> solve: aClause [

	sinks add: aClause head.
	aClause nodesDo: [ :each | each accept: self ].
	[
		isChanged := false.
		constraints do: [ :each | each value ].
		isChanged ] whileTrue
]

{ #category : 'accessing' }
DLTypeConstraints >> typesOf: aNode [
	"The types that are left, or nil for all."

	^ sets at: aNode typeKey ifAbsent: [ nil ]
]

{ #category : 'private' }
DLTypeConstraints >> typesOf: aNode under: aType [

	^ (self typesOf: aNode) ifNotNil: [ :types | types select: [ :each | each isSubtypeOf: aType ] ]
]

{ #category : 'private' }
DLTypeConstraints >> typesOf: aNode underAny: someTypes [

	^ (self typesOf: aNode) select: [ :each | someTypes anySatisfy: [ :type | each isSubtypeOf: type ] ]
]

{ #category : 'visiting' }
DLTypeConstraints >> visitAggregate: anAggregate [

	anAggregate resultKind
		ifNil: [ self keep: anAggregate underAny: typing numericRoots ]
		ifNotNil: [ :kind | self bound: anAggregate by: (typing rootOf: kind) ].
	anAggregate target ifNotNil: [ :target |
			self bound: target byNode: anAggregate.
			self bound: anAggregate byNode: target ]
]

{ #category : 'visiting' }
DLTypeConstraints >> visitAtom: anAtom [
	"A body gives types to its variables. A head and a negation only ask for values of the right root here: the checks come after. For a sum type they say nothing."

	| isSink |
	isSink := sinks includes: anAtom.
	typing argumentsOf: anAtom do: [ :argument :type |
			(isSink and: [ type isSum ]) ifFalse: [
					self bound: argument by: (isSink
							 ifTrue: [ type root ]
							 ifFalse: [ type ]) ] ]
]

{ #category : 'visiting' }
DLTypeConstraints >> visitBranch: aBranchTerm [
	"The name says the type."

	| type |
	type := typing typeWithBranch: aBranchTerm tag.
	type ifNil: [ ^ self ].
	self bound: aBranchTerm by: type.
	(type fieldsOf: aBranchTerm tag) size = aBranchTerm arguments size ifFalse: [ ^ self ].
	aBranchTerm arguments withIndexDo: [ :each :index |
		(type typeAt: index of: aBranchTerm tag) ifNotNil: [ :found | self bound: each by: found ] ]
]

{ #category : 'visiting' }
DLTypeConstraints >> visitCall: aCall [

	| signature |
	aCall functor isTyped ifFalse: [ ^ self ].
	signature := typing signatureOf: aCall.
	signature ifNil: [ self chooseVersionOf: aCall ].
	aCall isOperator ifTrue: [ ^ aCall arguments do: [ :each | self keepRootsOf: each and: aCall ] ].
	signature ifNil: [ ^ self ].
	self bound: aCall by: (typing rootOf: signature result).
	signature takesAnything ifTrue: [ ^ self ].
	aCall arguments withIndexDo: [ :each :index | self bound: each by: (typing rootOf: (signature argumentAt: index)) ]
]

{ #category : 'visiting' }
DLTypeConstraints >> visitCast: aCast [

	(typing typeNamed: aCast typeName) ifNotNil: [ :type |
			self bound: aCast by: type.
			aCast term isConstant ifTrue: [ self bound: aCast term by: type ] ]
]

{ #category : 'visiting' }
DLTypeConstraints >> visitComparison: aComparison [

	self bound: aComparison left byNode: aComparison right.
	self bound: aComparison right byNode: aComparison left
]

{ #category : 'visiting' }
DLTypeConstraints >> visitConstant: aConstant [

	self keep: aConstant underAny: ((typing kindsOfConstant: aConstant) collect: [ :each | typing rootOf: each ])
]

{ #category : 'visiting' }
DLTypeConstraints >> visitCounter: aCounter [

	self bound: aCounter by: (typing rootOf: #number)
]

{ #category : 'visiting' }
DLTypeConstraints >> visitIteration: anIteration [

	self bound: anIteration by: (typing rootOf: #unsigned)
]

{ #category : 'visiting' }
DLTypeConstraints >> visitNegation: aNegation [

	sinks add: aNegation atom
]

{ #category : 'visiting' }
DLTypeConstraints >> visitRecord: aRecordTerm [

	aRecordTerm arguments withIndexDo: [ :each :index | self bound: each byField: index of: aRecordTerm ]
]
