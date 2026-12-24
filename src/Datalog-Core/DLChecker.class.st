"
I look for what is wrong in a program before it is computed: a relation that is not declared, a wrong number of arguments, a variable that nothing binds, a negation that depends on itself.
"
Class {
	#name : 'DLChecker',
	#superclass : 'Object',
	#instVars : [
		'program',
		'problems'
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
	"Each step takes for granted that the ones before found nothing."

	self checkAtoms.
	self stopAtProblems.
	self checkUnnamed.
	self checkGrounding.
	self stopAtProblems.
	self checkLayers.
	self stopAtProblems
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

{ #category : 'checking' }
DLChecker >> checkGrounding [

	program rules do: [ :rule |
			rule isFact ifFalse: [
					rule clauses do: [ :each |
							self
								checkNamesIn: each
								nodes: each children
								literals: each literals
								known: #(  ) ] ] ]
]

{ #category : 'checking' }
DLChecker >> checkHead: anAtom of: aRule [

	anAtom outerNodesDo: [ :each |
			each isUnnamed ifTrue: [
				self report: #unnamedInHead text: 'The head of a rule cannot have _' at: (self placed: each or: anAtom) ].
			(aRule isFact and: [ each isVariable ]) ifTrue: [
				self report: #variableInFact text: 'A fact cannot have a variable: ' , each name at: (self placed: each or: anAtom) ] ]
]

{ #category : 'checking' }
DLChecker >> checkLayers [

	(DLLayers of: program clauses in: program) violationsDo: [ :clause :atom |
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
	"Every variable needs an atom or an equality that gives it a value. A variable of an aggregate can have it inside or outside."

	| known aggregates witnesses |
	aggregates := someNodes flatCollect: [ :node | self aggregatesAtopOf: node ].
	known := (DLGrounding
		          in: program
		          literals: someLiterals
		          known: someNames
		          excluded: nil) names.
	witnesses := (aggregates select: [ :each | each hasWitnesses ]) flatCollect: [ :each | self namesIn: each known: known ].
	known := (DLGrounding
		          in: program
		          literals: someLiterals
		          known: known , witnesses
		          excluded: nil) names.
	someNodes do: [ :node |
			node outerNodesDo: [ :each |
					(each isVariable and: [ (known includes: each name) not ]) ifTrue: [
							self
								reportFree: each
								in: aClause
								aggregates: aggregates
								known: known ] ] ].
	aggregates do: [ :each |
			| around |
			around := (DLGrounding
				           in: program
				           literals: someLiterals
				           known: someNames
				           excluded: each) names.
			self
				checkNamesIn: aClause
				nodes: each children
				literals: (self literalsOf: each)
				known: around ]
]

{ #category : 'checking' }
DLChecker >> checkUnnamed [
	"`_` is only for the arguments of an atom of a body: anywhere else, it says that a value is needed and which one does not matter."

	program rules do: [ :rule |
			rule heads do: [ :head | self checkHead: head of: rule ].
			rule body nodesDo: [ :node |
					node isAtom ifFalse: [
							node children do: [ :each |
								each isUnnamed ifTrue: [ self report: #unnamed text: '_ has no value to use here' at: (self placed: each or: node) ] ] ] ] ]
]

{ #category : 'checking' }
DLChecker >> literalsOf: anAggregate [

	^ (DLLiteral from: anAggregate body) ways first
]

{ #category : 'checking' }
DLChecker >> namesIn: anAggregate known: someNames [
	"The names that get a value in the body."

	^ (DLGrounding
		   in: program
		   literals: (self literalsOf: anAggregate)
		   known: someNames
		   excluded: nil) names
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

{ #category : 'checking' }
DLChecker >> report: aKind text: aString at: aNode [

	(problems anySatisfy: [ :each | each node == aNode and: [ each kind = aKind and: [ each text = aString ] ] ]) ifTrue: [ ^ self ].
	problems add: (DLProblem kind: aKind text: aString node: aNode)
]

{ #category : 'checking' }
DLChecker >> reportFree: aVariable in: aClause aggregates: someAggregates known: someNames [

	| node isInside |
	node := self placed: aVariable or: aClause.
	isInside := someAggregates anySatisfy: [ :each | (self namesIn: each known: someNames) includes: aVariable name ].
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
