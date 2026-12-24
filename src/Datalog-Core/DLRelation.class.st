"
I am a relation: a name, columns, and facts. A fact is an Array with a value for each column.

	| program parent |
	program := DLProgram new.
	parent := program relation: 'parent' columns: #( child parent ).
	parent add: #( 'Bart' 'Homer' ).
	parent asArray

Some of my facts are given, the others follow from rules. #given holds the first, and #table holds all of them. It is the same object when no rule gives me facts.

I compare values with = and hash, as a Set does. An object that changes its hash while it is in me is lost in the same way: I still list it, but a rule that looks for it does not find it. `program refresh` puts everything in its place again.

A fact that is added or removed after an answer was computed waits in #pending. The next question brings everything up to date.
"
Class {
	#name : 'DLRelation',
	#superclass : 'Object',
	#instVars : [
		'program',
		'name',
		'columns',
		'qualifiers',
		'place',
		'given',
		'table',
		'view',
		'pending',
		'change',
		'growth',
		'component',
		'sizeLimit',
		'kinds',
		'neededColumns',
		'missing',
		'choices',
		'subsumption'
	],
	#category : 'Datalog-Core-Relations',
	#package : 'Datalog-Core',
	#tag : 'Relations'
}

{ #category : 'instance creation' }
DLRelation class >> named: aString columns: someColumns in: aProgram [
	"A column is a name, or an association between a name and the name of a type."

	^ self named: aString madeOf: (someColumns collect: [ :each | DLColumn from: each ] as: Array) in: aProgram
]

{ #category : 'instance creation' }
DLRelation class >> named: aString madeOf: someColumns in: aProgram [

	^ self new setProgram: aProgram name: aString asString columns: someColumns asArray
]

{ #category : 'rules' }
DLRelation >> @ someObjects [
	"Answer an atom for a rule: variables, `DLTerm any`, and any other object for a value."

	^ DLAtom relation: name arguments: someObjects
]

{ #category : 'facts' }
DLRelation >> add: aFact [
	"The fact is a collection with a value for each column."

	self addTuple: (self tupleFrom: aFact).
	^ aFact
]

{ #category : 'facts' }
DLRelation >> addAll: someFacts [

	someFacts do: [ :each | self add: each ].
	^ someFacts
]

{ #category : 'choice' }
DLRelation >> addChoice: someStrings [

	choices := choices copyWith: someStrings asArray
]

{ #category : 'accessing' }
DLRelation >> addQualifier: aString [

	qualifiers := qualifiers copyWith: aString
]

{ #category : 'facts' }
DLRelation >> addTuple: anArray [
	"The values are already in the form that the types of the columns ask for, and nobody else changes the Array."

	program isPrepared
		ifTrue: [ pending at: anArray put: true ]
		ifFalse: [ given add: anArray ]
]

{ #category : 'accessing' }
DLRelation >> arity [

	^ columns size
]

{ #category : 'answers' }
DLRelation >> asArray [
	"Answer the facts, in no order that you can rely on."

	self bringUpToDate.
	^ table asArray
]

{ #category : 'evaluation' }
DLRelation >> beginAgain [
	"The first facts of the evaluation are the given ones."

	table reset.
	given do: [ :each | table add: each ].
	growth beginAfter: 0.
	subsumption ifNotNil: [ subsumption beginAgain ]
]

{ #category : 'answers' }
DLRelation >> bringUpToDate [

	program computeRelation: self
]

{ #category : 'planning' }
DLRelation >> cardinality [
	"The number of my facts now, without computing any."

	^ table count
]

{ #category : 'evaluation' }
DLRelation >> change [

	^ change
]

{ #category : 'choice' }
DLRelation >> choices [
	"The names of the columns of each key."

	^ choices
]

{ #category : 'choice' }
DLRelation >> choices: someArrays [

	choices := someArrays
]

{ #category : 'answers' }
DLRelation >> collect: aBlock [

	| answers |
	answers := OrderedCollection new.
	self do: [ :each | answers add: (aBlock value: each) ].
	^ answers
]

{ #category : 'accessing' }
DLRelation >> columns [

	^ columns
]

{ #category : 'evaluation' }
DLRelation >> compact [

	table hasManyHoles ifTrue: [ table compact ].
	given hasManyHoles ifTrue: [ given compact ]
]

{ #category : 'evaluation' }
DLRelation >> component [

	^ component
]

{ #category : 'evaluation' }
DLRelation >> component: aComponent [
	"Rules give me facts: keep them apart from the given ones."

	component := aComponent.
	self setTable: self newTable
]

{ #category : 'copying' }
DLRelation >> copyIn: aProgram [
	"Answer the same relation, with its given facts, for another program."

	| copy |
	copy := self copy.
	copy setProgram: aProgram name: name columns: columns.
	copy
		qualifiers: qualifiers;
		choices: choices.
	self givenDo: [ :each | copy given add: each ].
	^ copy
]

{ #category : 'answers' }
DLRelation >> do: aBlock [
	"Give each fact, in no order that you can rely on."

	self bringUpToDate.
	table do: aBlock
]

{ #category : 'planning' }
DLRelation >> expectedSize [
	"What the planner takes for my size as long as I am not computed: I may be large."

	^ 100000
]

{ #category : 'testing' }
DLRelation >> fixedStorage [
	"The word after my columns that keeps a rule with `<=` from taking facts away, or nil."

	^ qualifiers detect: [ :each | #( 'eqrel' 'brie' 'btree' ) includes: each ] ifNone: [ nil ]
]

{ #category : 'evaluation' }
DLRelation >> forgetAnswers [
	"Keep only the given facts."

	pending keysAndValuesDo: [ :tuple :isAdded |
			isAdded
				ifTrue: [ given add: tuple ]
				ifFalse: [ given remove: tuple ] ].
	pending removeAll.
	component := nil.
	subsumption := nil.
	self setTable: given
]

{ #category : 'accessing' }
DLRelation >> forgetKinds [

	kinds := nil
]

{ #category : 'evaluation' }
DLRelation >> given [

	^ given
]

{ #category : 'facts' }
DLRelation >> givenDo: aBlock [
	"The facts that were given, without those that only rules give."

	given do: [ :each | (pending at: each ifAbsent: [ true ]) ifTrue: [ aBlock value: each ] ].
	pending keysAndValuesDo: [ :tuple :isAdded | (isAdded and: [ (given includes: tuple) not ]) ifTrue: [ aBlock value: tuple ] ]
]

{ #category : 'copying' }
DLRelation >> givenIn: aProgram named: aString [
	"Answer a relation with only my given facts, which it shares with me."

	| copy |
	copy := DLRelation named: aString madeOf: columns in: aProgram.
	copy shareTable: given.
	^ copy
]

{ #category : 'evaluation' }
DLRelation >> growth [

	^ growth
]

{ #category : 'choice' }
DLRelation >> hasChoice [
	"Do I keep only one fact for each value of some columns?"

	^ choices isNotEmpty
]

{ #category : 'evaluation' }
DLRelation >> hasPending [

	^ pending isNotEmpty
]

{ #category : 'evaluation' }
DLRelation >> history [
	"The table with every fact that a rule could read during the evaluation, with those that a better one replaced."

	^ subsumption ifNil: [ table ] ifNotNil: [ subsumption history ]
]

{ #category : 'answers' }
DLRelation >> includes: aFact [

	self bringUpToDate.
	^ table includes: (self tupleFrom: aFact)
]

{ #category : 'testing' }
DLRelation >> isAskedValues [

	^ false
]

{ #category : 'testing' }
DLRelation >> isDelta [
	"Do I tell the rounds of another relation?"

	^ false
]

{ #category : 'testing' }
DLRelation >> isDerived [
	"Do rules give me facts?"

	^ component isNotNil
]

{ #category : 'answers' }
DLRelation >> isEmpty [

	^ self size = 0
]

{ #category : 'testing' }
DLRelation >> isEquivalence [

	^ qualifiers includes: 'eqrel'
]

{ #category : 'testing' }
DLRelation >> isFixed [
	"Do my facts stay the same until the program is refreshed?"

	^ false
]

{ #category : 'testing' }
DLRelation >> isInline [
	"Can my rules take the place of my name?"

	^ (qualifiers includes: 'inline') and: [ (qualifiers includes: 'no_inline') not ]
]

{ #category : 'testing' }
DLRelation >> isListable [
	"Can I give all my facts without being asked for a value?"

	^ true
]

{ #category : 'answers' }
DLRelation >> isNotEmpty [

	^ self isEmpty not
]

{ #category : 'planning' }
DLRelation >> isReadyWith: someColumns [
	"Can I be read when only these columns are known? Mostly yes: I have my facts. But my rules may need a value that only a question gives."

	^ neededColumns isNil or: [ someColumns includesAll: neededColumns ]
]

{ #category : 'accessing' }
DLRelation >> kinds [
	"For each column #number, #unsigned, #float, #symbol, or nil when it takes any object."

	^ kinds ifNil: [ kinds := columns collect: [ :each | program types kindOf: each typeName ] ]
]

{ #category : 'testing' }
DLRelation >> makesValues [
	"Can a rule find values here that were nowhere before?"

	^ false
]

{ #category : 'planning' }
DLRelation >> matchesFor: someColumns [
	"About how many facts have given values in the columns."

	^ (self isDerived and: [ component isComputed not ])
		  ifTrue: [ self expectedSize raisedTo: 1.0 - (someColumns size / (self arity max: 1)) ]
		  ifFalse: [ table matchesFor: someColumns ]
]

{ #category : 'accessing' }
DLRelation >> name [

	^ name
]

{ #category : 'planning' }
DLRelation >> need: someColumns because: someProblems [
	"My rules can be used only when these columns are known. The problems say why."

	neededColumns := (neededColumns ifNil: [ #(  ) ]) union: someColumns.
	missing := (missing ifNil: [ #(  ) ]) , someProblems
]

{ #category : 'planning' }
DLRelation >> needNothing [

	neededColumns := nil.
	missing := nil
]

{ #category : 'planning' }
DLRelation >> needs [
	"Say which values make me ready."

	^ 'its rules begin from ' , (' and ' join: (neededColumns collect: [ :each | (columns at: each) name ]))
]

{ #category : 'testing' }
DLRelation >> needsTypes [
	"Is a column without a type one that takes any object, so that nothing can be said about types?"

	^ true
]

{ #category : 'evaluation' }
DLRelation >> newTable [

	^ self hasChoice
		  ifFalse: [ DLTable arity: self arity ]
		  ifTrue: [
				  DLChoiceTable
					  arity: self arity
					  keys: (choices collect: [ :names | (1 to: self arity) select: [ :each | names includes: (columns at: each) name ] ]) ]
]

{ #category : 'evaluation' }
DLRelation >> noteRound: anInteger [
	"The round is over."

	
]

{ #category : 'choice' }
DLRelation >> oneFactFor: someNames [
	"Keep only one fact for each value of these columns, the first that comes. After `advisor oneFactFor: #( student )`, a student has one advisor, and you cannot rely on which one. With several keys, a fact needs a new value for each.

	This holds for the given facts too."

	self isFixed ifTrue: [
		DLError signal: 'The facts of ' , name , ' come from somewhere else: a rule can choose among them for another relation' ].
	program forgetAnswers.
	self addChoice: (someNames collect: [ :each | each asString ])
]

{ #category : 'explaining' }
DLRelation >> originOfFacts [

	^ 'given'
]

{ #category : 'accessing' }
DLRelation >> place [

	^ place
]

{ #category : 'accessing' }
DLRelation >> place: aPlace [

	place := aPlace
]

{ #category : 'printing' }
DLRelation >> printOn: aStream [

	aStream
		nextPutAll: name;
		nextPut: $(.
	columns do: [ :each | aStream print: each ] separatedBy: [ aStream nextPutAll: ', ' ].
	aStream nextPut: $)
]

{ #category : 'accessing' }
DLRelation >> program [

	^ program
]

{ #category : 'accessing' }
DLRelation >> qualifiers: someStrings [

	qualifiers := someStrings
]

{ #category : 'private' }
DLRelation >> refresh [
	"The values may have another hash now: put each fact in its place again."

	| facts |
	facts := given asArray.
	given := DLTable arity: self arity.
	given addAll: facts.
	self setTable: given
]

{ #category : 'facts' }
DLRelation >> refuse: aFact because: aString [
	"The text of the fact is cut: it can be long, and an Array in itself has no end."

	DLError signal: (String streamContents: [ :stream |
				 stream
					 nextPutAll: (aFact printStringLimitedTo: 200);
					 nextPutAll: ' is not a fact of ';
					 print: self;
					 nextPutAll: ': ';
					 nextPutAll: aString ])
]

{ #category : 'facts' }
DLRelation >> remove: aFact [
	"Take a given fact back. When a rule gives the fact too, it stays. It is no error when the fact was not given."

	| tuple |
	tuple := self tupleFrom: aFact.
	program isPrepared
		ifTrue: [ pending at: tuple put: false ]
		ifFalse: [ given remove: tuple ].
	^ aFact
]

{ #category : 'facts' }
DLRelation >> removeAll: someFacts [

	someFacts do: [ :each | self remove: each ].
	^ someFacts
]

{ #category : 'initialization' }
DLRelation >> setProgram: aProgram name: aString columns: someColumns [

	program := aProgram.
	name := aString.
	columns := someColumns.
	kinds := nil.
	qualifiers := #(  ).
	choices := #(  ).
	pending := Dictionary new.
	given := DLTable arity: columns size.
	self forgetAnswers
]

{ #category : 'initialization' }
DLRelation >> setSizeLimit: anInteger [

	sizeLimit := anInteger
]

{ #category : 'evaluation' }
DLRelation >> setTable: aTable [

	table := aTable.
	view := DLWholeView on: table.
	growth := DLGrowth on: table.
	change := DLChange of: self
]

{ #category : 'evaluation' }
DLRelation >> shareTable: aTable [

	given := aTable.
	self setTable: aTable
]

{ #category : 'accessing' }
DLRelation >> size [

	self bringUpToDate.
	^ table count
]

{ #category : 'accessing' }
DLRelation >> sizeLimit [
	"The number of facts that is enough, or nil."

	^ sizeLimit
]

{ #category : 'accessing' }
DLRelation >> sizeLimit: anInteger [
	"The rounds stop when I have so many facts. The answer is then a part of the whole one."

	self setSizeLimit: anInteger.
	program forgetAnswers
]

{ #category : 'planning' }
DLRelation >> stepOn: aView known: someColumns keys: someExpressions [

	someColumns size = self arity ifTrue: [
			^ DLMember new
				  view: aView;
				  keys: someExpressions;
				  yourself ].
	someColumns ifEmpty: [
			^ DLScan new
				  view: aView;
				  yourself ].
	^ DLLookup new
		  view: aView;
		  index: (aView table indexOn: someColumns) keys: someExpressions;
		  yourself
]

{ #category : 'planning' }
DLRelation >> stepsOn: aViewOrNil known: someColumns keys: someExpressions once: aBoolean do: aBlock [
	"Answer the step that finds my facts with these values in the known columns. The block completes each step made: there is one for each part of the view."

	| steps |
	steps := (aViewOrNil ifNil: [ view ]) parts collect: [ :part |
			         | step |
			         step := self stepOn: part known: someColumns keys: someExpressions.
			         aBlock value: step.
			         step ].
	^ steps size = 1
		  ifTrue: [ steps first ]
		  ifFalse: [
				  DLEither new
					  steps: steps once: aBoolean;
					  yourself ]
]

{ #category : 'planning' }
DLRelation >> stopWhenWaiting [

	missing ifNotNil: [ DLProgramError signalProblems: missing ]
]

{ #category : 'evaluation' }
DLRelation >> subsumption [
	"What keeps only my best facts, or nil."

	^ subsumption
]

{ #category : 'evaluation' }
DLRelation >> subsumption: aSubsumption [

	subsumption := aSubsumption
]

{ #category : 'evaluation' }
DLRelation >> table [

	^ table
]

{ #category : 'evaluation' }
DLRelation >> takePending [
	"Tell my change what was given and taken back since the last answer."

	pending ifEmpty: [ ^ self ].
	pending keysAndValuesDo: [ :tuple :isAdded |
			self isDerived
				ifFalse: [
						isAdded
							ifTrue: [ change add: tuple ]
							ifFalse: [ change remove: tuple ] ]
				ifTrue: [
						isAdded
							ifTrue: [ (given add: tuple) ifTrue: [ change arrived add: tuple ] ]
							ifFalse: [ (given remove: tuple) ifTrue: [ change left add: tuple ] ] ] ].
	pending removeAll.
	table catchUp.
	change catchUp
]

{ #category : 'evaluation' }
DLRelation >> trim [
	"No more facts are expected soon."

	table trim.
	given trim
]

{ #category : 'facts' }
DLRelation >> tupleFrom: aFact [
	"A copy: what happens to the collection later does not change the fact."

	| tuple |
	(aFact isCollection and: [ aFact isString not and: [ aFact size = self arity ] ]) ifFalse: [
		self refuse: aFact because: 'it needs a collection of ' , self arity printString , ' values' ].
	tuple := Array withAll: aFact.
	1 to: tuple size do: [ :each |
			tuple at: each put: ((program arithmeticFor: (self kinds at: each))
					 stored: (tuple at: each)
					 ifNot: [
					 self
						 refuse: aFact
						 because: ((tuple at: each) printStringLimitedTo: 200) , ' is no value for ' , (columns at: each) printString ]) ].
	^ tuple
]

{ #category : 'planning' }
DLRelation >> waitsForAQuestion [

	^ missing isNotNil
]

{ #category : 'accessing' }
DLRelation >> whole [
	"The relation of the program that I am a part of, for a question."

	^ self
]

{ #category : 'explaining' }
DLRelation >> why: aFact [
	"Answer a proof of the fact, which must be one of my answers."

	| atom |
	atom := DLAtom relation: name arguments: (self tupleFrom: aFact).
	^ (DLQuery to: program literal: atom names: #(  )) why
]
