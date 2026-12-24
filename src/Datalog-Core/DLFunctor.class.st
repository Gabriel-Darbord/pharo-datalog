"
I am an operation that terms can use: `+`, `cat`, `range`. #named: finds me, and #names lists those there are.

My signatures say which types I take and give. The work is done by a DLArithmetic, chosen from the types.

	(DLFunctor named: 'substr') signatures
"
Class {
	#name : 'DLFunctor',
	#superclass : 'Object',
	#instVars : [
		'name',
		'infix',
		'signatures'
	],
	#classInstVars : [
		'registry'
	],
	#category : 'Datalog-Core-Functors',
	#package : 'Datalog-Core',
	#tag : 'Functors'
}

{ #category : 'private' }
DLFunctor class >> add: aName infix: aBoolean to: functors signatures: someSignatures [

	| former |
	former := functors at: aName ifPresent: [ :functor | functor signatures ] ifAbsent: [ #(  ) ].
	functors at: aName put: (self new setName: aName infix: aBoolean signatures: former , someSignatures)
]

{ #category : 'private' }
DLFunctor class >> buildRegistry [

	| functors |
	functors := Dictionary new.
	self infixFunctorsIn: functors.
	self prefixFunctorsIn: functors.
	self textFunctorsIn: functors.
	self conversionsIn: functors.
	^ functors
]

{ #category : 'private' }
DLFunctor class >> conversionsIn: functors [

	#( 'to_number' number 'to_unsigned' unsigned 'to_float' float 'to_string' symbol ) pairsDo: [ :name :target |
			self
				add: name
				infix: false
				to: functors
				signatures: (#( number unsigned float symbol ) collect: [ :kind |
							 DLSignature
								 selector: #convert:
								 arguments: { kind }
								 result: target
								 kind: target ]) ]
]

{ #category : 'private' }
DLFunctor class >> infixFunctorsIn: functors [

	#( '+' plus:with: '-' minus:with: '*' times:with: '/' over:with: '^' power:with: ) pairsDo: [ :name :selector |
			self
				add: name
				infix: true
				to: functors
				signatures: (self numericKinds collect: [ :kind |
							 DLSignature
								 selector: selector
								 arguments: {
										 kind.
										 kind }
								 result: kind ]) ].
	#( '%' rest:with: 'band' bitAnd:with: 'bor' bitOr:with: 'bxor' bitXor:with: 'bshl' shiftLeft:with: 'bshr' shiftRight:with:
	   'bshru' shiftRightUnsigned:with: 'land' both:with: 'lor' either:with: 'lxor' oneOf:with: ) pairsDo: [ :name :selector |
			self
				add: name
				infix: true
				to: functors
				signatures: (self integerKinds collect: [ :kind |
							 DLSignature
								 selector: selector
								 arguments: {
										 kind.
										 kind }
								 result: kind ]) ].
	self
		add: '+'
		infix: true
		to: functors
		signatures: { (DLSignature selector: #plus:with: arguments: #( symbol symbol ) result: #symbol) }
]

{ #category : 'private' }
DLFunctor class >> integerKinds [

	^ #( number unsigned )
]

{ #category : 'accessing' }
DLFunctor class >> named: aString [
	"Answer the functor. It is an error when there is none with this name."

	^ self registry at: aString ifAbsent: [ DLError signal: 'There is no functor ' , aString ]
]

{ #category : 'accessing' }
DLFunctor class >> names [

	^ self registry keys sorted
]

{ #category : 'private' }
DLFunctor class >> numericKinds [

	^ #( number unsigned float )
]

{ #category : 'private' }
DLFunctor class >> prefixFunctorsIn: functors [

	self
		add: '-'
		infix: true
		to: functors
		signatures: (#( number float ) collect: [ :kind | DLSignature selector: #negate: arguments: { kind } result: kind ]).
	#( 'bnot' bitInvert: 'lnot' denied: ) pairsDo: [ :name :selector |
			self
				add: name
				infix: false
				to: functors
				signatures: (self integerKinds collect: [ :kind | DLSignature selector: selector arguments: { kind } result: kind ]) ].
	#( 'min' least: 'max' greatest: ) pairsDo: [ :name :selector |
			self
				add: name
				infix: false
				to: functors
				signatures: (self numericKinds , #( symbol ) collect: [ :kind | DLSignature variadic: selector kind: kind ]) ].
	self
		add: 'range'
		infix: false
		to: functors
		signatures: (self numericKinds collect: [ :kind |
					 DLSignature
						 selector: #rangeFrom:to:
						 arguments: {
								 kind.
								 kind }
						 result: kind ]).
	self
		add: 'range'
		infix: false
		to: functors
		signatures: (self numericKinds collect: [ :kind |
					 DLSignature
						 selector: #rangeFrom:to:by:
						 arguments: {
								 kind.
								 kind.
								 kind }
						 result: kind ])
]

{ #category : 'private' }
DLFunctor class >> registry [

	^ registry ifNil: [ registry := self buildRegistry ]
]

{ #category : 'private' }
DLFunctor class >> textFunctorsIn: functors [

	self
		add: 'cat'
		infix: false
		to: functors
		signatures: { (DLSignature variadic: #join: result: #symbol kind: #symbol) }.
	self
		add: 'strlen'
		infix: false
		to: functors
		signatures: { (DLSignature
				 selector: #lengthOf:
				 arguments: #( symbol )
				 result: #number
				 kind: #symbol) }.
	self
		add: 'substr'
		infix: false
		to: functors
		signatures: { (DLSignature
				 selector: #partOf:from:size:
				 arguments: #( symbol number number )
				 result: #symbol
				 kind: #symbol) }.
	self
		add: 'ord'
		infix: false
		to: functors
		signatures: (#( number unsigned float symbol ) collect: [ :kind |
					 DLSignature
						 selector: #ordinalOf:
						 arguments: { kind }
						 result: #number
						 kind: #any ])
]

{ #category : 'compiling' }
DLFunctor >> expressionFor: someExpressions kind: aKind in: aScope [
	"The kind is the type of the arguments, or nil. The signatures with the same number of arguments all send the same message."

	| signature |
	signature := (self signaturesFor: someExpressions size) first.
	^ DLApply
		  receiver: (aScope arithmeticFor: (signature kind ifNil: [ aKind ]))
		  selector: signature selector
		  arguments: someExpressions
		  gathered: signature isVariadic
]

{ #category : 'testing' }
DLFunctor >> isGenerator [
	"Do I give several values for the same arguments?"

	^ name = 'range'
]

{ #category : 'testing' }
DLFunctor >> isInfix [

	^ infix
]

{ #category : 'testing' }
DLFunctor >> isOperatorFor: aNumberOfArguments [
	"Is the operation written between its two arguments with a sign, not with a name? The types of its arguments can then be different, when they have the same root."

	^ aNumberOfArguments = 2 and: [ #( '+' '-' '*' '/' '%' '^' ) includes: name ]
]

{ #category : 'testing' }
DLFunctor >> isTyped [
	"Do my versions say which types they take?"

	^ true
]

{ #category : 'accessing' }
DLFunctor >> name [

	^ name
]

{ #category : 'printing' }
DLFunctor >> printOn: aStream [

	aStream nextPutAll: name
]

{ #category : 'initialization' }
DLFunctor >> setName: aString infix: aBoolean signatures: someSignatures [

	name := aString.
	infix := aBoolean.
	signatures := someSignatures
]

{ #category : 'accessing' }
DLFunctor >> signatures [

	^ signatures
]

{ #category : 'accessing' }
DLFunctor >> signaturesFor: aNumberOfArguments [

	^ signatures select: [ :each | each accepts: aNumberOfArguments ]
]

{ #category : 'printing' }
DLFunctor >> writeCall: someArguments on: aStream [

	(infix and: [ someArguments size = 2 ]) ifTrue: [
			self writeOperand: someArguments first on: aStream.
			aStream
				space;
				nextPutAll: name;
				space.
			^ self writeOperand: someArguments last on: aStream ].
	(name = '-' or: [ #( 'bnot' 'lnot' ) includes: name ]) ifTrue: [
			aStream nextPutAll: name.
			name = '-' ifFalse: [ aStream space ].
			^ self writeOperand: someArguments first on: aStream ].
	aStream
		nextPutAll: name;
		nextPut: $(.
	someArguments do: [ :each | each writeOn: aStream ] separatedBy: [ aStream nextPutAll: ', ' ].
	aStream nextPut: $)
]

{ #category : 'printing' }
DLFunctor >> writeOperand: aTerm on: aStream [

	aTerm isInfixCall ifFalse: [ ^ aTerm writeOn: aStream ].
	aStream nextPut: $(.
	aTerm writeOn: aStream.
	aStream nextPut: $)
]
