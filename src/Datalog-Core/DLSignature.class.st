"
I am one way to use a functor: the types of its arguments, the type of its result, and the message that a DLArithmetic of my kind answers to compute it.

A variadic signature has one type, which every argument has.
"
Class {
	#name : 'DLSignature',
	#superclass : 'Object',
	#instVars : [
		'selector',
		'arguments',
		'result',
		'kind',
		'variadic'
	],
	#category : 'Datalog-Core-Functors',
	#package : 'Datalog-Core',
	#tag : 'Functors'
}

{ #category : 'instance creation' }
DLSignature class >> selector: aSymbol arguments: someKinds result: aKind [

	^ self
		  selector: aSymbol
		  arguments: someKinds
		  result: aKind
		  kind: nil
]

{ #category : 'instance creation' }
DLSignature class >> selector: aSymbol arguments: someKinds result: aKind kind: anotherKind [

	^ self new
		  setSelector: aSymbol
		  arguments: someKinds
		  result: aKind
		  kind: anotherKind
		  variadic: false
]

{ #category : 'instance creation' }
DLSignature class >> variadic: aSymbol kind: aKind [
	"As many arguments as one wants, all of this type, as is the result."

	^ self variadic: aSymbol result: aKind kind: nil
]

{ #category : 'instance creation' }
DLSignature class >> variadic: aSymbol result: aKind kind: anotherKind [
	"As many arguments as one wants, all of the type of the result, for the arithmetic of the last kind."

	^ self new
		  setSelector: aSymbol
		  arguments: { aKind }
		  result: aKind
		  kind: anotherKind
		  variadic: true
]

{ #category : 'testing' }
DLSignature >> accepts: aNumberOfArguments [

	^ variadic
		  ifTrue: [ aNumberOfArguments > 0 ]
		  ifFalse: [ arguments size = aNumberOfArguments ]
]

{ #category : 'accessing' }
DLSignature >> argumentAt: anIndex [

	^ variadic
		  ifTrue: [ arguments first ]
		  ifFalse: [ arguments at: anIndex ]
]

{ #category : 'accessing' }
DLSignature >> arity [

	^ arguments size
]

{ #category : 'testing' }
DLSignature >> isVariadic [

	^ variadic
]

{ #category : 'accessing' }
DLSignature >> kind [
	"The type whose arithmetic does the work, or nil when it is the type of the arguments."

	^ kind
]

{ #category : 'printing' }
DLSignature >> printOn: aStream [

	aStream nextPut: $(.
	arguments do: [ :each | aStream nextPutAll: each ] separatedBy: [ aStream nextPutAll: ', ' ].
	variadic ifTrue: [ aStream nextPutAll: ', ...' ].
	aStream
		nextPutAll: ') -> ';
		nextPutAll: result
]

{ #category : 'accessing' }
DLSignature >> result [

	^ result
]

{ #category : 'accessing' }
DLSignature >> selector [

	^ selector
]

{ #category : 'initialization' }
DLSignature >> setSelector: aSymbol arguments: someKinds result: aKind kind: anotherKind variadic: aBoolean [

	selector := aSymbol.
	arguments := someKinds.
	result := aKind.
	kind := anotherKind.
	variadic := aBoolean
]

{ #category : 'testing' }
DLSignature >> takesAnything [
	"True for `ord`: any value has a number."

	^ kind = #any
]
