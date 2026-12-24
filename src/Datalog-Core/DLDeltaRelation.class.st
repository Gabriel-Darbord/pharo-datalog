"
I tell in which round each fact of another relation came:

	.decl news = debug_delta(path)

I have the columns of `path`, and one more for the number of the round. Round 0 has the given facts, and those of the rules that do not depend on themselves. I am there to look at how a program computes: no rule gives me facts.
"
Class {
	#name : 'DLDeltaRelation',
	#superclass : 'DLRelation',
	#instVars : [
		'sourceName'
	],
	#category : 'Datalog-Core-Relations',
	#package : 'Datalog-Core',
	#tag : 'Relations'
}

{ #category : 'facts' }
DLDeltaRelation >> addTuple: anArray [

	self refuse: anArray because: 'the facts are those of ' , sourceName , ', with their round'
]

{ #category : 'testing' }
DLDeltaRelation >> isDelta [

	^ true
]

{ #category : 'evaluation' }
DLDeltaRelation >> noteRound: anInteger [

	(program relationNamed: sourceName) growth delta do: [ :each | table add: (each copyWith: anInteger) ]
]

{ #category : 'explaining' }
DLDeltaRelation >> originOfFacts [

	^ 'a round of ' , sourceName
]

{ #category : 'accessing' }
DLDeltaRelation >> sourceName [

	^ sourceName
]

{ #category : 'initialization' }
DLDeltaRelation >> sourceName: aString [

	sourceName := aString
]
