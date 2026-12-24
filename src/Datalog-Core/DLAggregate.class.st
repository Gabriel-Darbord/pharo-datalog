"
I am one value computed from all the ways to satisfy a body: `count : { sends(m, _) }`, `max n : { size(_, n) }`.

My operator is #count, #sum, #min, #max or #mean. My target is the term it applies to, nil for a count. Without any way to satisfy the body, a count and a sum are 0, and the others have no value, so the rule gives nothing.

	DLAggregate count: { sends @ { m. DLTerm any } }.
	DLAggregate max: n over: { size @ { DLTerm any. n } }
"
Class {
	#name : 'DLAggregate',
	#superclass : 'DLTerm',
	#instVars : [
		'operator',
		'target',
		'body',
		'kind',
		'injected',
		'keys',
		'distinct'
	],
	#category : 'Datalog-Core-Terms',
	#package : 'Datalog-Core',
	#tag : 'Terms'
}

{ #category : 'instance creation' }
DLAggregate class >> count: someLiterals [
	"How many ways there are to satisfy the literals. When they are one atom that has no variable twice, each fact that a `_` can stand for is one more. In a longer body `_` only asks that there is a fact."

	^ self operator: #count target: nil body: someLiterals
]

{ #category : 'instance creation' }
DLAggregate class >> max: aTerm over: someLiterals [

	^ self operator: #max target: aTerm body: someLiterals
]

{ #category : 'instance creation' }
DLAggregate class >> mean: aTerm over: someLiterals [

	^ self operator: #mean target: aTerm body: someLiterals
]

{ #category : 'instance creation' }
DLAggregate class >> min: aTerm over: someLiterals [

	^ self operator: #min target: aTerm body: someLiterals
]

{ #category : 'instance creation' }
DLAggregate class >> operator: aSymbol target: aTermOrNil body: someLiterals [

	^ self new setOperator: aSymbol target: aTermOrNil body: someLiterals
]

{ #category : 'instance creation' }
DLAggregate class >> sum: aTerm over: someLiterals [

	^ self operator: #sum target: aTerm body: someLiterals
]

{ #category : 'visiting' }
DLAggregate >> accept: aVisitor [

	^ aVisitor visitAggregate: self
]

{ #category : 'enumerating' }
DLAggregate >> aggregates [
	"The aggregates directly in my target and my body."

	| found |
	found := OrderedCollection new.
	self children do: [ :child | child outerNodesDo: [ :each | each isAggregate ifTrue: [ found add: each ] ] ].
	^ found
]

{ #category : 'accessing' }
DLAggregate >> body [

	^ body
]

{ #category : 'accessing' }
DLAggregate >> children [

	^ target ifNil: [ body ] ifNotNil: [ { target } , body ]
]

{ #category : 'testing' }
DLAggregate >> countsSolutions [
	"Does the number of solutions change my value? Not for the smallest or the largest one."

	^ self hasWitnesses not
]

{ #category : 'testing' }
DLAggregate >> hasWitnesses [
	"Is my value the one of some way to satisfy my body? Then a variable of the body can be used outside, for the ways that give this value."

	^ operator = #min or: [ operator = #max ]
]

{ #category : 'accessing' }
DLAggregate >> injected [
	"The variables that get their value outside of me. Known once I am lowered."

	^ injected
]

{ #category : 'initialization' }
DLAggregate >> injected: someNames keys: otherNames distinct: aBoolean [

	injected := someNames.
	keys := otherNames.
	distinct := aBoolean
]

{ #category : 'testing' }
DLAggregate >> isAggregate [

	^ true
]

{ #category : 'testing' }
DLAggregate >> isDistinct [
	"Can the plan meet the same solution only once?"

	^ distinct
]

{ #category : 'initialization' }
DLAggregate >> keepOwnNames [
	"A constant took the place of a variable, which is not mine any more."

	| names |
	names := self variableNames asSet.
	injected := injected select: [ :each | names includes: each ].
	keys := keys select: [ :each | names includes: each ]
]

{ #category : 'accessing' }
DLAggregate >> keys [
	"The variables of my body that make two solutions different. Known once I am lowered."

	^ keys
]

{ #category : 'accessing' }
DLAggregate >> kind [

	^ kind
]

{ #category : 'accessing' }
DLAggregate >> kind: aSymbolOrNil [

	kind := aSymbolOrNil
]

{ #category : 'accessing' }
DLAggregate >> operator [

	^ operator
]

{ #category : 'enumerating' }
DLAggregate >> outerNodesDo: aBlock [

	aBlock value: self
]

{ #category : 'typing' }
DLAggregate >> resultKind [
	"The type of my value, or nil when it is the one of my target."

	operator = #count ifTrue: [ ^ #number ].
	^ operator = #mean ifTrue: [ #float ]
]

{ #category : 'initialization' }
DLAggregate >> setOperator: aSymbol target: aTermOrNil body: someLiterals [

	operator := aSymbol.
	target := aTermOrNil.
	body := someLiterals asArray
]

{ #category : 'accessing' }
DLAggregate >> target [

	^ target
]

{ #category : 'accessing' }
DLAggregate >> targetNames [
	"The variables of my target are mine: outside of me, the same names are other variables."

	^ target ifNil: [ #(  ) ] ifNotNil: [ target variableNames ]
]

{ #category : 'typing' }
DLAggregate >> typedAs: aKind [

	kind := aKind
]

{ #category : 'copying' }
DLAggregate >> withChildren: someNodes [

	| new |
	new := target
		       ifNil: [ self copy setOperator: operator target: nil body: someNodes ]
		       ifNotNil: [ self copy setOperator: operator target: someNodes first body: someNodes allButFirst ].
	^ injected ifNil: [ new ] ifNotNil: [ new keepOwnNames ]
]

{ #category : 'printing' }
DLAggregate >> writeOn: aStream [

	aStream nextPutAll: operator.
	target ifNotNil: [
			aStream space.
			target writeOn: aStream ].
	aStream nextPutAll: ' : { '.
	self writeAll: body on: aStream.
	aStream nextPutAll: ' }'
]
