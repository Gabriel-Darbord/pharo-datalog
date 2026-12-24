"
I am a value of a sum type: a record with the name of its branch, as `$Circle(3)`.
	| program shape |
	program := DLProgram fromString: '
		.type Shape = Circle { radius: number } | Point {}
		.decl shape(s: Shape)
		shape($Circle(3)).'.
	shape := program relationNamed: 'shape'.
	shape add: { 'Circle' -> #( 4 ) }.
	shape add: { 'Point' }.
	shape asArray first first tag ""'Circle'""
To put me in a relation, give the name of the branch with an Array of its values, or the name alone when it has none.
"
Class {
	#name : 'DLTaggedRecord',
	#superclass : 'DLRecord',
	#type : 'variable',
	#instVars : [
		'tag'
	],
	#category : 'Datalog-Core-Records',
	#package : 'Datalog-Core',
	#tag : 'Records'
}

{ #category : 'instance creation' }
DLTaggedRecord class >> tag: aString withAll: someObjects [

	^ (self basicNew: someObjects size)
		  setTag: aString values: someObjects;
		  yourself
]

{ #category : 'comparing' }
DLTaggedRecord >> hasValuesOf: aRecord [

	^ tag = aRecord tag and: [ super hasValuesOf: aRecord ]
]

{ #category : 'testing' }
DLTaggedRecord >> is: aStringOrNil size: anInteger [

	^ (tag == aStringOrNil or: [ tag = aStringOrNil ]) and: [ self size = anInteger ]
]

{ #category : 'printing' }
DLTaggedRecord >> printOn: aStream [

	aStream
		nextPut: $$;
		nextPutAll: tag;
		nextPut: $(.
	self printValuesOn: aStream.
	aStream nextPut: $)
]

{ #category : 'initialization' }
DLTaggedRecord >> setTag: aString values: someObjects [

	tag := aString.
	self setValues: someObjects.
	hash := self hashFrom: (aString hash bitAnd: 16rFFFFFFF)
]

{ #category : 'accessing' }
DLTaggedRecord >> tag [

	^ tag
]
