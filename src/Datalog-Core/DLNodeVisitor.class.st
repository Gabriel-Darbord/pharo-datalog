"
I do something with some kinds of nodes. A node calls the message for its kind when it gets #accept:, and I do nothing for the kinds that my subclasses leave out.
"
Class {
	#name : 'DLNodeVisitor',
	#superclass : 'Object',
	#category : 'Datalog-Core-Analysis',
	#package : 'Datalog-Core',
	#tag : 'Analysis'
}

{ #category : 'visiting' }
DLNodeVisitor >> visitAggregate: anAggregate [

	
]

{ #category : 'visiting' }
DLNodeVisitor >> visitAtom: anAtom [

	
]

{ #category : 'visiting' }
DLNodeVisitor >> visitBranch: aBranchTerm [

	
]

{ #category : 'visiting' }
DLNodeVisitor >> visitCall: aCall [

	
]

{ #category : 'visiting' }
DLNodeVisitor >> visitCast: aCast [

	
]

{ #category : 'visiting' }
DLNodeVisitor >> visitComparison: aComparison [

	
]

{ #category : 'visiting' }
DLNodeVisitor >> visitConstant: aConstant [

	
]

{ #category : 'visiting' }
DLNodeVisitor >> visitCounter: aCounter [

	
]

{ #category : 'visiting' }
DLNodeVisitor >> visitIteration: anIteration [

	
]

{ #category : 'visiting' }
DLNodeVisitor >> visitNegation: aNegation [

	
]

{ #category : 'visiting' }
DLNodeVisitor >> visitNil: aNil [

	
]

{ #category : 'visiting' }
DLNodeVisitor >> visitRecord: aRecordTerm [

	
]

{ #category : 'visiting' }
DLNodeVisitor >> visitVariable: aVariable [

	
]
