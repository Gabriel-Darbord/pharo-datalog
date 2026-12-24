"
I am the condition of an `#if`: numbers and the operators of C. The macros are replaced before I get my words, and a name that is still there stands for 0.

	(DLCondition on: (DLScanner on: '2 * 3 == 6 && !0') conditionOfLine at: nil) isTrue
"
Class {
	#name : 'DLCondition',
	#superclass : 'Object',
	#instVars : [
		'tokens',
		'index',
		'place'
	],
	#category : 'Datalog-Core-Text',
	#package : 'Datalog-Core',
	#tag : 'Text'
}

{ #category : 'accessing' }
DLCondition class >> levels [
	"The operators, from those that bind the least."

	^ #( #( '||' ) #( '&&' ) #( '|' ) #( '^' ) #( '&' ) #( '==' '!=' ) #( '<' '>' '<=' '>=' ) #( '<<' '>>' ) #( '+' '-' )
	     #( '*' '/' '%' ) )
]

{ #category : 'instance creation' }
DLCondition class >> on: someTokens at: aPlace [

	^ self new setTokens: someTokens place: aPlace
]

{ #category : 'accessing' }
DLCondition class >> operations [
	"What the operators send to a number. Those that need more care are in #apply:to:with:."

	^ Dictionary newFromPairs:
		  #( '|' bitOr: '&' bitAnd: '^' bitXor: '+' #+ '-' #- '*' #* '==' #= '!=' #'~=' '<' #< '>' #> '<=' #'<=' '>=' #'>=' )
]

{ #category : 'evaluating' }
DLCondition >> apply: aString to: aNumber with: aBlock [
	"The right side is a block: as in C, `||` and `&&` do not always look at it."

	| right value |
	aString = '||' ifTrue: [ ^ self numberFor: (aNumber ~= 0 or: [ aBlock value ~= 0 ]) ].
	aString = '&&' ifTrue: [ ^ self numberFor: (aNumber ~= 0 and: [ aBlock value ~= 0 ]) ].
	right := aBlock value.
	('/%' includesSubstring: aString) ifTrue: [
			right = 0 ifTrue: [ self refuse ].
			^ aString = '/'
				  ifTrue: [ aNumber quo: right ]
				  ifFalse: [ aNumber rem: right ] ].
	(#( '<<' '>>' ) includes: aString) ifTrue: [
			(right between: 0 and: 63) ifFalse: [ self refuse ].
			^ aNumber bitShift: (aString = '<<'
					   ifTrue: [ right ]
					   ifFalse: [ right negated ]) ].
	value := aNumber perform: (self class operations at: aString) with: right.
	^ value isNumber
		  ifTrue: [ value ]
		  ifFalse: [ self numberFor: value ]
]

{ #category : 'evaluating' }
DLCondition >> isTrue [

	| value |
	value := self parseLevel: 1.
	index > tokens size ifFalse: [ self refuse ].
	^ value value ~= 0
]

{ #category : 'evaluating' }
DLCondition >> numberFor: aBoolean [

	^ aBoolean
		  ifTrue: [ 1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'parsing' }
DLCondition >> parseLevel: anInteger [
	"Answer a block that computes the value."

	| left |
	anInteger > self class levels size ifTrue: [ ^ self parseUnary ].
	left := self parseLevel: anInteger + 1.
	[ index <= tokens size and: [ (self class levels at: anInteger) anySatisfy: [ :each | (tokens at: index) is: each ] ] ]
		whileTrue: [
				| operator one other |
				operator := (tokens at: index) value.
				index := index + 1.
				one := left.
				other := self parseLevel: anInteger + 1.
				left := [ self apply: operator to: one value with: other ] ].
	^ left
]

{ #category : 'parsing' }
DLCondition >> parseUnary [

	| token operand |
	token := tokens at: index ifAbsent: [ self refuse ].
	index := index + 1.
	(#( #number #unsigned ) includes: token kind) ifTrue: [ ^ [ token value ] ].
	token isIdentifier ifTrue: [ ^ [ 0 ] ].
	(token is: '(') ifTrue: [
			operand := self parseLevel: 1.
			((tokens at: index ifAbsent: [ self refuse ]) is: ')') ifFalse: [ self refuse ].
			index := index + 1.
			^ operand ].
	(#( '-' '+' '!' '~' ) includes: token value) ifFalse: [ self refuse ].
	operand := self parseUnary.
	(token is: '-') ifTrue: [ ^ [ operand value negated ] ].
	(token is: '!') ifTrue: [ ^ [ self numberFor: operand value = 0 ] ].
	(token is: '~') ifTrue: [ ^ [ operand value bitInvert ] ].
	^ operand
]

{ #category : 'parsing' }
DLCondition >> refuse [

	DLProgramError refuse: 'This condition has no value' kind: #syntax at: place
]

{ #category : 'initialization' }
DLCondition >> setTokens: someTokens place: aPlace [

	tokens := someTokens.
	index := 1.
	place := aPlace
]
