"
I test what the panes of the inspector show, without a window.
"
Class {
	#name : 'DLInspectorTest',
	#superclass : 'TestCase',
	#instVars : [
		'program',
		'builder'
	],
	#category : 'Datalog-Inspector-Tests',
	#package : 'Datalog-Inspector-Tests'
}

{ #category : 'tests' }
DLInspectorTest >> rowsOf: aTable [

	^ aTable items collect: [ :item | aTable columns collect: [ :column | column evaluation value: item ] as: Array ] as: Array
]

{ #category : 'running' }
DLInspectorTest >> setUp [

	super setUp.
	builder := SpPresenter new.
	program := DLProgram fromString: '
.decl sends(from: symbol, to: symbol)
.decl reaches(from: symbol, to: symbol)
sends("start", "run"). sends("run", "stop").
reaches(a, b) :- sends(a, b).
reaches(a, c) :- reaches(a, b), sends(b, c).
'
]

{ #category : 'tests' }
DLInspectorTest >> testFacts [

	| pane |
	pane := (program relationNamed: 'reaches') inspectionFacts: builder.
	self assertCollection: pane facts items hasSameElements: #( #( 'start' 'run' ) #( 'run' 'stop' ) #( 'start' 'stop' ) ).
	self assert: pane why text equals: ''.
	pane explain: #( 'start' 'stop' ).
	self assert: (pane why text beginsWith: 'reaches("start", "stop")')
]

{ #category : 'tests' }
DLInspectorTest >> testFactsThatCannotBeListed [

	| parent pane |
	parent := program computedRelation: 'parent' columns: #( class parent ).
	parent from: #( class ) by: [ :class | { class superclass } ].
	pane := parent inspectionFacts: builder.
	self assertEmpty: pane facts items.
	self deny: pane why text isEmpty.
	self assert: parent sizeNow equals: 'from a block'
]

{ #category : 'tests' }
DLInspectorTest >> testPlan [

	self assert: (program inspectionPlan: builder) text equals: program explain
]

{ #category : 'tests' }
DLInspectorTest >> testPlanOfAWrongProgram [

	program addString: 'reaches(a, b) :- sends(a, a).'.
	self assert: ((program inspectionPlan: builder) text includesSubstring: 'Nothing gives a value to b')
]

{ #category : 'tests' }
DLInspectorTest >> testProof [

	| proof tree |
	proof := program why: 'reaches("start", "stop")'.
	tree := proof inspectionProof: builder.
	self assert: tree roots asArray equals: { proof }.
	self assert: (tree children value: proof) size equals: 2.
	self assert: (proof inspectionText: builder) text equals: proof text
]

{ #category : 'tests' }
DLInspectorTest >> testRecordsAndInstances [
	"The panes name an instance and write a record as the program does."

	| shapes pane |
	program := DLProgram fromString: '
.type Shape = Circle { r: number } | Square { side: number }
.comp Kept<T> {
.decl best(shape: T, cost: number)
best(x, a) <= best(x, b) :- b < a.
}
.init k = Kept<Shape>
k.best($Circle(1), 5). k.best($Square(2), 7). k.best($Circle(1), 3).
'.
	program compute.
	self assert: (self rowsOf: (program inspectionRelations: builder)) equals: #( #( 'k.best' 'shape, cost' '2' ) ).
	self assert: (program inspectionRules: builder) text equals: 'k.best(x, a) <= k.best(x, b) :- b < a.'.
	shapes := program relationNamed: 'k.best'.
	pane := shapes inspectionFacts: builder.
	self assertCollection: (self rowsOf: pane facts) hasSameElements: #( #( '$Circle(1)' '3' ) #( '$Square(2)' '7' ) ).
	pane explain: shapes asArray first.
	self assert: (pane why text endsWith: ': given')
]

{ #category : 'tests' }
DLInspectorTest >> testRelations [
	"Nothing is computed to show them."

	self
		assert: (self rowsOf: (program inspectionRelations: builder))
		equals: #( #( 'sends' 'from, to' '2' ) #( 'reaches' 'from, to' 'not computed yet' ) ).
	program compute.
	self assert: (self rowsOf: (program inspectionRelations: builder)) last last equals: '3'
]

{ #category : 'tests' }
DLInspectorTest >> testRulesOfARelation [

	self assert: ((program relationNamed: 'reaches') inspectionRules: builder) text lines size equals: 2.
	self assert: ((program relationNamed: 'sends') inspectionRules: builder) text equals: ''
]

{ #category : 'tests' }
DLInspectorTest >> testRulesOfTheProgram [

	self assert: (program inspectionRules: builder) text lines last equals: 'reaches(a, c) :- reaches(a, b), sends(b, c).'
]
