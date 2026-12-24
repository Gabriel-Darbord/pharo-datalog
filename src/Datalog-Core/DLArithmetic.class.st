"
I compute what functors give, for values of which nothing is known before. My subclasses do it for one type.

Integers have no limit, unless a word size is given: then the results wrap around, as in Soufflé. Without a word size, a value that grows beyond #sizeLimit stops the evaluation, since a program whose numbers or strings double at each round would take all the memory long before it has many facts.

- `/` between two integers drops the rest, and `%` has the sign of its first operand.
- A division of integers by zero is an error. A division of floats by zero gives an infinity, or a NaN.
- `band`, `land` and the others need integers. `land`, `lor`, `lxor` and `lnot` take 0 as false and give 0 or 1.
"
Class {
	#name : 'DLArithmetic',
	#superclass : 'Object',
	#instVars : [
		'wordSize',
		'sizeLimit',
		'ordinals'
	],
	#category : 'Datalog-Core-Functors',
	#package : 'Datalog-Core',
	#tag : 'Functors'
}

{ #category : 'instance creation' }
DLArithmetic class >> for: aKind wordSize: anIntegerOrNil [

	| class |
	class := Dictionary newFromPairs: {
			         #number.
			         DLSignedArithmetic.
			         #unsigned.
			         DLUnsignedArithmetic.
			         #float.
			         DLFloatArithmetic.
			         #symbol.
			         DLTextArithmetic }.
	^ (class at: aKind ifAbsent: [ DLArithmetic ]) new
		  wordSize: anIntegerOrNil;
		  yourself
]

{ #category : 'bits' }
DLArithmetic >> bitAnd: a with: b [

	^ a bitAnd: b
]

{ #category : 'bits' }
DLArithmetic >> bitInvert: a [

	^ self keep: a bitInvert
]

{ #category : 'bits' }
DLArithmetic >> bitOr: a with: b [

	^ a bitOr: b
]

{ #category : 'bits' }
DLArithmetic >> bitXor: a with: b [

	^ a bitXor: b
]

{ #category : 'logic' }
DLArithmetic >> both: a with: b [

	^ self truth: (a ~= 0 and: [ b ~= 0 ])
]

{ #category : 'logic' }
DLArithmetic >> denied: a [

	^ self truth: a = 0
]

{ #category : 'arithmetic' }
DLArithmetic >> divide: a by: b [
	"As the processor does: no error, but an infinity or a NaN."

	b = 0.0 ifFalse: [ ^ self settled: a / b ].
	(a isNaN or: [ a = 0.0 ]) ifTrue: [ ^ Float nan ].
	^ a > 0 = (b signBit = 0)
		  ifTrue: [ Float infinity ]
		  ifFalse: [ Float negativeInfinity ]
]

{ #category : 'logic' }
DLArithmetic >> either: a with: b [

	^ self truth: (a ~= 0 or: [ b ~= 0 ])
]

{ #category : 'arithmetic' }
DLArithmetic >> greatest: someValues [

	^ someValues inject: someValues first into: [ :greatest :each |
			  greatest < each
				  ifTrue: [ each ]
				  ifFalse: [ greatest ] ]
]

{ #category : 'testing' }
DLArithmetic >> holds: aValue [
	"Can I keep the value as it is?"

	^ true
]

{ #category : 'initialization' }
DLArithmetic >> initialize [

	super initialize.
	sizeLimit := 1000000.
	ordinals := Dictionary new
]

{ #category : 'conversions' }
DLArithmetic >> integerFrom: aValue [

	aValue isString ifTrue: [ ^ self integerIn: aValue ].
	aValue isFloat ifTrue: [ aValue isFinite ifFalse: [ self refuse: aValue printString , ' has no integer' ] ].
	^ aValue truncated
]

{ #category : 'conversions' }
DLArithmetic >> integerIn: aString [
	"Decimal, or with a prefix 0x or 0b. What follows the digits is left, as in Souffle."

	| text negative base digits |
	text := aString trimLeft.
	negative := text beginsWith: '-'.
	(negative or: [ text beginsWith: '+' ]) ifTrue: [ text := text allButFirst ].
	base := (text beginsWith: '0x')
		        ifTrue: [ 16 ]
		        ifFalse: [
				        (text beginsWith: '0b')
					        ifTrue: [ 2 ]
					        ifFalse: [ 10 ] ].
	base = 10 ifFalse: [ text := text allButFirst: 2 ].
	digits := text asUppercase.
	digits := digits first:
		          (digits detectIndex: [ :each | (each digitValue between: 0 and: base - 1) not ] ifNone: [ digits size + 1 ]) - 1.
	digits isEmpty ifTrue: [ self refuse: aString printString , ' is not a number' ].
	^ (Integer readFrom: digits base: base) * (negative
		   ifTrue: [ -1 ]
		   ifFalse: [ 1 ])
]

{ #category : 'private' }
DLArithmetic >> keep: aNumber [
	"Answer the number as it is stored: wrapped around when there is a word size."

	aNumber isInteger ifFalse: [ ^ aNumber ].
	wordSize ifNotNil: [ ^ self wrap: aNumber ].
	(aNumber > -16rFFFFFFFF and: [ aNumber < 16rFFFFFFFF ]) ifTrue: [ ^ aNumber ].
	aNumber highBitOfMagnitude > sizeLimit ifTrue: [ self refuseSize ].
	^ aNumber
]

{ #category : 'arithmetic' }
DLArithmetic >> least: someValues [

	^ someValues inject: someValues first into: [ :least :each |
			  each < least
				  ifTrue: [ each ]
				  ifFalse: [ least ] ]
]

{ #category : 'private' }
DLArithmetic >> limited: aString [

	aString size > sizeLimit ifTrue: [ self refuseSize ].
	^ aString
]

{ #category : 'arithmetic' }
DLArithmetic >> minus: a with: b [

	^ self keep: a - b
]

{ #category : 'arithmetic' }
DLArithmetic >> negate: a [

	^ self keep: a negated
]

{ #category : 'logic' }
DLArithmetic >> oneOf: a with: b [

	^ self truth: a ~= 0 ~= (b ~= 0)
]

{ #category : 'conversions' }
DLArithmetic >> ordinalOf: aValue [
	"An integer is its own number. Another value gets the next free one the first time it is asked for: the numbers only say which values are the same, and order them in some way."

	^ aValue isInteger
		  ifTrue: [ aValue ]
		  ifFalse: [ ordinals at: aValue ifAbsentPut: [ ordinals size ] ]
]

{ #category : 'arithmetic' }
DLArithmetic >> over: a with: b [

	(a isFloat or: [ b isFloat ]) ifTrue: [ ^ self divide: a asFloat by: b asFloat ].
	b = 0 ifTrue: [ self refuse: 'Division by zero' ].
	^ self keep: ((a isInteger and: [ b isInteger ])
			   ifTrue: [ a quo: b ]
			   ifFalse: [ a / b ])
]

{ #category : 'arithmetic' }
DLArithmetic >> plus: a with: b [

	^ (a isString and: [ b isString ])
		  ifTrue: [ self limited: a , b ]
		  ifFalse: [ self keep: a + b ]
]

{ #category : 'arithmetic' }
DLArithmetic >> power: a with: b [

	(a isFloat or: [ b isFloat ]) ifTrue: [ ^ self raise: a asFloat to: b asFloat ].
	(a isInteger and: [ b isInteger ]) ifFalse: [ ^ a raisedTo: b ].
	b < 0 ifTrue: [
			a = 0 ifTrue: [ self refuse: 'Division by zero' ].
			^ a abs = 1
				  ifTrue: [ a raisedTo: b negated ]
				  ifFalse: [ 0 ] ].
	a abs > 1 ifTrue: [ a highBitOfMagnitude - 1 * b > (sizeLimit * 8) ifTrue: [ self refuseSize ] ].
	^ self keep: (a raisedTo: b)
]

{ #category : 'arithmetic' }
DLArithmetic >> raise: a to: b [

	a isNaN ifTrue: [ ^ Float nan ].
	(a = 0.0 and: [ b < 0 ]) ifTrue: [ ^ Float infinity ].
	(a < 0 and: [ b isFinite not or: [ b fractionPart ~= 0.0 ] ]) ifTrue: [ ^ Float nan ].
	^ self settled: ((b isFinite and: [ b fractionPart = 0.0 and: [ b abs < 1024 ] ])
			   ifTrue: [ a raisedTo: b truncated ]
			   ifFalse: [ a raisedTo: b ])
]

{ #category : 'ranges' }
DLArithmetic >> rangeFrom: a to: b [
	"The numbers from the first to the one before the last, downwards when the last is smaller."

	^ self rangeFrom: a to: b by: (a <= b
			   ifTrue: [ 1 ]
			   ifFalse: [ -1 ])
]

{ #category : 'ranges' }
DLArithmetic >> rangeFrom: a to: b by: step [

	step = 0 ifTrue: [
			^ a = b
				  ifTrue: [ #(  ) ]
				  ifFalse: [ { a } ] ].
	^ (a isInteger and: [ b isInteger and: [ step isInteger ] ])
		  ifTrue: [ a to: b - step sign by: step ]
		  ifFalse: [ self stepsFrom: a to: b by: step ]
]

{ #category : 'private' }
DLArithmetic >> refuse: aString [

	DLEvaluationError signal: aString
]

{ #category : 'private' }
DLArithmetic >> refuseSize [

	DLGrowthError signal: (String streamContents: [ :stream |
				 stream
					 nextPutAll: 'A value has more than ';
					 print: sizeLimit;
					 nextPutAll: ' bits or characters' ])
]

{ #category : 'arithmetic' }
DLArithmetic >> rest: a with: b [

	b = 0 ifTrue: [ self refuse: 'Division by zero' ].
	^ a rem: b
]

{ #category : 'private' }
DLArithmetic >> settled: aFloat [
	"There are many NaN, and none is equal to itself. Keep only one, so that a relation has it once."

	^ aFloat isNaN
		  ifTrue: [ Float nan ]
		  ifFalse: [ aFloat ]
]

{ #category : 'bits' }
DLArithmetic >> shiftLeft: a with: b [
	"With a word size, only the low bits of the distance count, as in Java."

	wordSize ifNotNil: [ ^ self wrap: (a bitShift: (b bitAnd: wordSize - 1)) ].
	b > (sizeLimit * 8) ifTrue: [ self refuseSize ].
	^ self keep: (a bitShift: b)
]

{ #category : 'bits' }
DLArithmetic >> shiftRight: a with: b [

	^ a bitShift: (wordSize ifNil: [ b ] ifNotNil: [ b bitAnd: wordSize - 1 ]) negated
]

{ #category : 'bits' }
DLArithmetic >> shiftRightUnsigned: a with: b [

	wordSize ifNil: [
			a < 0 ifTrue: [ self refuse: 'bshru needs a word size for a negative number' ].
			^ self shiftRight: a with: b ].
	^ self wrap: ((a bitAnd: (1 bitShift: wordSize) - 1) bitShift: (b bitAnd: wordSize - 1) negated)
]

{ #category : 'accessing' }
DLArithmetic >> sizeLimit [
	"The size of the largest value: bits for an integer, characters for a string."

	^ sizeLimit
]

{ #category : 'accessing' }
DLArithmetic >> sizeLimit: anInteger [

	sizeLimit := anInteger
]

{ #category : 'ranges' }
DLArithmetic >> stepsFrom: a to: b by: step [

	^ Array streamContents: [ :stream |
			  | value |
			  value := a.
			  [
				  step > 0
					  ifTrue: [ value < b ]
					  ifFalse: [ value > b ] ] whileTrue: [
					  stream nextPut: value.
					  value + step = value ifTrue: [ self refuse: 'A range whose step is too small to advance' ].
					  value := value + step ] ]
]

{ #category : 'conversions' }
DLArithmetic >> stored: aValue ifNot: aBlock [
	"Answer the value as a relation keeps it, for a column of my type. Without a type, any object can be there."

	^ aValue isFloat
		  ifTrue: [ self settled: aValue ]
		  ifFalse: [ aValue ]
]

{ #category : 'arithmetic' }
DLArithmetic >> times: a with: b [

	^ self keep: a * b
]

{ #category : 'logic' }
DLArithmetic >> truth: aBoolean [

	^ aBoolean
		  ifTrue: [ 1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'accessing' }
DLArithmetic >> wordSize: anIntegerOrNil [

	wordSize := anIntegerOrNil
]

{ #category : 'private' }
DLArithmetic >> wrap: anInteger [

	| half |
	half := 1 bitShift: wordSize - 1.
	^ (anInteger >= half negated and: [ anInteger < half ])
		  ifTrue: [ anInteger ]
		  ifFalse: [ (anInteger + half bitAnd: (1 bitShift: wordSize) - 1) - half ]
]
