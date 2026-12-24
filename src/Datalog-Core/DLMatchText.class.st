"
I check that the whole of a string follows a regular expression, as `match(""a.*"", x)` does. I keep the expressions that I have read.

The expressions are those of Soufflé, which has them from JavaScript. Pharo writes a few things in another way, and I translate them. What Pharo cannot do, such as a look ahead, is no expression here.

Something that is no expression matches nothing, and `!match` with it is not true either, as in Soufflé. A DLWarning says so.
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
DLMatchText >> matcherFor: aString [
	"Nil when it is no regular expression. The reader of Pharo says so with an error of its own, or fails, as for `[[::]]`."

	^ matchers at: aString ifAbsentPut: [
			  [ (self translated: aString) asRegex ]
				  on: Error
				  do: [ :error |
						  DLWarning signal: aString printString , ' is not a regular expression: ' , error messageText.
						  nil ] ]
]

{ #category : 'evaluating' }
DLMatchText >> run: aFrame [

	| matcher |
	matcher := self matcherFor: (left valueIn: aFrame).
	^ matcher isNotNil and: [ (matcher matches: (right valueIn: aFrame)) == expected and: [ next run: aFrame ] ]
]

{ #category : 'reading' }
DLMatchText >> translate: aCharacter from: input on: output [

	aCharacter = $: ifTrue: [ ^ output nextPutAll: '\:' ].
	aCharacter = $. ifTrue: [
			^ output
				  nextPutAll: '[^';
				  lf;
				  cr;
				  nextPut: $] ].
	(aCharacter = ${ and: [ (input peek ifNil: [ false ] ifNotNil: [ :next | next isDigit ]) not ]) ifTrue: [
		RegexSyntaxError signal: 'no number after {' ].
	output nextPut: aCharacter.
	(aCharacter = $( and: [ input peekFor: $? ]) ifTrue: [
		(input peekFor: $:) ifFalse: [ RegexSyntaxError signal: 'nothing here looks ahead' ] ]
]

{ #category : 'reading' }
DLMatchText >> translateEscape: aCharacterOrNil on: aStream [

	aCharacterOrNil ifNil: [ RegexSyntaxError signal: 'nothing after \' ].
	(aCharacterOrNil = $< or: [ aCharacterOrNil = $> ]) ifFalse: [ aStream nextPut: $\ ].
	aStream nextPut: aCharacterOrNil
]

{ #category : 'reading' }
DLMatchText >> translated: aString [
	"Outside of brackets, a point does not stand for the end of a line, and `:` and `<` stand for themselves."

	| input isInSet |
	input := aString readStream.
	isInSet := false.
	^ String streamContents: [ :output |
			  [ input atEnd ] whileFalse: [
					  | next |
					  next := input next.
					  next = $\
						  ifTrue: [ self translateEscape: input next on: output ]
						  ifFalse: [
								  next = $[ ifTrue: [ isInSet := true ].
								  next = $] ifTrue: [ isInSet := false ].
								  isInSet
									  ifTrue: [ output nextPut: next ]
									  ifFalse: [ self translate: next from: input on: output ] ] ] ]
]
