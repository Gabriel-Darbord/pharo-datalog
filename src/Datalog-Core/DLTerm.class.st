"
I am what an atom or a comparison is about: a variable, a constant, or something computed from them.

In a rule written in Pharo, my instances are the arguments of the block, and arithmetic messages make new terms:

	program rule: [ :a :n | (older @ { a. n + 1 }) if: { age @ { a. n }. n < 100 } ]

`<`, `<=`, `>`, `>=`, #is: and #isNot: make a comparison. `=` does not: it compares two terms, as anywhere in Pharo.
"
Class {
	#name : 'DLTerm',
	#superclass : 'DLNode',
	#category : 'Datalog-Core-Terms',
	#package : 'Datalog-Core',
	#tag : 'Terms'
}

{ #category : 'instance creation' }
DLTerm class >> any [
	"Answer a term for a value that does not matter: `_` in the text of a rule."

	^ DLUnnamedVariable new
]

{ #category : 'instance creation' }
DLTerm class >> branch: aString with: someObjects [
	"Answer a term for a value of a sum type: `$Circle(r)` in the text of a rule is `DLTerm branch: 'Circle' with: { r }`."

	^ DLRecordTerm tag: aString arguments: someObjects
]

{ #category : 'instance creation' }
DLTerm class >> from: anObject [
	"Answer the object when it is a term, and a constant with it otherwise. Any object can be in a rule. The values of a record are looked at one by one, since each can have its type."

	anObject ifNil: [ ^ DLNil value: nil ].
	(anObject isKindOf: DLRecord) ifTrue: [ ^ DLRecordTerm tag: anObject tag arguments: anObject asArray ].
	^ (anObject isKindOf: DLTerm)
		  ifTrue: [ anObject ]
		  ifFalse: [ DLConstant value: anObject ]
]

{ #category : 'instance creation' }
DLTerm class >> record: someObjects [
	"Answer a term for a record: `[a, b]` in the text of a rule is `DLTerm record: { a. b }`."

	^ DLRecordTerm arguments: someObjects
]

{ #category : 'arithmetic' }
DLTerm >> * aTerm [

	^ self call: '*' with: { aTerm }
]

{ #category : 'arithmetic' }
DLTerm >> ** aTerm [

	^ self call: '^' with: { aTerm }
]

{ #category : 'arithmetic' }
DLTerm >> + aTerm [

	^ self call: '+' with: { aTerm }
]

{ #category : 'text' }
DLTerm >> , aTerm [

	^ self call: 'cat' with: { aTerm }
]

{ #category : 'arithmetic' }
DLTerm >> - aTerm [

	^ self call: '-' with: { aTerm }
]

{ #category : 'arithmetic' }
DLTerm >> / aTerm [
	"Between two integers, the quotient without its rest, as in the text of a rule."

	^ self call: '/' with: { aTerm }
]

{ #category : 'comparing' }
DLTerm >> < aTerm [

	^ DLComparison left: self operator: '<' right: (DLTerm from: aTerm)
]

{ #category : 'comparing' }
DLTerm >> <= aTerm [

	^ DLComparison left: self operator: '<=' right: (DLTerm from: aTerm)
]

{ #category : 'comparing' }
DLTerm >> > aTerm [

	^ DLComparison left: self operator: '>' right: (DLTerm from: aTerm)
]

{ #category : 'comparing' }
DLTerm >> >= aTerm [

	^ DLComparison left: self operator: '>=' right: (DLTerm from: aTerm)
]

{ #category : 'arithmetic' }
DLTerm >> \\ aTerm [
	"What is left by the division: `%` in the text of a rule. It has the sign of the receiver, unlike the message of the numbers of Pharo."

	^ self call: '%' with: { aTerm }
]

{ #category : 'converting' }
DLTerm >> adaptToFloat: aFloat andCompare: aSelector [

	^ self adaptToNumber: aFloat andSend: aSelector
]

{ #category : 'converting' }
DLTerm >> adaptToFloat: aFloat andSend: aSelector [

	^ self adaptToNumber: aFloat andSend: aSelector
]

{ #category : 'converting' }
DLTerm >> adaptToFraction: aFraction andCompare: aSelector [

	^ self adaptToNumber: aFraction andSend: aSelector
]

{ #category : 'converting' }
DLTerm >> adaptToFraction: aFraction andSend: aSelector [

	^ self adaptToNumber: aFraction andSend: aSelector
]

{ #category : 'converting' }
DLTerm >> adaptToInteger: anInteger andCompare: aSelector [

	^ self adaptToNumber: anInteger andSend: aSelector
]

{ #category : 'converting' }
DLTerm >> adaptToInteger: anInteger andSend: aSelector [

	^ self adaptToNumber: anInteger andSend: aSelector
]

{ #category : 'converting' }
DLTerm >> adaptToNumber: aNumber andSend: aSelector [
	"For a number on the left: `1 + a`."

	^ (DLConstant value: aNumber) perform: aSelector with: self
]

{ #category : 'blocks' }
DLTerm >> apply: aBlock [
	"What the block answers for my value."

	^ DLCall functor: (DLBlockFunctor on: aBlock) arguments: { self }
]

{ #category : 'private' }
DLTerm >> call: aName with: someObjects [

	^ DLCall functor: (DLFunctor named: aName) arguments: { self } , (someObjects collect: [ :each | DLTerm from: each ])
]

{ #category : 'text' }
DLTerm >> copyFrom: aTerm size: anotherTerm [
	"A part of my text. The first place is 0: `substr` in the text of a rule."

	^ self call: 'substr' with: {
			  aTerm.
			  anotherTerm }
]

{ #category : 'compiling' }
DLTerm >> expressionIn: aScope [
	"Answer an object that gives my value for a frame."

	self subclassResponsibility
]

{ #category : 'comparing' }
DLTerm >> includesText: aTerm [

	^ DLComparison left: (DLTerm from: aTerm) operator: 'contains' right: self
]

{ #category : 'comparing' }
DLTerm >> is: aTerm [
	"True when both have the same value: `=` in the text of a rule. It gives a value to a variable that has none."

	^ DLComparison left: self operator: '=' right: (DLTerm from: aTerm)
]

{ #category : 'testing' }
DLTerm >> isInfixCall [

	^ false
]

{ #category : 'comparing' }
DLTerm >> isNot: aTerm [

	^ DLComparison left: self operator: '!=' right: (DLTerm from: aTerm)
]

{ #category : 'testing' }
DLTerm >> isSimple [
	"Can I be compared with a column as I am, without computing?"

	^ false
]

{ #category : 'comparing' }
DLTerm >> matches: aPattern [
	"True when the whole of my text follows the regular expression."

	^ DLComparison left: (DLTerm from: aPattern) operator: 'match' right: self
]

{ #category : 'arithmetic' }
DLTerm >> max: aTerm [

	^ self call: 'max' with: { aTerm }
]

{ #category : 'arithmetic' }
DLTerm >> min: aTerm [

	^ self call: 'min' with: { aTerm }
]

{ #category : 'arithmetic' }
DLTerm >> negated [

	^ self call: '-' with: #(  )
]

{ #category : 'comparing' }
DLTerm >> satisfies: aBlock [
	"True when the block answers true for my value."

	^ DLTest block: aBlock arguments: { self }
]

{ #category : 'text' }
DLTerm >> textSize [

	^ self call: 'strlen' with: #(  )
]

{ #category : 'arithmetic' }
DLTerm >> to: aTerm [
	"Each number from me to the one before the term: `range` in the text of a rule."

	^ self call: 'range' with: { aTerm }
]

{ #category : 'arithmetic' }
DLTerm >> to: aTerm by: aStep [

	^ self call: 'range' with: {
			  aTerm.
			  aStep }
]

{ #category : 'text' }
DLTerm >> toFloat [

	^ self call: 'to_float' with: #(  )
]

{ #category : 'text' }
DLTerm >> toNumber [

	^ self call: 'to_number' with: #(  )
]

{ #category : 'text' }
DLTerm >> toText [

	^ self call: 'to_string' with: #(  )
]

{ #category : 'blocks' }
DLTerm >> with: aTerm apply: aBlock [

	^ DLCall functor: (DLBlockFunctor on: aBlock) arguments: {
			  self.
			  (DLTerm from: aTerm) }
]
