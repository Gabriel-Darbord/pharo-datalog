"
I am a relation whose facts come from somewhere else than the program: nobody adds a fact to me or removes one, and no rule gives me one.

What I found out once, I keep until `program refresh`. So all the rules see the same facts, even when the objects of the image change in the meantime.
"
Class {
	#name : 'DLFixedRelation',
	#superclass : 'DLRelation',
	#category : 'Datalog-Core-Relations',
	#package : 'Datalog-Core',
	#tag : 'Relations'
}

{ #category : 'facts' }
DLFixedRelation >> add: aFact [

	self refuseToChange
]

{ #category : 'facts' }
DLFixedRelation >> addTuple: anArray [

	self refuseToChange
]

{ #category : 'evaluation' }
DLFixedRelation >> forgetAnswers [
	"What I know does not depend on the rules."

	component := nil.
	table == given ifFalse: [ self setTable: given ]
]

{ #category : 'testing' }
DLFixedRelation >> isFixed [

	^ true
]

{ #category : 'private' }
DLFixedRelation >> refresh [

	self subclassResponsibility
]

{ #category : 'adding' }
DLFixedRelation >> refuseToChange [

	DLError signal: 'The facts of ' , name , ' come from somewhere else, and cannot be added or removed here'
]

{ #category : 'facts' }
DLFixedRelation >> remove: aFact [

	self refuseToChange
]
