"
I am a set of relations that need each other, with their clauses. I am computed at once, after the components that I use.

I compute from the facts up. The first round takes the facts given and the clauses that use none of my relations. Each later round looks only for the solutions that use at least one fact of the round before (semi-naive evaluation). I am done when a round finds nothing.

When facts change, I do not begin again, unless I count or sum over what changed:

1. I withdraw every fact that has a derivation with a fact that is gone.
2. I put back the ones that still have another derivation.
3. I go on with the rounds, from the facts that are new.

A rule with `<=` takes facts away. A DLSubsumption does it for its relation, at the end of each round. The answer then depends on the rounds, as it does with a choice or a counter, so I begin again after every change.
"
Class {
	#name : 'DLComponent',
	#superclass : 'Object',
	#instVars : [
		'program',
		'relations',
		'clauses',
		'basePlans',
		'loopPlans',
		'derivationPlans',
		'plannedSize',
		'computed',
		'withdrawalPlans',
		'followingPlans',
		'additionPlans',
		'growingClauses',
		'made',
		'subsumptions'
	],
	#category : 'Datalog-Core-Evaluation',
	#package : 'Datalog-Core',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
DLComponent class >> of: someRelations clauses: someClauses in: aProgram [

	^ self new setProgram: aProgram relations: someRelations clauses: someClauses
]

