"
I am the relation `?` of a question, with a column for each variable that is asked for. Nobody says the types of these columns: they are the ones of the values that I get.
"
Class {
	#name : 'DLAnswer',
	#superclass : 'DLRelation',
	#category : 'Datalog-Core-Relations',
	#package : 'Datalog-Core',
	#tag : 'Relations'
}

{ #category : 'testing' }
DLAnswer >> needsTypes [

	^ false
]
