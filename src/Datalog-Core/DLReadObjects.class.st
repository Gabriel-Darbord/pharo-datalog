"
I read the objects of a collection, and take from each only the values that the rule uses. No tuple is made.

When the object itself is known, I look at this one only.
"
Class {
	#name : 'DLReadObjects',
	#superclass : 'DLAtomStep',
	#instVars : [
		'relation',
		'objectKey',
		'tests'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLReadObjects >> relation: aRelation known: someColumns keys: someExpressions [

	| place |
	relation := aRelation.
	place := someColumns indexOf: relation objectColumn.
	place = 0 ifFalse: [ objectKey := someExpressions at: place ].
	tests := OrderedCollection new.
	someColumns withIndexDo: [ :each :index | index = place ifFalse: [ tests add: each -> (someExpressions at: index) ] ]
]

{ #category : 'evaluating' }
DLReadObjects >> run: aFrame [

	| found object |
	objectKey ifNotNil: [
			object := objectKey valueIn: aFrame.
			^ (relation objects includes: object) and: [ (self take: object into: aFrame) and: [ next run: aFrame ] ] ].
	found := false.
	relation objects do: [ :each |
			(self take: each into: aFrame) ifTrue: [
					(next run: aFrame)
						ifTrue: [
								(once or: [ single ]) ifTrue: [ ^ true ].
								found := true ]
						ifFalse: [ single ifTrue: [ ^ false ] ] ] ].
	^ found
]

{ #category : 'evaluating' }
DLReadObjects >> take: anObject into: aFrame [

	tests do: [ :each | (relation value: each key of: anObject) = (each value valueIn: aFrame) ifFalse: [ ^ false ] ].
	pairs do: [ :each | (relation value: each key of: anObject) = (relation value: each value of: anObject) ifFalse: [ ^ false ] ].
	1 to: columns size do: [ :each | aFrame at: (registers at: each) put: (relation value: (columns at: each) of: anObject) ].
	^ true
]

{ #category : 'printing' }
DLReadObjects >> way [

	^ objectKey
		  ifNil: [ 'read the objects of' ]
		  ifNotNil: [ 'take the object of' ]
]
