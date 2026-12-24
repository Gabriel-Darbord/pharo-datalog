"
I choose the order of the literals of a clause, and make the steps that evaluate it.

I am greedy. A check goes as soon as its variables have values. Then comes the literal that should give the fewest solutions, as the sizes of the relations and the different values of their columns tell. When I am told which literal goes first, I obey: it is a change, or what the former round found.
"
Class {
	#name : 'DLPlanner',
	#superclass : 'Object',
	#instVars : [
		'program',
		'scope',
		'literals',
		'views',
		'needed',
		'counted'
	],
	#category : 'Datalog-Core-Planning',
	#package : 'Datalog-Core',
	#tag : 'Planning'
}

{ #category : 'accessing' }
DLPlanner class >> namesUsedBy: aLiteral [
	"The variables that have a value when the literal has its turn, or get one from it."

	^ (aLiteral isEquality and: [ aLiteral right isAggregate ])
		  ifTrue: [ aLiteral outerVariableNames , aLiteral right injected ]
		  ifFalse: [ aLiteral outerVariableNames ]
]

{ #category : 'instance creation' }
DLPlanner class >> on: aProgram [

	^ self new setProgram: aProgram scope: (DLScope on: aProgram)
]

{ #category : 'steps' }
DLPlanner >> accumulatorFor: anAggregate [

	| kind |
	kind := anAggregate kind.
	^ anAggregate operator caseOf: {
			  ([ #count ] -> [ DLCounting new ]).
			  ([ #mean ] -> [ DLAveraging new ]).
			  ([ #sum ] -> [
				   DLSumming new
					   arithmetic: (scope arithmeticFor: kind) zero: (kind = #float
							    ifTrue: [ 0.0 ]
							    ifFalse: [ 0 ]);
					   yourself ]).
			  ([ #min ] -> [
				   DLChoosing new
					   selector: #<;
					   yourself ]).
			  ([ #max ] -> [
				   DLChoosing new
					   selector: #>;
					   yourself ]) }
]

{ #category : 'steps' }
DLPlanner >> assign: aTerm to: aVariable [

	^ DLAssign new
		  register: (scope registerOf: aVariable name) expression: (aTerm expressionIn: scope);
		  yourself
]

{ #category : 'ordering' }
DLPlanner >> costOf: aLiteral bound: aSet [
	"About how many solutions the literal gives for each one so far, or nil when it is not its turn yet."

	aLiteral isAtom ifTrue: [ ^ self costOfAtom: aLiteral bound: aSet ].
	aLiteral isEquality ifTrue: [ ^ self costOfEquality: aLiteral bound: aSet ].
	(self isAll: aLiteral outerVariableNames in: aSet) ifFalse: [ ^ nil ].
	^ aLiteral isNegation
		  ifTrue: [ 0.2 ]
		  ifFalse: [ 0 ]
]

{ #category : 'ordering' }
DLPlanner >> costOfAtom: anAtom bound: aSet [

	| relation known |
	relation := program relationNamed: anAtom relationName.
	known := (1 to: anAtom arity) select: [ :each | self is: (anAtom arguments at: each) knownIn: aSet ].
	(relation isReadyWith: known) ifFalse: [ ^ nil ].
	^ known size = anAtom arity
		  ifTrue: [ 0.5 ]
		  ifFalse: [ relation matchesFor: known ]
]

{ #category : 'ordering' }
DLPlanner >> costOfEquality: anEquality bound: aSet [

	| left right |
	left := anEquality left.
	right := anEquality right.
	right isRecord ifTrue: [ ^ self costOfRecord: right in: left bound: aSet ].
	right isCounter ifTrue: [ ^ Float infinity ].
	right isAggregate ifTrue: [ ^ (self isAll: right injected in: aSet) ifTrue: [ 1.5 ] ].
	right isGenerator ifTrue: [
			(self isAll: right variableNames in: aSet) ifFalse: [ ^ nil ].
			^ (self is: left knownIn: aSet)
				  ifTrue: [ 0.3 ]
				  ifFalse: [ 10 ] ].
	(self isAll: right variableNames in: aSet) ifTrue: [
			(self isAll: left variableNames in: aSet) ifTrue: [ ^ 0 ].
			^ left isVariable ifTrue: [ 0.1 ] ].
	^ (right isVariable and: [ self isAll: left variableNames in: aSet ]) ifTrue: [ 0.1 ]
]

{ #category : 'private' }
DLPlanner >> costOfRecord: aRecordTerm in: aVariable bound: aSet [
	"A known record is taken apart. One with all its values known is made."

	(self is: aVariable knownIn: aSet) ifTrue: [ ^ 0 ].
	^ (aRecordTerm arguments allSatisfy: [ :each | self is: each knownIn: aSet ]) ifTrue: [ 0.1 ]
]

{ #category : 'steps' }
DLPlanner >> expressionsFor: someTerms [

	^ someTerms collect: [ :each | each expressionIn: scope ] as: Array
]

{ #category : 'testing' }
DLPlanner >> is: aTerm knownIn: aSet [

	^ aTerm isConstant or: [ aTerm isVariable and: [ aSet includes: aTerm name ] ]
]

{ #category : 'testing' }
DLPlanner >> isAll: someNames in: aSet [

	^ someNames allSatisfy: [ :each | aSet includes: each ]
]

{ #category : 'planning' }
DLPlanner >> namesIn: someIndexes from: anIndex [
	"The names that the literals use from this one on, and at the end."

	| names |
	names := Set withAll: needed.
	anIndex to: someIndexes size do: [ :each | names addAll: (self class namesUsedBy: (literals at: (someIndexes at: each))) ].
	^ names
]

{ #category : 'ordering' }
DLPlanner >> nextOf: someIndexes bound: aSet [

	| best least |
	least := nil.
	someIndexes do: [ :each |
			(self costOf: (literals at: each) bound: aSet) ifNotNil: [ :cost |
					(least isNil or: [ cost < least ]) ifTrue: [
							best := each.
							least := cost ] ] ].
	^ best ifNil: [
			  DLError signal:
				  'No order gives a value to every variable of '
				  , (', ' join: (someIndexes collect: [ :each | (literals at: each) printString ])) ]
]

{ #category : 'ordering' }
DLPlanner >> orderFrom: anIndexOrNil bound: someNames [

	| remaining order bound |
	remaining := (1 to: literals size) asOrderedCollection.
	order := OrderedCollection new.
	bound := Set withAll: someNames.
	anIndexOrNil ifNotNil: [
			order add: (remaining remove: anIndexOrNil).
			bound addAll: (literals at: anIndexOrNil) outerVariableNames ].
	[ remaining isEmpty ] whileFalse: [
			| next |
			next := self nextOf: remaining bound: bound.
			order add: (remaining remove: next).
			bound addAll: (literals at: next) outerVariableNames ].
	^ order
]

{ #category : 'planning' }
DLPlanner >> orderOf: someLiterals known: someNames [
	"Answer the numbers of the literals in the order that I choose."

	literals := someLiterals.
	needed := #(  ).
	^ self orderFrom: nil bound: someNames
]

{ #category : 'planning' }
DLPlanner >> plan: aClause literals: someLiterals views: someViews first: anIndexOrNil sink: aSink [

	| arguments start |
	arguments := aClause head arguments.
	start := self
		         stepsFor: someLiterals
		         views: someViews
		         first: anIndexOrNil
		         bound: #(  )
		         needed: aClause head variableNames
		         end: (DLEmit new setExpressions: (arguments collect: [ :each | each expressionIn: scope ]) sink: aSink).
	^ DLPlan
		  clause: aClause
		  start: start
		  size: scope size
		  inputs: #(  )
]

{ #category : 'planning' }
DLPlanner >> plan: aClause views: someViews first: anIndexOrNil sink: aSink [
	"Answer the plan that gives every fact of the clause to the sink. A view says which facts of an atom to look at. Nil stands for all of them."

	^ self
		  plan: aClause
		  literals: aClause literals
		  views: someViews
		  first: anIndexOrNil
		  sink: aSink
]

{ #category : 'planning' }
DLPlanner >> planOneOf: aClause views: someViews [

	^ self planOneOf: aClause views: someViews end: DLEnd new
]

{ #category : 'planning' }
DLPlanner >> planOneOf: aClause views: someViews end: aStep [
	"Answer the plan that says whether the clause gives a fact. The values of the fact are its inputs."

	| names equalities start inputs |
	names := OrderedCollection new.
	equalities := OrderedCollection new.
	aClause head arguments withIndexDo: [ :each :index |
			(each isVariable and: [ (names includes: each name) not ])
				ifTrue: [ names add: each name ]
				ifFalse: [
						names add: ('%head' , index printString) asSymbol.
						equalities add: ((DLVariable named: names last) is: each) ] ].
	inputs := names collect: [ :each | scope registerOf: each ] as: Array.
	start := self
		         stepsFor: equalities asArray , aClause literals
		         views: (Array new: equalities size) , someViews
		         first: nil
		         bound: names
		         needed: #(  )
		         end: aStep.
	^ DLPlan
		  clause: aClause
		  start: start
		  size: scope size
		  inputs: inputs
]

{ #category : 'accessing' }
DLPlanner >> scope [

	^ scope
]

{ #category : 'initialization' }
DLPlanner >> setProgram: aProgram scope: aScope [

	program := aProgram.
	scope := aScope
]

{ #category : 'steps' }
DLPlanner >> stepFor: anIndex bound: aSet later: someNames [

	| literal |
	literal := literals at: anIndex.
	^ (self
		   stepForLiteral: literal
		   view: (views at: anIndex)
		   bound: aSet
		   single: (counted not and: [
					    literal outerVariableNames allSatisfy: [ :each | (aSet includes: each) or: [ (someNames includes: each) not ] ] ])
		   once: (counted not and: [ self isAll: needed in: aSet ]))
		  literal: literal;
		  yourself
]

{ #category : 'steps' }
DLPlanner >> stepForAggregate: anAggregate in: aVariable bound: aSet [

	| target end accumulator inner |
	target := anAggregate target ifNil: [ DLConstant value: 1 ].
	accumulator := self accumulatorFor: anAggregate.
	end := DLAccumulate new
		       expression: (target expressionIn: scope)
		       keys: ((anAggregate isDistinct or: [ anAggregate countsSolutions not ]) ifFalse: [
					        anAggregate keys collect: [ :each | scope registerOf: each ] ])
		       accumulator: accumulator;
		       yourself.
	inner := (self class new setProgram: program scope: scope)
		         stepsFor: anAggregate body
		         views: (Array new: anAggregate body size)
		         first: nil
		         bound: anAggregate injected
		         needed: (anAggregate countsSolutions
				          ifTrue: [ anAggregate keys ]
				          ifFalse: [ target variableNames ])
		         end: end.
	^ DLFold new
		  inner: inner
		  end: end
		  accumulator: accumulator
		  register: (scope registerOf: aVariable name)
		  known: (aSet includes: aVariable name)
		  fixed: anAggregate injected isEmpty;
		  yourself
]

{ #category : 'steps' }
DLPlanner >> stepForAtom: anAtom view: aViewOrNil bound: aSet single: aBoolean once: anotherBoolean [

	| relation known new pairs places |
	relation := program relationNamed: anAtom relationName.
	known := OrderedCollection new.
	pairs := OrderedCollection new.
	places := OrderedCollection new.
	new := Dictionary new.
	anAtom arguments withIndexDo: [ :each :column |
			(self is: each knownIn: aSet)
				ifTrue: [ known add: column ]
				ifFalse: [
						each isVariable ifTrue: [
								new at: each name ifPresent: [ :first | pairs add: first -> column ] ifAbsent: [
										new at: each name put: column.
										places add: column ] ] ] ].
	^ relation
		  stepsOn: aViewOrNil
		  known: known asArray
		  keys: (self expressionsFor: (known collect: [ :each | anAtom arguments at: each ]))
		  once: anotherBoolean
		  do: [ :step |
				  step
					  single: aBoolean;
					  once: anotherBoolean;
					  columns: places asArray
					  registers: (places collect: [ :each | scope registerOf: (anAtom arguments at: each) name ] as: Array)
					  pairs: pairs asArray ]
]

{ #category : 'steps' }
DLPlanner >> stepForComparison: aComparison [

	| left right denied |
	left := aComparison left expressionIn: scope.
	right := aComparison right expressionIn: scope.
	aComparison isOrder ifTrue: [
			^ DLCompare new
				  left: left selector: aComparison operator asSymbol right: right;
				  yourself ].
	"A NaN is different from itself, but only a comparison of floats must know it."
	(aComparison kind = #float and: [ aComparison isAboutText not ]) ifTrue: [
			^ DLCompare new
				  left: left selector: #'~=' right: right;
				  yourself ].
	aComparison isAboutText ifFalse: [
			^ DLEqual new
				  left: left right: right expected: false;
				  yourself ].
	denied := aComparison operator first = $!.
	^ ((aComparison operator endsWith: 'match')
		   ifTrue: [ DLMatchText ]
		   ifFalse: [ DLSearchText ]) new
		  left: left right: right expected: denied not;
		  yourself
]

{ #category : 'steps' }
DLPlanner >> stepForEquality: anEquality bound: aSet once: aBoolean [

	| left right |
	left := anEquality left.
	right := anEquality right.
	right isAggregate ifTrue: [ ^ self stepForAggregate: right in: left bound: aSet ].
	right isGenerator ifTrue: [
			^ DLGenerate new
				  expression: (right expressionIn: scope)
				  register: (scope registerOf: left name)
				  known: (aSet includes: left name)
				  once: aBoolean;
				  yourself ].
	(right isRecord and: [ self is: left knownIn: aSet ]) ifTrue: [ ^ self stepForRecord: right in: left bound: aSet ].
	(self isAll: left variableNames in: aSet) ifFalse: [ ^ self assign: right to: left ].
	(self isAll: right variableNames in: aSet) ifFalse: [ ^ self assign: left to: right ].
	^ DLEqual new
		  left: (left expressionIn: scope) right: (right expressionIn: scope) expected: true;
		  yourself
]

{ #category : 'steps' }
DLPlanner >> stepForLiteral: aLiteral view: aView bound: aSet single: aBoolean once: anotherBoolean [

	aLiteral isAtom ifTrue: [
			^ self
				  stepForAtom: aLiteral
				  view: aView
				  bound: aSet
				  single: aBoolean
				  once: anotherBoolean ].
	aLiteral isNegation ifTrue: [
			| test |
			test := self
				        stepForAtom: aLiteral atom
				        view: aView
				        bound: aSet
				        single: true
				        once: true.
			test next: DLEnd new.
			^ DLDeny new
				  test: test;
				  yourself ].
	aLiteral isTest ifTrue: [
			^ DLAsk new
				  block: aLiteral block arguments: (self expressionsFor: aLiteral arguments) expected: aLiteral expected;
				  yourself ].
	^ aLiteral isEquality
		  ifTrue: [ self stepForEquality: aLiteral bound: aSet once: anotherBoolean ]
		  ifFalse: [ self stepForComparison: aLiteral ]
]

{ #category : 'private' }
DLPlanner >> stepForRecord: aRecordTerm in: aTerm bound: aSet [
	"Take the record apart."

	| places tests new |
	places := OrderedCollection new.
	tests := OrderedCollection new.
	new := Set new.
	aRecordTerm arguments withIndexDo: [ :each :index |
			each isUnnamed ifFalse: [
					((self is: each knownIn: aSet) or: [ new includes: each name ])
						ifTrue: [ tests add: index -> (each expressionIn: scope) ]
						ifFalse: [
								new add: each name.
								places add: index ] ] ].
	^ DLOpenRecord new
		  source: (aTerm expressionIn: scope) tag: aRecordTerm tag size: aRecordTerm arguments size;
		  places: places asArray
		  registers: (places collect: [ :each | scope registerOf: (aRecordTerm arguments at: each) name ] as: Array)
		  tests: tests asArray;
		  yourself
]

{ #category : 'planning' }
DLPlanner >> stepsFor: someLiterals views: someViews first: anIndexOrNil bound: someNames needed: otherNames end: aStep [
	"Answer the first step of a chain. The bound names have a value when it begins, and the end uses the needed ones."

	| order bound steps |
	literals := someLiterals asArray.
	views := someViews.
	needed := otherNames.
	counted := literals anySatisfy: [ :each | each isEquality and: [ each right isCounter ] ].
	order := self orderFrom: anIndexOrNil bound: someNames.
	bound := Set withAll: someNames.
	steps := OrderedCollection new.
	order withIndexDo: [ :literal :index |
			steps add: (self stepFor: literal bound: bound later: (self namesIn: order from: index + 1)).
			bound addAll: (literals at: literal) outerVariableNames ].
	steps add: aStep.
	steps overlappingPairsDo: [ :one :next | one next: next ].
	^ steps first
]
