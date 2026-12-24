"
I keep only the best facts of a relation, as its rules with `<=` say.

The rules that give facts to the relation give them to me during a round. At the end of the round I refuse those that another fact dominates, new or not. The others go to the table, and take out the facts that they dominate. This is the order of Souffle, and it matters: two facts that dominate each other both go when they are there together, and only the second one when it comes later.

A fact that went may have been used before by a rule. So I remember it with its round in #former, and #history has all the facts that ever were in the table. A proof reads it.

When the condition of a rule is no order, facts can replace each other in a circle without end. Then the same facts come and go, and #isInACircle sees it in #former.
"
Class {
	#name : 'DLSubsumption',
	#superclass : 'Object',
	#instVars : [
		'program',
		'component',
		'relation',
		'clauses',
		'fresh',
		'dominated',
		'former',
		'history',
		'wholePlans',
		'refusalPlans',
		'removalPlans',
		'nextCount'
	],
	#category : 'Datalog-Core-Evaluation',
	#package : 'Datalog-Core',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
DLSubsumption class >> of: aRelation clauses: someClauses for: aComponent in: aProgram [

	^ self new
		  setRelation: aRelation
		  clauses: someClauses
		  component: aComponent
		  program: aProgram
]

{ #category : 'evaluation' }
DLSubsumption >> beginAgain [

	fresh reset.
	former := OrderedCollection new.
	history := nil.
	nextCount := program growthLimit
]

{ #category : 'accessing' }
DLSubsumption >> clauses [

	^ clauses
]

{ #category : 'evaluation' }
DLSubsumption >> count [
	"The number of facts that the rules gave in this round."

	^ fresh count
]

{ #category : 'evaluation' }
DLSubsumption >> emit: aTuple [

	(relation table includes: aTuple) ifFalse: [ fresh add: aTuple ]
]

{ #category : 'planning' }
DLSubsumption >> explainOn: aStream [

	wholePlans do: [ :each |
			component explain: each clause rule on: aStream.
			component explainSteps: each steps on: aStream ]
]

{ #category : 'proofs' }
DLSubsumption >> history [
	"Every fact that was in the table, in the rounds in which they came."

	^ history ifNil: [ history := self newHistory ]
]

{ #category : 'testing' }
DLSubsumption >> isInACircle [
	"Were more facts replaced than the limit of the program, and most of them more than once? With an order, a fact that was replaced never stays again, since a better one is there. To count the different facts takes time, so I do it again only when twice as many were replaced."

	| different |
	former size > nextCount ifFalse: [ ^ false ].
	nextCount := former size * 2.
	different := DLTable arity: relation arity.
	former do: [ :each | different add: each value ].
	^ different count * 2 < former size
]

{ #category : 'proofs' }
DLSubsumption >> newHistory [

	| table rounds first all |
	table := relation table.
	former ifEmpty: [ ^ table ].
	rounds := table marks collect: [ :each | OrderedCollection new ].
	former do: [ :each | (rounds at: each key) add: each value ].
	first := 1.
	table marks withIndexDo: [ :last :round |
			first to: last do: [ :position | (table tupleAt: position) ifNotNil: [ :tuple | (rounds at: round) add: tuple ] ].
			first := last + 1 ].
	all := DLTable arity: relation arity.
	rounds do: [ :each |
			all
				addAll: each;
				mark ].
	^ all
]

{ #category : 'planning' }
DLSubsumption >> pairOf: aClause [
	"The clause that gives both facts in one Array."

	^ aClause
		  head: (DLAtom
				   relation: relation name
				   arguments: (aClause comparedPositions flatCollect: [ :each | (aClause literals at: each) arguments ]))
		  literals: aClause literals
]

{ #category : 'planning' }
DLSubsumption >> plan [

	wholePlans := clauses collect: [ :each | self plan: each views: (Array new: each literals size) first: nil ].
	refusalPlans := clauses flatCollect: [ :each | self refusalPlansOf: each ].
	removalPlans := clauses collect: [ :each | self removalPlansOf: each ]
]

{ #category : 'planning' }
DLSubsumption >> plan: aClause views: someViews first: aPositionOrNil [

	^ (DLPlanner on: program)
		  plan: aClause
		  views: someViews
		  first: aPositionOrNil
		  sink: dominated
]

{ #category : 'planning' }
DLSubsumption >> plan: aClause views: someViews from: aPosition [
	"The view at the position says whether the plan has something to do."

	^ (someViews at: aPosition) -> (self plan: aClause views: someViews first: aPosition)
]

{ #category : 'evaluation' }
DLSubsumption >> reduceRound [
	"The round is over. Answer how many of its facts stay."

	| table before |
	fresh catchUp.
	component runThoseWithNews: refusalPlans.
	dominated takeDo: [ :each | fresh remove: each ].
	removalPlans do: [ :each |
			component runThoseWithNews: each.
			self removeDominated ].
	table := relation table.
	before := table count.
	fresh do: [ :each | table add: each ].
	fresh reset.
	^ table count - before
]

{ #category : 'evaluation' }
DLSubsumption >> reduceWhole [
	"Take out what is dominated in the whole table. Its indexes know all the facts."

	wholePlans do: [ :each | each run ].
	self removeDominated
]

{ #category : 'planning' }
DLSubsumption >> refusalPlansOf: aClause [
	"A new fact is dominated by a new one, or by one of the table."

	| lesser |
	lesser := aClause comparedPositions first.
	^ {
		  (DLWholeView on: fresh).
		  relation growth all } collect: [ :each |
		  self plan: aClause views: (self viewsOf: aClause lesser: (DLWholeView on: fresh) greater: each) from: lesser ]
]

{ #category : 'accessing' }
DLSubsumption >> relation [

	^ relation
]

{ #category : 'planning' }
DLSubsumption >> removalPlansOf: aClause [
	"A fact of the table is dominated by a new one. Or the condition of the rule has something new, when it reads a relation that needs mine."

	| compared plans |
	compared := aClause comparedPositions.
	plans := OrderedCollection with: (self
			          plan: aClause
			          views: (self viewsOf: aClause lesser: relation growth all greater: (DLWholeView on: fresh))
			          from: compared last).
	(component ownPositionsIn: aClause) reject: [ :each | compared includes: each ] thenDo: [ :each |
			| views read |
			views := self viewsOf: aClause lesser: relation growth all greater: relation growth all.
			read := component relationAt: each of: aClause.
			views at: each put: (read == relation
					 ifTrue: [ DLWholeView on: fresh ]
					 ifFalse: [ read growth delta ]).
			plans add: (self plan: aClause views: views from: each) ].
	^ plans
]

{ #category : 'evaluation' }
DLSubsumption >> removeDominated [

	| table |
	table := relation table.
	dominated takeDo: [ :each |
			former add: (table roundOf: (table positionOf: each)) -> each.
			table remove: each ]
]

{ #category : 'initialization' }
DLSubsumption >> setRelation: aRelation clauses: someClauses component: aComponent program: aProgram [

	program := aProgram.
	component := aComponent.
	relation := aRelation.
	clauses := someClauses collect: [ :each | self pairOf: each ].
	fresh := DLTable arity: relation arity.
	dominated := DLDominated arity: relation arity.
	self beginAgain
]

{ #category : 'planning' }
DLSubsumption >> viewsOf: aClause lesser: aView greater: anotherView [

	| views |
	views := Array new: aClause literals size.
	(component ownPositionsIn: aClause) do: [ :each | views at: each put: (component relationAt: each of: aClause) growth all ].
	views at: aClause comparedPositions first put: aView.
	views at: aClause comparedPositions last put: anotherView.
	^ views
]