{ #category : 'accessing' }
DLComponent >> aggregatedRelations [
	"The relations that an aggregate of my clauses reads."

	| found |
	found := OrderedCollection new.
	clauses do: [ :clause |
			clause nodesDo: [ :node |
					node isAggregate ifTrue: [
						node nodesDo: [ :each | each isAtom ifTrue: [ found addIfNotPresent: (program relationNamed: each relationName) ] ] ] ] ].
	^ found
]

{ #category : 'accessing' }
DLComponent >> clauses [

	^ clauses
]

{ #category : 'evaluation' }
DLComponent >> compute [

	computed ifTrue: [ ^ self ].
	relations do: [ :each | each stopWhenWaiting ].
	self usedRelations do: [ :each | each component ifNotNil: [ :component | component compute ] ].
	self evaluate.
	computed := true
]

{ #category : 'testing' }
DLComponent >> computesAsAWhole [
	"Do my facts depend on the order in which they come, or on their round? Then a part of them, or a change, needs all the rounds again."

	^ subsumptions isNotEmpty or: [
			  (relations anySatisfy: [ :each | each sizeLimit isNotNil or: [ each hasChoice or: [ each isDelta ] ] ]) or: [
				  clauses anySatisfy: [ :each | each hasCounter ] ] ]
]

{ #category : 'computing' }
DLComponent >> countFactsOf: aPlan [
	"Run the plan, and answer how many new facts it gave."

	| sink before |
	sink := self sinkOf: aPlan clause.
	before := sink count.
	aPlan run.
	^ sink count - before
]

{ #category : 'evaluation' }
DLComponent >> endRound [

	relations do: [ :each | each growth advance ].
	relations do: [ :each | each noteRound: program round number ].
	program round number: program round number + 1
]

{ #category : 'computing' }
DLComponent >> evaluate [

	| outer |
	self plan.
	outer := program round number.
	program round number: 0.
	relations do: [ :each | each beginAgain ].
	basePlans do: [ :each | each run ].
	self reduceBase.
	self spread.
	program round number: outer.
	subsumptions do: [ :each | each relation compact ].
	relations do: [ :each | each trim ]
]

{ #category : 'explaining' }
DLComponent >> explain: aClause on: aStream [

	aStream
		tab;
		print: aClause;
		cr
]

{ #category : 'explaining' }
DLComponent >> explainOn: aStream [
	"Write my relations, and for each clause the steps of its plan."

	relations do: [ :each | each printOn: aStream ] separatedBy: [ aStream nextPutAll: ', ' ].
	(relations anySatisfy: [ :each | each waitsForAQuestion ]) ifTrue: [
			^ aStream
				  nextPutAll: ': waits for a question that names a value';
				  cr ].
	self plan.
	self isRecursive ifTrue: [ aStream nextPutAll: ': round after round, until nothing is new' ].
	aStream cr.
	basePlans do: [ :each |
			self explain: each clause on: aStream.
			self explainSteps: each steps on: aStream ].
	loopPlans do: [ :pair |
			| each |
			each := pair value.
			self explain: each clause on: aStream.
			aStream
				tab: 2;
				nextPutAll: 'with the news of ';
				print: each steps first literal;
				nextPut: $:;
				cr.
			self explainSteps: each steps allButFirst on: aStream ].
	subsumptions do: [ :each | each explainOn: aStream ]
]

{ #category : 'explaining' }
DLComponent >> explainSteps: someSteps on: aStream [

	someSteps allButLast do: [ :each |
			aStream
				tab: 2;
				print: each;
				cr ]
]

{ #category : 'accessing' }
DLComponent >> growingClauses [

	^ growingClauses ifNil: [ growingClauses := (DLGrowthGuard on: self) growingClauses ]
]

{ #category : 'computing' }
DLComponent >> hasEnough [

	^ relations anySatisfy: [ :each | each sizeLimit isNotNil and: [ each table count >= each sizeLimit ] ]
]

{ #category : 'computing' }
DLComponent >> hasNews [

	^ relations anySatisfy: [ :each | each growth hasNews ]
]

{ #category : 'testing' }
DLComponent >> is: aLiteral ownAtom: aBoolean [
	"Is it an atom, and is its relation one of mine or not, as asked?"

	^ aLiteral isAtom and: [ (relations anySatisfy: [ :each | each name = aLiteral relationName ]) = aBoolean ]
]

{ #category : 'testing' }
DLComponent >> isComputed [

	^ computed
]

{ #category : 'testing' }
DLComponent >> isOwn: anAtom [
	"Is it an atom of one of my relations?"

	^ self is: anAtom ownAtom: true
]

{ #category : 'testing' }
DLComponent >> isRecursive [

	^ (relations anySatisfy: [ :each | each isDelta ]) or: [ clauses anySatisfy: [ :each | (self ownPositionsIn: each) isNotEmpty ] ]
]

{ #category : 'updating' }
DLComponent >> isTouched [

	^ (relations anySatisfy: [ :each | each change hasGivenNews ]) or: [
		  self usedRelations anySatisfy: [ :each | each change isEffective ] ]
]

{ #category : 'testing' }
DLComponent >> makesValues: anAtom [
	"Can the relation answer values that no fact had, because a block computes them?"

	^ (program relationNamed: anAtom relationName) makesValues
]

{ #category : 'updating' }
DLComponent >> mustBeginAgain [
	"An aggregate over a relation that changed can take back any fact."

	^ self computesAsAWhole or: [ self aggregatedRelations anySatisfy: [ :each | each change isEffective ] ]
]

{ #category : 'accessing' }
DLComponent >> ownPositionsIn: aClause [
	"The places of the atoms of my relations in the body."

	^ (1 to: aClause literals size) select: [ :each | self is: (aClause literals at: each) ownAtom: true ]
]

{ #category : 'planning' }
DLComponent >> plan [
	"Choose the plans, unless I have some for sizes that are not far from those of now."

	| now |
	now := self usedSize.
	(basePlans isNotNil and: [ now between: plannedSize // 4 and: plannedSize * 4 + 100 ]) ifTrue: [ ^ self ].
	plannedSize := now.
	basePlans := OrderedCollection new.
	loopPlans := OrderedCollection new.
	withdrawalPlans := nil.
	clauses do: [ :clause |
			| own |
			own := self ownPositionsIn: clause.
			own isEmpty
				ifTrue: [
						basePlans add: (self
								 planOf: clause
								 views: (Array new: clause literals size)
								 first: nil
								 sink: (program relationNamed: clause head relationName) table) ]
				ifFalse: [ own do: [ :each | self planLoop: clause from: each of: own ] ] ].
	subsumptions do: [ :each | each plan ]
]

{ #category : 'planning' }
DLComponent >> planAddition: aClause at: aPosition [
	"The solutions with a fact that is new at the position. For a negation, it is a fact that is gone, and that nothing else replaces."

	| literal literals views change sink |
	literal := aClause literals at: aPosition.
	literals := aClause literals.
	views := self viewsAfterFor: aClause.
	change := (self relationAt: aPosition of: aClause) change.
	literal isNegation
		ifTrue: [
				literals := { literal atom } , literals.
				views := { (DLWholeView on: change removed) } , views ]
		ifFalse: [ views at: aPosition put: (DLWholeView on: change added) ].
	sink := (program relationNamed: aClause head relationName) table.
	additionPlans add: (literal isNegation
			 ifTrue: [ views first ]
			 ifFalse: [ views at: aPosition ]) -> ((DLPlanner on: program)
			 plan: aClause
			 literals: literals
			 views: views
			 first: (literal isNegation
					  ifTrue: [ 1 ]
					  ifFalse: [ aPosition ])
			 sink: sink)
]

{ #category : 'planning' }
DLComponent >> planChanges [

	withdrawalPlans ifNotNil: [ ^ self ].
	withdrawalPlans := OrderedCollection new.
	followingPlans := OrderedCollection new.
	additionPlans := OrderedCollection new.
	derivationPlans := IdentityDictionary new.
	relations do: [ :each | derivationPlans at: each put: OrderedCollection new ].
	clauses do: [ :clause |
			(derivationPlans at: (program relationNamed: clause head relationName)) add:
				((DLPlanner on: program) planOneOf: clause views: (self viewsAfterFor: clause)).
			clause literals withIndexDo: [ :each :position |
					((each isAtom or: [ each isNegation ]) and: [ (self relationAt: position of: clause) isFixed not ]) ifTrue: [
							self planWithdrawal: clause at: position.
							(self is: each ownAtom: true) ifFalse: [ self planAddition: clause at: position ] ] ] ]
]

{ #category : 'planning' }
DLComponent >> planLoop: aClause from: aPosition of: somePositions [
	"The version of the clause that takes the last news at the position. The atoms before it take everything, the ones after it what was there before the news: so no solution is found twice."

	| views growth |
	views := Array new: aClause literals size.
	somePositions do: [ :each |
			growth := (self relationAt: each of: aClause) growth.
			views at: each put: (each < aPosition
					 ifTrue: [ growth all ]
					 ifFalse: [
							 each = aPosition
								 ifTrue: [ growth delta ]
								 ifFalse: [ growth earlier ] ]) ].
	loopPlans add: (views at: aPosition) -> (self
			 planOf: aClause
			 views: views
			 first: aPosition
			 sink: (self sinkOf: aClause))
]

{ #category : 'planning' }
DLComponent >> planOf: aClause views: someViews first: aPositionOrNil sink: aSink [

	^ (DLPlanner on: program)
		  plan: aClause
		  views: someViews
		  first: aPositionOrNil
		  sink: aSink
]

{ #category : 'planning' }
DLComponent >> planWithdrawal: aClause at: aPosition [
	"The solutions there were before the change, with a fact that is gone at the position. For a negation, it is a fact that is new."

	| literal literals views change sink |
	literal := aClause literals at: aPosition.
	views := self viewsBeforeFor: aClause.
	change := (self relationAt: aPosition of: aClause) change.
	sink := (program relationNamed: aClause head relationName) change.
	(self is: literal ownAtom: true) ifTrue: [
			views at: aPosition put: change growth delta.
			^ followingPlans add: change growth delta -> ((DLPlanner on: program)
					   plan: aClause
					   views: views
					   first: aPosition
					   sink: sink) ].
	literals := aClause literals copy.
	literal isNegation ifTrue: [ literals at: aPosition put: literal atom ].
	views at: aPosition put: (DLWholeView on: (literal isNegation
				  ifTrue: [ change added ]
				  ifFalse: [ change removed ])).
	withdrawalPlans add: (views at: aPosition) -> ((DLPlanner on: program)
			 plan: aClause
			 literals: literals
			 views: views
			 first: aPosition
			 sink: sink)
]

{ #category : 'printing' }
DLComponent >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	relations do: [ :each | aStream nextPutAll: each name ] separatedBy: [ aStream space ].
	aStream nextPut: $)
]

{ #category : 'updating' }
DLComponent >> putBack [
	"A fact that was taken out comes back when a rule gives it from the facts that were not."

	relations do: [ :relation |
			| plans |
			plans := derivationPlans at: relation.
			relation change withdrawn do: [ :tuple |
				(plans anySatisfy: [ :each | each runWith: tuple ]) ifTrue: [ relation table add: tuple ] ] ]
]

{ #category : 'computing' }
DLComponent >> reduceBase [
	"Before the first round, all the facts are there at once. The condition of a rule with `<=` can read any of my relations."

	subsumptions ifEmpty: [ ^ self ].
	relations do: [ :each | each table catchUp ].
	subsumptions do: [ :each | each reduceWhole ]
]

{ #category : 'evaluation' }
DLComponent >> reduceRound: someClauses [
	"Let the rules with `<=` choose among the new facts. Of those from clauses that may never end, only the ones that stay count."

	subsumptions do: [ :each |
			| kept |
			kept := each reduceRound.
			(someClauses anySatisfy: [ :clause | clause head relationName = each relation name ]) ifTrue: [ made := made + kept ] ]
]

{ #category : 'planning' }
DLComponent >> relationAt: aPosition of: aClause [
	"The relation of an atom or a negation of the body."

	| literal |
	literal := aClause literals at: aPosition.
	^ program relationNamed: (literal isNegation
			   ifTrue: [ literal atom ]
			   ifFalse: [ literal ]) relationName
]

{ #category : 'accessing' }
DLComponent >> relations [

	^ relations
]

{ #category : 'computing' }
DLComponent >> runRound [
	"The facts of the clauses that may never end are counted. The others give only so many facts, however many."

	| growing |
	growing := OrderedCollection new.
	loopPlans do: [ :each |
			each key isEmpty ifFalse: [
					| clause |
					clause := each value clause.
					(self growingClauses includes: clause)
						ifFalse: [ each value run ]
						ifTrue: [
								| count |
								count := self countFactsOf: each value.
								count > 0 ifTrue: [ growing addIfNotPresent: clause ].
								(program relationNamed: clause head relationName) subsumption ifNil: [ made := made + count ] ] ] ].
	self reduceRound: growing.
	(growing isEmpty or: [ made <= program growthLimit ]) ifFalse: [ self stopGrowthOf: growing ].
	subsumptions do: [ :each | each isInACircle ifTrue: [ self stopCircleOf: each clauses ] ]
]

{ #category : 'computing' }
DLComponent >> runThoseWithNews: somePlans [
	"Each is an association between a view and the plan that begins with it."

	somePlans do: [ :each | each key isEmpty ifFalse: [ each value run ] ]
]

{ #category : 'initialization' }
DLComponent >> setProgram: aProgram relations: someRelations clauses: someClauses [

	program := aProgram.
	relations := someRelations.
	clauses := someClauses reject: [ :each | each isSubsumption ].
	computed := false.
	relations do: [ :each | each component: self ].
	self setSubsumptions: (someClauses select: [ :each | each isSubsumption ])
]

{ #category : 'initialization' }
DLComponent >> setSubsumptions: someClauses [

	subsumptions := OrderedCollection new.
	relations do: [ :each |
			| own |
			own := someClauses select: [ :clause | clause head relationName = each name ].
			own ifNotEmpty: [
					each subsumption: (DLSubsumption
							 of: each
							 clauses: own
							 for: self
							 in: program).
					subsumptions add: each subsumption ] ]
]

{ #category : 'planning' }
DLComponent >> sinkOf: aClause [
	"What takes the facts of the clause during a round."

	| relation |
	relation := program relationNamed: aClause head relationName.
	^ relation subsumption ifNil: [ relation table ]
]

{ #category : 'computing' }
DLComponent >> spread [
	"Go on with the rounds until one finds nothing."

	self endRound.
	self isRecursive ifFalse: [ ^ self ].
	made := 0.
	[ self hasNews and: [ self hasEnough not ] ] whileTrue: [
			self runRound.
			self endRound ]
]

{ #category : 'computing' }
DLComponent >> stop: someClauses because: aString [

	| rules |
	rules := (someClauses collect: [ :each | each rule ]) removeDuplicates.
	DLGrowthError new
		rules: rules;
		signal: (String streamContents: [ :stream |
						 stream
							 nextPutAll: 'Stopped after more than ';
							 print: program growthLimit;
							 nextPutAll: aString;
							 nextPutAll: ' If this program ends, give it a higher limit with growthLimit:. The rules:'.
						 rules do: [ :each |
								 stream
									 space;
									 print: each ] ])
]

{ #category : 'computing' }
DLComponent >> stopCircleOf: someClauses [

	self
		stop: someClauses
		because:
		' facts were replaced through a rule with `<=`, most of them again and again. The condition may have a circle, and then this never ends.'
]

{ #category : 'computing' }
DLComponent >> stopGrowthOf: someClauses [

	self stop: someClauses because: ' facts from rules that make new values from their own facts, and that may never end.'
]

{ #category : 'updating' }
DLComponent >> update [
	"The components that I use are up to date, and the changes of their relations say what is different."

	self isTouched ifFalse: [ ^ self ].
	(self mustBeginAgain or: [
			 self planChanges.
			 self withdraw not ]) ifTrue: [ ^ self updateFromNothing ].
	self putBack.
	self runThoseWithNews: additionPlans.
	relations do: [ :each |
			each change arrived do: [ :tuple | each table add: tuple ].
			each growth beginAfter: each change old last ].
	self spread.
	relations do: [ :each | each change settle ]
]

{ #category : 'updating' }
DLComponent >> updateFromNothing [

	relations do: [ :each | each change withdrawAll ].
	self evaluate.
	relations do: [ :each | each change settle ]
]

{ #category : 'accessing' }
DLComponent >> usedRelations [
	"The relations of other components that my clauses read."

	| used |
	used := OrderedCollection new.
	clauses , (subsumptions flatCollect: [ :each | each clauses ]) do: [ :clause |
			clause nodesDo: [ :each |
					each isAtom ifTrue: [
							| relation |
							relation := program relationNamed: each relationName.
							(relations includes: relation) ifFalse: [ used addIfNotPresent: relation ] ] ] ].
	^ used
]

{ #category : 'planning' }
DLComponent >> usedSize [

	^ self usedRelations sum: [ :each | each cardinality ] ifEmpty: [ 0 ]
]

{ #category : 'planning' }
DLComponent >> viewsAfterFor: aClause [
	"The facts of mine that are still there, and the others as they are now."

	^ self viewsFor: aClause own: [ :change | change old ] others: [ :change | nil ]
]

{ #category : 'planning' }
DLComponent >> viewsBeforeFor: aClause [
	"What each literal saw before the change."

	^ self viewsFor: aClause own: [ :change | change old ] others: [ :change | change before ]
]

{ #category : 'planning' }
DLComponent >> viewsFor: aClause own: aBlock others: anotherBlock [

	^ (1 to: aClause literals size) collect: [ :position |
			  | literal |
			  literal := aClause literals at: position.
			  (literal isAtom or: [ literal isNegation ]) ifTrue: [
					  ((self is: literal ownAtom: true)
						   ifTrue: [ aBlock ]
						   ifFalse: [ anotherBlock ]) value: (self relationAt: position of: aClause) change ] ]
]

{ #category : 'updating' }
DLComponent >> withdraw [
	"Take out every fact that had a derivation with a fact that is gone. Answer false when it is half of all, or more: beginning again is then faster."

	relations do: [ :each | each change left do: [ :tuple | each change emit: tuple ] ].
	self runThoseWithNews: withdrawalPlans.
	[
		relations do: [ :each | each change growth advance ].
		relations anySatisfy: [ :each | each change growth hasNews ] ] whileTrue: [
			self withdrawsTooMuch ifTrue: [ ^ false ].
			self runThoseWithNews: followingPlans ].
	relations do: [ :each | each change takeOut ].
	^ true
]

{ #category : 'updating' }
DLComponent >> withdrawsTooMuch [

	| withdrawn |
	withdrawn := relations sum: [ :each | each change withdrawn count ].
	^ withdrawn > 1000 and: [ withdrawn * 2 > (relations sum: [ :each | each table count ]) ]
]
