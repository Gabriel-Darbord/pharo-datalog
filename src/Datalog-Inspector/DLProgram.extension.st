Extension { #name : 'DLProgram' }

{ #category : '*Datalog-Inspector' }
DLProgram >> inspectionPlan: aBuilder [

	<inspectorPresentationOrder: 20 title: 'Plan'>
	^ aBuilder newText
		  text: ([ self explain ]
				   on: DLError
				   do: [ :error | error messageText ]);
		  beNotEditable;
		  yourself
]

{ #category : '*Datalog-Inspector' }
DLProgram >> inspectionRelations: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Relations'>
	^ aBuilder newTable
		  beResizable;
		  addColumn: ((SpStringTableColumn title: 'Relation' evaluated: [ :each | each name ])
				   beSortable;
				   yourself);
		  addColumn:
		  (SpStringTableColumn title: 'Columns' evaluated: [ :each | ', ' join: (each columns collect: [ :column | column name ]) ]);
		  addColumn: (SpStringTableColumn title: 'Facts' evaluated: [ :each | each sizeNow ]);
		  items: self relations asOrderedCollection;
		  yourself
]

{ #category : '*Datalog-Inspector' }
DLProgram >> inspectionRules: aBuilder [

	<inspectorPresentationOrder: 10 title: 'Rules'>
	^ aBuilder newText
		  text: (String cr join: (rules collect: [ :each | each printString ]));
		  beNotEditable;
		  yourself
]
