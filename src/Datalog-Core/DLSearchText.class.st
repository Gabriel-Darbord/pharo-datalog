"
I check that a string contains another one, as `contains(""log"", x)` does.
"
Class {
	#name : 'DLSearchText',
	#superclass : 'DLStep',
	#instVars : [
		'left',
		'right',
		'expected',
		'matchers'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'evaluating' }
DLSearchText >> is: aString in: aText [

	^ aString isEmpty or: [ aText includesSubstring: aString ]
]

{ #category : 'initialization' }
DLSearchText >> left: anExpression right: anotherExpression expected: aBoolean [

	left := anExpression.
	right := anotherExpression.
	expected := aBoolean
]

{ #category : 'evaluating' }
DLSearchText >> run: aFrame [

	^ (self is: (left valueIn: aFrame) in: (right valueIn: aFrame)) == expected and: [ next run: aFrame ]
]
