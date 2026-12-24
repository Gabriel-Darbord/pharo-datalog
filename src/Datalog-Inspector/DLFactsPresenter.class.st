"
I show the facts of a relation, one row for each, and under them why the selected one is there.

	| program p |
	program := DLProgram new.
	p := program relation: 'p' columns: #( x y ).
	p add: #( 1 2 ).
	DLFactsPresenter on: p

I am the pane ""Facts"" of the inspector on a relation.
"
Class {
	#name : 'DLFactsPresenter',
	#superclass : 'SpPresenterWithModel',
	#instVars : [
		'facts',
		'why'
	],
	#category : 'Datalog-Inspector',
	#package : 'Datalog-Inspector'
}

{ #category : 'layout' }
DLFactsPresenter >> defaultLayout [

	^ SpPanedLayout newTopToBottom
		  positionOfSlider: 0.7;
		  add: facts;
		  add: why;
		  yourself
]

{ #category : 'updating' }
DLFactsPresenter >> explain: aFactOrNil [

	why text: (aFactOrNil ifNil: [ '' ] ifNotNil: [ (self model why: aFactOrNil) text ])
]

{ #category : 'accessing' }
DLFactsPresenter >> facts [

	^ facts
]

{ #category : 'initialization' }
DLFactsPresenter >> initializePresenters [

	facts := self newTable.
	why := self newText.
	facts
		beResizable;
		whenSelectionChangedDo: [ :selection | self explain: selection selectedItem ].
	why beNotEditable
]

{ #category : 'updating' }
DLFactsPresenter >> updatePresenter [
	"A relation that blocks compute may have no list of facts. Say so, in the place of an error."

	self model ifNil: [ ^ self ].
	self model columns withIndexDo: [ :column :index |
			facts addColumn: ((SpStringTableColumn title: column name evaluated: [ :fact | (fact at: index) printString ])
					 beSortable;
					 yourself) ].
	[ facts items: self model asArray ]
		on: DLError
		do: [ :error | why text: error messageText ]
]

{ #category : 'accessing' }
DLFactsPresenter >> why [

	^ why
]
