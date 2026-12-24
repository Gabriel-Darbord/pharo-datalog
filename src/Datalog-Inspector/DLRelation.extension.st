Extension { #name : 'DLRelation' }

{ #category : '*Datalog-Inspector' }
DLRelation >> inspectionFacts: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Facts'>
	^ aBuilder instantiate: DLFactsPresenter on: self
]

{ #category : '*Datalog-Inspector' }
DLRelation >> inspectionRules: aBuilder [

	<inspectorPresentationOrder: 10 title: 'Rules'>
	^ aBuilder newText
		  text: (String cr join: (self rules collect: [ :each | each printString ]));
		  beNotEditable;
		  yourself
]

{ #category : '*Datalog-Inspector' }
DLRelation >> rules [
	"Those that give me facts."

	^ program rules select: [ :each | each heads anySatisfy: [ :head | head relationName = name ] ]
]

{ #category : '*Datalog-Inspector' }
DLRelation >> sizeNow [
	"The number of my facts as a text, without computing any."

	(self rules isNotEmpty and: [ component isNil or: [ component isComputed not ] ]) ifTrue: [ ^ 'not computed yet' ].
	^ self cardinality printString
]
