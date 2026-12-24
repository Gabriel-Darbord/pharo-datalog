"
I rewrite a clause into the few forms that the planner knows.

- The arguments of an atom are variables, constants and `_`. Anything else becomes a new variable and an equality: `p(x + 1)` is `p(%1), %1 = x + 1`.
- An aggregate, a range and a counter are always alone on the right of an equality.
- The variables of an aggregate get names of their own, unless the rest of the rule gives them their value.
- With `min` and `max`, a variable of the body that is used outside is a witness: it stands for the solutions that have the value found. The body is copied into the rule, with the value in the place of the target.
"
Class {
	#name : 'DLLowering',
	#superclass : 'Object',
	#instVars : [
		'program',
		'clause',
		'count'
	],
	#category : 'Datalog-Core-Planning',
	#package : 'Datalog-Core',
	#tag : 'Planning'
}

{ #category : 'lowering' }
DLLowering class >> lower: aClause in: aProgram [

	^ (self new setProgram: aProgram clause: aClause) result
]

{ #category : 'lowering' }
DLLowering >> flatBodyOf: anAggregate [

	^ (DLLiteral from: anAggregate body) ways first
]

{ #category : 'lowering' }
DLLowering >> flatten: aLiteral into: aCollection [
	"An equality keeps on its right what must be alone. `true` says nothing, and `false` is `0 = 1`."

	| simple |
	aLiteral isTruth ifTrue: [ ^ aLiteral value ifFalse: [ aCollection add: ((DLConstant value: 0) is: 1) ] ].
	aLiteral isEquality ifFalse: [ ^ aCollection add: (self simplify: aLiteral into: aCollection) ].
	simple := aLiteral withChildren: (aLiteral children collect: [ :each |
				           each isUnnamed
					           ifTrue: [ self newVariable ]
					           ifFalse: [ each ] ]).
	(simple left isComputedAlone and: [ simple right isVariable ]) ifTrue: [ simple := simple right is: simple left ].
	(simple left isVariable and: [ simple right isComputedAlone ]) ifFalse: [
		^ aCollection add: (self simplify: simple into: aCollection) ].
	aCollection add: (simple left is: (self simplifyChildrenOf: simple right into: aCollection))
]

{ #category : 'aggregates' }
DLLowering >> hiddenWitnessesOf: aClause [
	"A `min` inside another aggregate can have a witness too, which is used outside of both. Answer an equality with each such `min`, for the body of the rule: it gives the witness as one that was there from the start."

	| known used hidden |
	known := self namesIn: aClause literals known: #(  ) excluded: nil.
	used := aClause outerVariableNames reject: [ :each | known includes: each ].
	used ifEmpty: [ ^ #(  ) ].
	hidden := OrderedCollection new.
	aClause aggregates do: [ :outer |
			outer nodesDo: [ :each |
					(each ~~ outer and: [ each isAggregate and: [ each hasWitnesses ] ]) ifTrue: [
							((self namesIn: (self flatBodyOf: each) known: known excluded: nil) anySatisfy: [ :name | used includes: name ]) ifTrue: [
								hidden add: (self newVariable is: each) ] ] ] ].
	^ hidden
]

{ #category : 'lowering' }
DLLowering >> lower: someLiterals known: someNames used: otherNames [
	"The known names have a value before these literals. The used names are those that occur outside of the aggregates."

	| flat result |
	flat := OrderedCollection new.
	someLiterals do: [ :each | self flatten: each into: flat ].
	result := OrderedCollection new.
	flat do: [ :each |
			(each isEquality and: [ each right isAggregate ])
				ifTrue: [
						self
							lowerAggregateOf: each
							in: flat
							known: someNames
							used: otherNames
							into: result ]
				ifFalse: [ result add: each ] ].
	^ result
]

{ #category : 'aggregates' }
DLLowering >> lowerAggregateOf: anEquality in: someLiterals known: someNames used: otherNames into: result [

	| aggregate outside own locals settled witnesses body copies names |
	aggregate := anEquality right.
	outside := self namesIn: someLiterals known: someNames excluded: aggregate.
	own := aggregate targetNames.
	locals := aggregate variableNames select: [ :each | (own includes: each) or: [ (outside includes: each) not ] ].
	names := self new: locals.
	result add: (anEquality left is: (self
				  lowerInside: (self rename: aggregate names: names)
				  injected: (aggregate variableNames reject: [ :each | locals includes: each ]))).
	aggregate hasWitnesses ifFalse: [ ^ self ].
	settled := self namesIn: someLiterals known: { anEquality left name } , someNames excluded: aggregate.
	witnesses := locals select: [ :each | (otherNames includes: each) and: [ (settled includes: each) not ] ].
	witnesses ifEmpty: [ ^ self ].
	names := self new: (locals reject: [ :each | witnesses includes: each ]).
	body := self flatBodyOf: aggregate.
	copies := (body collect: [ :each | self rename: each names: names ]) asOrderedCollection.
	copies add: ((self rename: aggregate target names: names) is: anEquality left).
	result addAll: (self lower: copies known: settled used: otherNames)
]

{ #category : 'lowering' }
DLLowering >> lowerInside: anAggregate injected: someNames [

	| body target used lowered keys |
	body := (self flatBodyOf: anAggregate) asOrderedCollection.
	target := anAggregate target.
	(target isNil or: [ target isVariable or: [ target isConstant ] ]) ifFalse: [
			target := self newVariable.
			body add: (target is: anAggregate target) ].
	(self tellsRowsApart: anAggregate body: body) ifTrue: [ body := body collect: [ :each | self nameEverythingIn: each ] ].
	used := (body flatCollect: [ :each | each outerVariableNames ]) asSet.
	lowered := self lower: body known: someNames used: used.
	keys := (lowered flatCollect: [ :each | each outerVariableNames ]) asSet copyWithoutAll: someNames.
	^ (anAggregate copy setOperator: anAggregate operator target: target body: lowered)
		  injected: someNames
		  keys: keys asArray
		  distinct:
			  (lowered noneSatisfy: [ :each | each isAtom and: [ each arguments anySatisfy: [ :argument | argument isUnnamed ] ] ]);
		  yourself
]

{ #category : 'lowering' }
DLLowering >> name: aTerm into: aCollection [

	| variable |
	variable := self newVariable.
	aCollection add: (variable is: aTerm).
	^ variable
]

{ #category : 'lowering' }
DLLowering >> nameEverythingIn: aLiteral [

	aLiteral isAtom ifFalse: [ ^ aLiteral ].
	^ aLiteral withChildren: (aLiteral arguments collect: [ :each |
				   each isUnnamed
					   ifTrue: [ self newVariable ]
					   ifFalse: [ each ] ])
]

{ #category : 'private' }
DLLowering >> namesIn: someLiterals known: someNames excluded: anAggregateOrNil [
	"The variables that have a value without the aggregate."

	^ (DLGrounding
		   in: program
		   literals: someLiterals
		   known: someNames
		   excluded: anAggregateOrNil) names asArray
]

{ #category : 'lowering' }
DLLowering >> new: someNames [
	"Answer a new variable for each name."

	^ (someNames collect: [ :each | each -> (self newVariableLike: each) ]) asDictionary
]

{ #category : 'lowering' }
DLLowering >> newVariable [

	^ self newVariableLike: ''
]

{ #category : 'lowering' }
DLLowering >> newVariableLike: aName [
	"No name of a rule has a `%`. The former name before it is for the readers of a plan."

	count := count + 1.
	^ DLVariable named: ((aName copyUpTo: $%) , '%' , count printString) asSymbol
]

{ #category : 'lowering' }
DLLowering >> rename: aNode names: aDictionary [

	^ aNode transform: [ :each |
			  each isVariable
				  ifTrue: [ aDictionary at: each name ifAbsent: [ each ] ]
				  ifFalse: [ each ] ]
]

{ #category : 'accessing' }
DLLowering >> result [
	"Answer the clause in the few forms."

	| plain extra head |
	plain := clause transform: [ :each | each withoutCast ].
	extra := OrderedCollection new.
	head := self simplify: plain head into: extra.
	^ DLClause
		  rule: clause rule
		  head: head
		  literals: (self lower: plain literals , extra , (self hiddenWitnessesOf: plain) known: #(  ) used: plain outerVariableNames)
]

{ #category : 'initialization' }
DLLowering >> setProgram: aProgram clause: aClause [

	program := aProgram.
	clause := aClause.
	count := 0
]

{ #category : 'lowering' }
DLLowering >> simplify: aNode into: aCollection [
	"Answer the node with new variables in the place of what must be alone, or is no argument for an atom. The collection takes the equalities that give the variables their values."

	| simple |
	simple := self simplifyChildrenOf: aNode into: aCollection.
	simple isAtom ifTrue: [ ^ self simplifyArgumentsOf: simple into: aCollection ].
	^ simple isComputedAlone
		  ifTrue: [ self name: simple into: aCollection ]
		  ifFalse: [ simple ]
]

{ #category : 'private' }
DLLowering >> simplifyArgumentsOf: aNode into: aCollection [
	"An atom and a record have only variables, constants and `_`."

	^ aNode withChildren: (aNode arguments collect: [ :each |
				   each isSimple
					   ifTrue: [ each ]
					   ifFalse: [ self name: each into: aCollection ] ])
]

{ #category : 'lowering' }
DLLowering >> simplifyChildrenOf: aNode into: aCollection [
	"What is inside an aggregate has its own turn. A record is taken apart value by value, so each of its arguments is a variable, a constant or `_`."

	| simple |
	(aNode isAggregate or: [ aNode children isEmpty ]) ifTrue: [ ^ aNode ].
	simple := aNode withChildren: (aNode children collect: [ :each | self simplify: each into: aCollection ]).
	^ simple isRecord
		  ifTrue: [ (self simplifyArgumentsOf: simple into: aCollection) asConstantIn: program ]
		  ifFalse: [ simple ]
]

{ #category : 'lowering' }
DLLowering >> tellsRowsApart: anAggregate body: someLiterals [
	"Does a fact that differs only by the value of a `_` count as another solution? Souffle does so only when the body is one simple atom, and so do I."

	| atoms names |
	atoms := someLiterals select: [ :each | each isAtom ].
	atoms size = 1 ifFalse: [ ^ false ].
	someLiterals do: [ :each | each nodesDo: [ :node | (node isAggregate or: [ node isGenerator ]) ifTrue: [ ^ false ] ] ].
	names := atoms first arguments select: [ :each | each isVariable ].
	^ names asSet size = names size
]
