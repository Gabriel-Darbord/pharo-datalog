"
I find the types in a clause, as Soufflé does. Each term begins with all types. Each place where it is used leaves fewer of them, until nothing changes. A term that is left with none is an error.

What I learn goes in the clause: 1 becomes 1.0 where a float is needed, and a sum of unsigned numbers wraps around as such. This can say more about the types, so I begin again until I learn nothing new.

I look only at the clauses whose columns all have a type.
"
Class {
	#name : 'DLTyping',
	#superclass : 'Object',
	#instVars : [
		'program',
		'clause',
		'known',
		'problems',
		'constraints'
	],
	#category : 'Datalog-Core-Types',
	#package : 'Datalog-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
DLTyping class >> constrain: aClause in: aProgram [
	"Only the types that the places of the terms leave, without what they teach."

	^ (self new setProgram: aProgram clause: aClause)
		  constrain;
		  yourself
]

{ #category : 'instance creation' }
DLTyping class >> of: aClause in: aProgram [

	^ (self new setProgram: aProgram clause: aClause)
		  infer;
		  yourself
]

{ #category : 'accessing' }
DLTyping >> argumentsOf: anAtom do: aBlock [
	"Give each argument with the type of its column. A type that nothing declares is left out: another check says so."

	(self columnsOf: anAtom) withIndexDo: [ :column :index |
		(self typeNamed: column typeName) ifNotNil: [ :type | aBlock value: (anAtom arguments at: index) value: type ] ]
]

{ #category : 'accessing' }
DLTyping >> clause [
	"The clause, with what I found in it."

	^ clause
]

{ #category : 'accessing' }
DLTyping >> columnsOf: anAtom [
	"None when the atom is wrong: another check says so."

	| relation |
	relation := program relationNamed: anAtom relationName ifAbsent: [ ^ #(  ) ].
	^ relation arity = anAtom arity
		  ifTrue: [ relation columns ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'computing' }
DLTyping >> constrain [

	constraints := DLTypeConstraints on: self.
	constraints solve: clause
]

{ #category : 'accessing' }
DLTyping >> holds: aValue as: aKind [
	"Is the value small enough for the word size of the program?"

	^ (program arithmeticFor: aKind) holds: aValue
]

{ #category : 'computing' }
DLTyping >> infer [

	| before |
	self isTyped ifFalse: [ ^ self ].
	[
		before := known copy.
		self constrain.
		self send: (DLTypeLearner on: self).
		before = known ] whileFalse.
	self send: (DLTypeChecker on: self).
	problems ifEmpty: [ self write ]
]

{ #category : 'accessing' }
DLTyping >> is: aNode ofKind: aKind [
	"Is it sure?"

	^ (self typesOf: aNode)
		  ifNil: [ false ]
		  ifNotNil: [ :types | types isNotEmpty and: [ types allSatisfy: [ :each | each kind = aKind ] ] ]
]

{ #category : 'testing' }
DLTyping >> isAboutAnyObject: anAtom [

	| relation |
	relation := program relationNamed: anAtom relationName ifAbsent: [ ^ false ].
	^ relation needsTypes and: [ (self columnsOf: anAtom) anySatisfy: [ :each | each hasType not ] ]
]

{ #category : 'testing' }
DLTyping >> isTyped [
	"Does every column that the clause uses have a type?"

	clause nodesDo: [ :each | (each isAtom and: [ self isAboutAnyObject: each ]) ifTrue: [ ^ false ] ].
	^ true
]

{ #category : 'accessing' }
DLTyping >> kindsOf: aNode [
	"Those that are still possible."

	(self signatureOf: aNode) ifNotNil: [ :signature | ^ { signature result } ].
	^ (self typesOf: aNode)
		  ifNil: [ DLTypes primitives collect: [ :each | each asSymbol ] ]
		  ifNotNil: [ :types | types collect: [ :each | each kind ] ]
]

{ #category : 'knowledge' }
DLTyping >> kindsOfConstant: aConstant [

	^ known at: aConstant ifPresent: [ :kind | { kind } ] ifAbsent: [ aConstant possibleKinds ]
]

{ #category : 'knowledge' }
DLTyping >> knownOf: aNode [
	"The type of a constant or of an aggregate, the version of an operation, or nil."

	^ known at: aNode ifAbsent: [ nil ]
]

{ #category : 'knowledge' }
DLTyping >> learn: aNode is: anObjectOrNil [

	anObjectOrNil ifNil: [ known removeKey: aNode ifAbsent: [ ] ] ifNotNil: [ known at: aNode put: anObjectOrNil ]
]

{ #category : 'accessing' }
DLTyping >> numericRoots [

	^ program types numericRoots
]

{ #category : 'accessing' }
DLTyping >> onlyTypeOf: aNode [
	"The type that is left when all others are out, or nil."

	^ (self typesOf: aNode) ifNotNil: [ :types | types size = 1 ifTrue: [ types anyOne ] ]
]

{ #category : 'accessing' }
DLTyping >> problems [

	^ problems
]

{ #category : 'reporting' }
DLTyping >> report: aString at: aNode [

	problems add: (DLProblem kind: #type text: aString node: (aNode place ifNil: [ clause ] ifNotNil: [ aNode ]))
]

{ #category : 'accessing' }
DLTyping >> rootOf: aKind [

	^ program types rootOf: aKind
]

{ #category : 'private' }
DLTyping >> send: aVisitor [

	clause nodesDo: [ :each | each accept: aVisitor ]
]

{ #category : 'initialization' }
DLTyping >> setProgram: aProgram clause: aClause [
	"A copy: a rule can have several clauses, and a term another type in each of them."

	program := aProgram.
	clause := aClause transform: [ :each | each copy ].
	known := Dictionary new.
	problems := OrderedCollection new
]

{ #category : 'knowledge' }
DLTyping >> signatureOf: aNode [

	^ aNode isCall ifTrue: [ self knownOf: aNode ]
]

{ #category : 'accessing' }
DLTyping >> typeNamed: aString [

	^ program types typeNamed: aString
]

{ #category : 'accessing' }
DLTyping >> typeWithBranch: aString [

	^ program types typeWithBranch: aString
]

{ #category : 'accessing' }
DLTyping >> typesOf: aNode [

	^ constraints typesOf: aNode
]

{ #category : 'computing' }
DLTyping >> write [
	"Tell the nodes what was found."

	known keysAndValuesDo: [ :node :found | node typedAs: found ]
]
