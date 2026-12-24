Extension { #name : 'DLProof' }

{ #category : '*Datalog-Inspector' }
DLProof >> inspectionProof: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Proof'>
	^ aBuilder newTreeTable
		  beResizable;
		  addColumn: (SpStringTableColumn title: 'Fact' evaluated: [ :each | (each relation @ each fact) printString ]);
		  addColumn:
			  (SpStringTableColumn
				   title: 'From'
				   evaluated: [ :each | each clause ifNil: [ each origin ] ifNotNil: [ each rule printString ] ]);
		  roots: { self };
		  children: [ :each | each premises ];
		  expandRoots;
		  yourself
]

{ #category : '*Datalog-Inspector' }
DLProof >> inspectionText: aBuilder [

	<inspectorPresentationOrder: 10 title: 'Text'>
	^ aBuilder newText
		  text: self text;
		  beNotEditable;
		  yourself
]
