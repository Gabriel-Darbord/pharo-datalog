"
I check that the whole of a string follows a regular expression, as `match(""a.*"", x)` does. I keep the expressions that I have read.
"
Class {
	#name : 'DLMatchText',
	#superclass : 'DLSearchText',
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'initialization' }
DLMatchText >> initialize [

	super initialize.
	matchers := Dictionary new
]

{ #category : 'evaluating' }
DLMatchText >> is: aString in: aText [

	^ (matchers at: aString ifAbsentPut: [ self matcherFor: aString ]) matches: aText
]

{ #category : 'evaluating' }
DLMatchText >> matcherFor: aString [

	^ [ aString asRegex ]
		  on: RegexError
		  do: [ :error | DLEvaluationError signal: aString printString , ' is not a regular expression: ' , error messageText ]
]
