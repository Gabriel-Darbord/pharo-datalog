"
I look for what is wrong in a program before it is computed: a relation that is not declared, a wrong number of arguments, a variable that nothing binds, a negation that depends on itself.
"
Class {
	#name : 'DLChecker',
	#superclass : 'Object',
	#instVars : [
		'program',
		'problems',
		'clauses',
		'inliner'
	],
	#category : 'Datalog-Core-Analysis',
	#package : 'Datalog-Core',
	#tag : 'Analysis'
}

{ #category : 'instance creation' }
DLChecker class >> on: aProgram [

	^ self new setProgram: aProgram
]

{ #category : 'checking' }
DLChecker >> aggregatesAtopOf: aNode [
	"The aggregates of the node, the node itself included, without those inside another aggregate."

	| found |
	found := OrderedCollection new.
	aNode outerNodesDo: [ :each | each isAggregate ifTrue: [ found add: each ] ].
	^ found
]

{ #category : 'checking' }
DLChecker >> check [
	"Find as many problems as possible before I tell them."

	self checkRelations.
	self checkFiles.
	self checkAtoms.
	self checkSubsumptions.
	self checkUnnamed.
	self checkHeadsOfFixed.
	self checkCounters.
	self checkGrounding.
	self checkAggregates.
	(DLInlineChecker on: program) check problems do: [ :each | problems add: each ].
	self checkTypes.
	self checkLayers.
	self stopAtProblems.
	self checkPlans.
	self stopAtProblems
]

{ #category : 'checking' }
DLChecker >> checkAggregates [
	"Two aggregates cannot wait for each other."

	program rules do: [ :rule |
			rule clauses do: [ :clause |
					| literals |
					literals := clause literals select: [ :each | (self aggregatesAtopOf: each) isNotEmpty ].
					literals do: [ :one |
							literals do: [ :other |
									((self is: one waitingFor: other) and: [ self is: other waitingFor: one ]) ifTrue: [
											(self aggregatesAtopOf: one) do: [ :each |
												self report: #aggregate text: 'Two aggregates each need a value from the other one' at: (self placed: each or: clause) ] ] ] ] ] ]
]

{ #category : 'checking' }
DLChecker >> checkAtom: anAtom [

	| relation |
	relation := program
		            relationNamed: anAtom relationName
		            ifAbsent: [ ^ self report: #undefinedRelation text: 'There is no relation ' , anAtom relationName at: anAtom ].
	relation arity = anAtom arity ifFalse: [
			self
				report: #arity
				text: (String streamContents: [ :stream |
							 stream
								 nextPutAll: relation name;
								 nextPutAll: ' has ';
								 print: relation arity;
								 nextPutAll: ' columns, and here ';
								 print: anAtom arity;
								 nextPutAll: ' arguments' ])
				at: anAtom ]
]

{ #category : 'checking' }
DLChecker >> checkAtoms [

	self program rules do: [ :rule | rule nodesDo: [ :each | each isAtom ifTrue: [ self checkAtom: each ] ] ]
]

{ #category : 'checking relations' }
DLChecker >> checkChoicesOf: aRelation [

	aRelation choices do: [ :names |
			names asSet do: [ :name |
					(aRelation columns anySatisfy: [ :each | each name = name ]) ifFalse: [
						self report: #undefinedColumn text: aRelation name , ' has no column ' , name , ' for its choice-domain' at: aRelation ] ] ]
]

{ #category : 'checking' }
DLChecker >> checkColumnsOf: aRelation [

	| names |
	names := Set new.
	aRelation columns do: [ :each |
			(each hasType and: [ (program types isDeclared: each typeName) not ]) ifTrue: [
				self report: #undefinedType text: 'There is no type ' , each typeName at: each ].
			(names includes: each name) ifTrue: [ self report: #redefinition text: 'There is already a column ' , each name at: each ].
			names add: each name ]
]

{ #category : 'checking' }
DLChecker >> checkCounters [

	| layers |
	layers := DLLayers of: (program rules flatCollect: [ :each | each clauses ]) in: program.
	layers clauses do: [ :clause |
			(layers isRecursive: clause) ifTrue: [
					clause nodesDo: [ :each |
							each isCounter ifTrue: [
									self
										report: #counter
										text: 'autoinc() cannot be in a rule that depends on itself: it would never end'
										at: (self placed: each or: clause) ] ] ] ]
]

{ #category : 'checking relations' }
DLChecker >> checkDelta: aRelation [
	"It has only the facts of its source."

	program
		relationNamed: aRelation sourceName
		ifAbsent: [ self report: #undefinedRelation text: 'There is no relation ' , aRelation sourceName at: aRelation ].
	program rules do: [ :rule |
			rule heads do: [ :head |
					head relationName = aRelation name ifTrue: [
							self
								report: #delta
								text: aRelation name , ' tells the rounds of ' , aRelation sourceName , ', and has no rules or facts of its own'
								at: (self placed: head or: rule) ] ] ]
]

{ #category : 'checking relations' }
DLChecker >> checkEquivalence: aRelation [

	aRelation arity = 2 ifFalse: [
		^ self report: #equivalence text: 'An equivalence has two columns, which ' , aRelation name , ' has not' at: aRelation ].
	aRelation columns first typeName = aRelation columns last typeName ifFalse: [
		self report: #equivalence text: 'The two columns of the equivalence ' , aRelation name , ' have different types' at: aRelation ]
]

{ #category : 'checking' }
DLChecker >> checkFiles [

	program directives do: [ :each |
			program
				relationNamed: each relationName
				ifAbsent: [ self report: #undefinedRelation text: 'There is no relation ' , each relationName at: each ].
			each unsupportedPart ifNotNil: [ :part | self report: #unsupported text: 'Not supported here: ' , part at: each ].
			(each isLimit and: [ each sizeLimit isNil ]) ifTrue: [
				self report: #syntax text: 'A size limit needs a number, as in .limitsize ' , each relationName , '(n=100)' at: each ] ]
]

{ #category : 'checking' }
DLChecker >> checkGrounding [
	"A relation waits for a question only after all the rules were looked at: one that uses itself has a value from its other rules."

	| delayed |
	delayed := OrderedCollection new.
	self inliner clauses do: [ :each |
			each rule isFact ifFalse: [
					| count |
					count := problems size.
					self checkNamesOf: each known: #(  ).
					self delay: each after: count in: delayed ] ].
	delayed do: [ :each | each value ]
]

{ #category : 'checking' }
DLChecker >> checkHead: anAtom of: aRule [

	anAtom outerNodesDo: [ :each |
			(aRule isFact and: [ each isVariable or: [ each isUnnamed or: [ each isCounter or: [ each isIteration ] ] ] ]) ifTrue: [
				self report: #notConstant text: 'A fact has only values, not ' , each printString at: (self placed: each or: anAtom) ].
			each isUnnamed ifTrue: [
				self report: #unnamedInHead text: 'The head of a rule cannot have _' at: (self placed: each or: anAtom) ] ]
]

{ #category : 'checking' }
DLChecker >> checkHeadsOfFixed [
	"No rule gives facts to a relation that has them from objects or from blocks."

	program rules do: [ :rule |
			rule heads do: [ :head |
					(program relationNamed: head relationName ifAbsent: [ nil ]) ifNotNil: [ :relation |
							relation isFixed ifTrue: [
									self
										report: #fixed
										text: 'No rule can give facts to ' , relation name , ', whose facts come from somewhere else'
										at: (self placed: head or: rule) ] ] ] ]
]

{ #category : 'checking' }
DLChecker >> checkLayers [

	(DLLayers of: self inliner clauses in: program) violationsDo: [ :clause :atom |
			self
				report: #stratification
				text: (String streamContents: [ :stream |
							 stream
								 nextPutAll: clause head relationName;
								 nextPutAll: ' depends on itself through a negation or an aggregate of ';
								 nextPutAll: atom relationName ])
				at: (self placed: atom or: clause) ]
]

{ #category : 'checking' }
DLChecker >> checkNamesIn: aClause nodes: someNodes literals: someLiterals known: someNames [
	"Every variable needs an atom or an equality that gives it a value, and so does every record. A variable of an aggregate can have it inside or outside, but one of its target only inside."

	| known witnesses free |
	known := self namesIn: someLiterals known: someNames excluded: nil.
	witnesses := (someNodes flatCollect: [ :node | self witnessedAggregatesIn: node ]) flatCollect: [ :each |
		             self namesIn: each known: known ].
	known := self namesIn: someLiterals known: known , witnesses excluded: nil.
	(someLiterals inject: true into: [ :isReady :each | (self checkReadinessOf: each in: aClause known: known) and: [ isReady ] ])
		ifFalse: [ ^ self ].
	free := Set new.
	someNodes do: [ :node |
			node outerNodesDo: [ :each |
					(each isVariable and: [ (known includes: each name) not and: [ (free includes: each name) not ] ]) ifTrue: [
							free add: each name.
							self reportFree: each in: aClause known: known ] ] ].
	self
		checkRecordsIn: aClause
		nodes: someNodes
		literals: someLiterals
		known: known.
	(someNodes flatCollect: [ :node | self aggregatesAtopOf: node ]) do: [ :each |
			self
				checkNamesIn: aClause
				nodes: each children
				literals: (self literalsOf: each)
				known: ((self namesIn: someLiterals known: someNames excluded: each) copyWithoutAll: each targetNames) ]
]

{ #category : 'checking' }
DLChecker >> checkNamesOf: aClause known: someNames [

	self
		checkNamesIn: aClause
		nodes: aClause children
		literals: aClause literals
		known: someNames
]

{ #category : 'checking' }
DLChecker >> checkOrders: aPlanLine of: aClause [

	| size |
	size := aClause literals count: [ :each | each isAtom ].
	aPlanLine orders do: [ :order |
			order sorted asArray = (1 to: size) asArray ifFalse: [
				self report: #plan text: 'The plan must have each number from 1 to ' , size printString , ' once' at: aPlanLine ] ]
]

{ #category : 'checking' }
DLChecker >> checkPlans [
	"An order names each atom of the body once, by its number. There is a version for each atom that depends on the rule itself, with the two facts that a rule with `<=` compares. A rule that does not depend on itself has only one way to begin, and Souffle takes no plan for it."

	| layers |
	layers := DLLayers of: self inliner clauses in: program.
	layers clauses do: [ :clause |
			clause rule plan ifNotNil: [ :plan |
					| count |
					count := (layers recursiveAtomsOf: clause) size.
					clause isSubsumption ifTrue: [ count := count + 2 ].
					count = 0
						ifTrue: [ self report: #plan text: 'Only a rule that depends on itself can have a plan' at: plan ]
						ifFalse: [
								self checkOrders: plan of: clause.
								self checkVersions: plan with: count ] ] ]
]

{ #category : 'checking' }
DLChecker >> checkReadinessOf: aLiteral in: aClause known: someNames [
	"A computed relation needs the values of some columns. Answer whether they are known."

	| atom relation known |
	atom := aLiteral isNegation
		        ifTrue: [ aLiteral atom ]
		        ifFalse: [ aLiteral ].
	atom isAtom ifFalse: [ ^ true ].
	relation := program relationNamed: atom relationName ifAbsent: [ ^ true ].
	known := (1 to: atom arity) select: [ :each |
			         | argument |
			         argument := (atom arguments at: each) withoutCast.
			         argument isUnnamed not and: [ argument variableNames allSatisfy: [ :name | someNames includes: name ] ] ].
	(relation isReadyWith: known) ifTrue: [ ^ true ].
	self report: #notReady text: relation name , ' misses a value here: ' , relation needs at: (self placed: atom or: aClause).
	^ false
]

{ #category : 'checking' }
DLChecker >> checkRecordsIn: aClause nodes: someNodes literals: someLiterals known: someNames [
	"In `[x, _] = [_, 1]`, nothing says which record is meant."

	| grounding |
	grounding := DLGrounding
		             in: program
		             literals: someLiterals
		             known: someNames
		             excluded: nil.
	someNodes do: [ :node |
			node outerNodesDo: [ :each |
					(each isRecord and: [
						 (each outerVariableNames allSatisfy: [ :name | someNames includes: name ]) and: [ (grounding grounds: each) not ] ])
						ifTrue: [ self report: #ungrounded text: 'Nothing gives a value to ' , each printString at: (self placed: each or: aClause) ] ] ]
]

{ #category : 'checking relations' }
DLChecker >> checkRelations [

	program redeclared do: [ :each | self report: #redefinition text: 'There is already a relation ' , each name at: each ].
	program relations do: [ :each |
			(program typeDeclarations anySatisfy: [ :declaration | declaration name = each name ]) ifTrue: [
				self report: #redefinition text: 'There is already a type ' , each name at: each ].
			self checkColumnsOf: each.
			self checkChoicesOf: each.
			each isEquivalence ifTrue: [ self checkEquivalence: each ].
			each isDelta ifTrue: [ self checkDelta: each ] ]
]

{ #category : 'checking relations' }
DLChecker >> checkSubsumption: aRule [

	| relation place |
	place := self placed: aRule lesser or: aRule.
	aRule lesser relationName = aRule greater relationName ifFalse: [
		^ self report: #subsumption text: 'A rule with <= compares two facts of the same relation' at: place ].
	relation := program relationNamed: aRule lesser relationName ifAbsent: [ ^ self ].
	relation arity = 0 ifTrue: [
		self report: #subsumption text: relation name , ' has no columns: there is nothing to compare with <=' at: relation ].
	relation fixedStorage ifNotNil: [ :word |
			self
				report: #subsumption
				text: 'A rule with <= takes facts away, which a relation with the word ' , word , ' does not allow'
				at: relation ]
]

{ #category : 'checking relations' }
DLChecker >> checkSubsumptions [

	program rules do: [ :each | each isSubsumption ifTrue: [ self checkSubsumption: each ] ]
]

{ #category : 'checking' }
DLChecker >> checkTypes [
	"The types of the terms mean something only when those of the columns do."

	| isRight |
	isRight := true.
	program types problemsDo: [ :kind :text :declaration |
			isRight := false.
			self report: kind text: text at: declaration ].
	isRight ifFalse: [ ^ self ].
	clauses := self inliner clauses collect: [ :each | self typed: each ].
	self inliner openClauses do: [ :each | self typed: each ]
]

{ #category : 'checking' }
DLChecker >> checkUnnamed [
	"`_` is only for the arguments of an atom of a body: anywhere else, it says that a value is needed and which one does not matter. In `_ = max n : { size(c, n) }`, only the witness c matters. In a record, `_` is right when the record is known: this is looked at with the variables."

	program rules do: [ :rule | rule heads do: [ :head | self checkHead: head of: rule ] ].
	program clauses do: [ :clause |
			clause literals do: [ :literal |
					literal nodesDo: [ :node |
							(node isAtom or: [ node isRecord or: [ node isEquality and: [ node left isAggregate or: [ node right isAggregate ] ] ] ])
								ifFalse: [
										node children do: [ :each |
											each isUnnamed ifTrue: [ self report: #unnamed text: '_ has no value to use here' at: (self placed: each or: node) ] ] ] ] ] ]
]

{ #category : 'checking' }
DLChecker >> checkVersions: aPlanLine with: anInteger [

	aPlanLine orders keysDo: [ :each |
			each >= anInteger ifTrue: [
				self report: #plan text: 'The rule has no version ' , each printString , ', but only ' , anInteger printString at: aPlanLine ] ]
]

{ #category : 'checking' }
DLChecker >> columnsToKnowIn: anAtom [
	"Each column alone, then all."

	| all |
	all := (1 to: anAtom arity) select: [ :each | (anAtom arguments at: each) isVariable ].
	^ (all collect: [ :each | { each } ]) , { all }
]

{ #category : 'checking' }
DLChecker >> delay: aClause after: anInteger in: someBlocks [
	"The clause misses only values of a computed relation. A question can give them, when it names some columns of the head. Then nothing is wrong before somebody asks for the whole relation."

	| before found |
	found := problems allButFirst: anInteger.
	(found isEmpty or: [ found anySatisfy: [ :each | each kind ~= #notReady ] ]) ifTrue: [ ^ self ].
	before := problems first: anInteger.
	(self columnsToKnowIn: aClause head) do: [ :columns |
			problems := before copy.
			self checkNamesOf: aClause known: (columns flatCollect: [ :each | (aClause head arguments at: each) variableNames ]).
			problems size = anInteger ifTrue: [
				^ someBlocks add: [ (program relationNamed: aClause head relationName) need: columns because: found ] ] ].
	problems := before , found
]

{ #category : 'accessing' }
DLChecker >> inliner [

	^ inliner ifNil: [ inliner := DLInliner on: program ]
]

{ #category : 'checking' }
DLChecker >> is: aLiteral waitingFor: anotherLiteral [
	"Does the first one use a variable that only the other one gives?"

	| names given |
	names := aLiteral variableNames copyWithoutAll: (self namesGivenBy: aLiteral).
	given := self namesGivenBy: anotherLiteral.
	^ names anySatisfy: [ :each | given includes: each ]
]

{ #category : 'checking' }
DLChecker >> literalsOf: anAggregate [

	^ (DLLiteral from: anAggregate body) ways first
]

{ #category : 'checking' }
DLChecker >> namesGivenBy: aLiteral [

	| names |
	names := (DLGrounding in: program literals: { aLiteral }) names.
	(self aggregatesAtopOf: aLiteral) do: [ :each | names addAll: (self namesIn: each known: names) ].
	^ names
]

{ #category : 'private' }
DLChecker >> namesIn: anAggregate known: someNames [
	"The names that get a value in the body."

	^ self namesIn: (self literalsOf: anAggregate) known: someNames excluded: nil
]

{ #category : 'private' }
DLChecker >> namesIn: someLiterals known: someNames excluded: anAggregateOrNil [

	^ (DLGrounding
		   in: program
		   literals: someLiterals
		   known: someNames
		   excluded: anAggregateOrNil) names
]

{ #category : 'accessing' }
DLChecker >> openNames [
	"The relations without facts of their own: their rules complete those that use them."

	^ self inliner openNames
]

{ #category : 'checking' }
DLChecker >> placed: aNode or: anotherNode [

	^ aNode place ifNil: [ anotherNode ] ifNotNil: [ aNode ]
]

{ #category : 'accessing' }
DLChecker >> problems [

	^ problems
]

{ #category : 'accessing' }
DLChecker >> program [

	^ program
]

{ #category : 'reporting' }
DLChecker >> report: aKind text: aString at: aNode [
	"A rule can have several clauses: tell each problem once."

	(problems anySatisfy: [ :each |
			 each kind = aKind and: [
				 each text = aString and: [ each node == aNode or: [ aNode place isNotNil and: [ each place == aNode place ] ] ] ] ]) ifTrue: [
		^ self ].
	problems add: (DLProblem kind: aKind text: aString node: aNode)
]

{ #category : 'reporting' }
DLChecker >> reportFree: aVariable in: aClause known: someNames [
	"Give the reason. An aggregate of the clause may know the variable, and keep it for itself. Or the rest of the clause knows it, and an aggregate has another one with its name."

	| node isInside |
	node := self placed: aVariable or: aClause.
	((self namesIn: aClause literals known: #(  ) excluded: nil) includes: aVariable name) ifTrue: [
		^ self report: #ungrounded text: 'Nothing inside the aggregate gives a value to ' , aVariable name at: node ].
	isInside := false.
	(aClause outerVariableNames includes: aVariable name) ifTrue: [
			aClause nodesDo: [ :each |
				(each isAggregate and: [ (self namesIn: each known: someNames) includes: aVariable name ]) ifTrue: [ isInside := true ] ] ].
	isInside
		ifTrue: [ self report: #witness text: aVariable name , ' has a value only inside an aggregate that is not min or max' at: node ]
		ifFalse: [ self report: #ungrounded text: 'Nothing gives a value to ' , aVariable name at: node ]
]

{ #category : 'initialization' }
DLChecker >> setProgram: aProgram [

	program := aProgram.
	problems := OrderedCollection new
]

{ #category : 'checking' }
DLChecker >> stopAtProblems [

	problems ifNotEmpty: [ DLProgramError signalProblems: problems ]
]

{ #category : 'checking' }
DLChecker >> typed: aClause [

	| typing |
	typing := DLTyping of: aClause in: program.
	typing problems do: [ :each | self report: each kind text: each text at: each node ].
	^ typing clause
]

{ #category : 'accessing' }
DLChecker >> typedClauses [
	"The clauses with the types that were found in them. Only after #check."

	^ clauses
]

{ #category : 'private' }
DLChecker >> witnessedAggregatesIn: aNode [

	| found |
	found := OrderedCollection new.
	aNode nodesDo: [ :each | (each isAggregate and: [ each hasWitnesses ]) ifTrue: [ found add: each ] ].
	^ found
]
