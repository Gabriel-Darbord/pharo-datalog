"
I put the relations in an order where each one comes after those it uses. Relations that use each other are in the same component. It is the algorithm of Tarjan for strongly connected components.
"
Class {
	#name : 'DLLayers',
	#superclass : 'Object',
	#instVars : [
		'program',
		'clauses',
		'clausesOf',
		'groups',
		'numbers',
		'lowest',
		'stack',
		'deltas'
	],
	#category : 'Datalog-Core-Analysis',
	#package : 'Datalog-Core',
	#tag : 'Analysis'
}

{ #category : 'instance creation' }
DLLayers class >> of: someClauses in: aProgram [

	^ self new setProgram: aProgram clauses: someClauses
]

{ #category : 'accessing' }
DLLayers >> clauses [

	^ clauses
]

{ #category : 'private' }
DLLayers >> clausesOf: aName add: someClauses [

	(clausesOf at: aName ifAbsentPut: [ OrderedCollection new ]) addAll: someClauses
]

{ #category : 'accessing' }
DLLayers >> components [

	^ groups collect: [ :group |
			  DLComponent
				  of: (group collect: [ :each | program relationNamed: each ])
				  clauses: (group flatCollect: [ :each | clausesOf at: each ])
				  in: program ]
]

{ #category : 'private' }
DLLayers >> groupOf: aClause [

	^ groups detect: [ :each | each includes: aClause head relationName ]
]

{ #category : 'accessing' }
DLLayers >> groups [
	"Collections of names of relations. Each comes after those it uses."

	^ groups
]

{ #category : 'testing' }
DLLayers >> isRecursive: aClause [
	"Does the body need what the head gives, near or far?"

	| group |
	group := self groupOf: aClause.
	aClause parts do: [ :part |
		part nodesDo: [ :each | (each isAtom and: [ group includes: each relationName ]) ifTrue: [ ^ true ] ] ].
	^ false
]

{ #category : 'computing' }
DLLayers >> lower: aName to: aNumber [

	lowest at: aName put: ((lowest at: aName) min: aNumber)
]

{ #category : 'accessing' }
DLLayers >> namesUsedBy: aName [
	"The derived relations that the clauses of the name read. A relation and the one that tells its rounds are computed together."

	| names |
	names := OrderedCollection withAll: (deltas at: aName ifAbsent: [ #(  ) ]).
	(clausesOf at: aName) do: [ :clause |
			clause parts do: [ :literal |
					literal nodesDo: [ :each |
						(each isAtom and: [ clausesOf includesKey: each relationName ]) ifTrue: [ names addIfNotPresent: each relationName ] ] ] ].
	^ names
]

{ #category : 'testing' }
DLLayers >> recursiveAtomsOf: aClause [
	"Those of the body whose relation needs what the head gives."

	| group |
	group := self groupOf: aClause.
	^ aClause conditions select: [ :each | each isAtom and: [ group includes: each relationName ] ]
]

{ #category : 'initialization' }
DLLayers >> setProgram: aProgram clauses: someClauses [

	program := aProgram.
	clauses := someClauses.
	clausesOf := OrderedDictionary new.
	deltas := Dictionary new.
	clauses do: [ :each | self clausesOf: each head relationName add: { each } ].
	program relations do: [ :each | self takeRelation: each ].
	groups := OrderedCollection new.
	numbers := Dictionary new.
	lowest := Dictionary new.
	stack := OrderedCollection new.
	clausesOf keysDo: [ :each | numbers at: each ifAbsent: [ self visit: each ] ]
]

{ #category : 'private' }
DLLayers >> takeRelation: aRelation [
	"Some relations are computed even when no rule gives them facts."

	aRelation hasChoice ifTrue: [ self clausesOf: aRelation name add: #(  ) ].
	aRelation isDelta ifFalse: [ ^ self ].
	{
		aRelation name.
		aRelation sourceName } do: [ :each | self clausesOf: each add: #(  ) ].
	(deltas at: aRelation name ifAbsentPut: [ OrderedCollection new ]) add: aRelation sourceName.
	(deltas at: aRelation sourceName ifAbsentPut: [ OrderedCollection new ]) add: aRelation name
]

{ #category : 'accessing' }
DLLayers >> violationsDo: aBlock [
	"Give each clause that needs the whole of a relation that needs the clause itself, with the atom: it is denied, or in an aggregate."

	groups do: [ :group |
			group do: [ :name |
					(clausesOf at: name) do: [ :clause |
							clause parts do: [ :literal |
									literal nodesDo: [ :node |
											(node isNegation or: [ node isAggregate ]) ifTrue: [
												node nodesDo: [ :each |
													(each isAtom and: [ group includes: each relationName ]) ifTrue: [ aBlock value: clause value: each ] ] ] ] ] ] ] ]
]

{ #category : 'computing' }
DLLayers >> visit: aName [
	"The lowest number that can be reached from the name tells whether it closes a group: Tarjan's algorithm."

	| group |
	numbers at: aName put: numbers size.
	lowest at: aName put: (numbers at: aName).
	stack addLast: aName.
	(self namesUsedBy: aName) do: [ :each |
			(numbers includesKey: each)
				ifFalse: [
						self visit: each.
						self lower: aName to: (lowest at: each) ]
				ifTrue: [ (stack includes: each) ifTrue: [ self lower: aName to: (numbers at: each) ] ] ].
	(lowest at: aName) = (numbers at: aName) ifFalse: [ ^ self ].
	group := OrderedCollection new.
	[ (group addFirst: stack removeLast) = aName ] whileFalse.
	groups add: group
]
