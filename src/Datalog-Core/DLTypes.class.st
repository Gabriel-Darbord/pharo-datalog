"
I know the types that a program declares, and the four that are always there: number, unsigned, float and symbol.
"
Class {
	#name : 'DLTypes',
	#superclass : 'Object',
	#instVars : [
		'declarations',
		'types',
		'roots',
		'given',
		'owners'
	],
	#category : 'Datalog-Core-Types',
	#package : 'Datalog-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
DLTypes class >> for: someDeclarations [

	^ self new setDeclarations: someDeclarations
]

{ #category : 'accessing' }
DLTypes class >> primitives [

	^ #( 'number' 'unsigned' 'float' 'symbol' )
]

{ #category : 'private' }
DLTypes >> declarationsWithBranch: aString [
	"One for each time that a sum type names it."

	^ owners at: aString ifAbsent: [ #(  ) ]
]

{ #category : 'initialization' }
DLTypes >> initialize [

	super initialize.
	roots := OrderedDictionary new.
	types := Dictionary new.
	self class primitives do: [ :each |
			| root |
			root := DLRootType named: each asSymbol.
			roots at: root name put: root.
			types at: each put: (DLSubsetType named: each base: root) ]
]

{ #category : 'testing' }
DLTypes >> isCircular: aString [

	^ (self namesUnder: aString) includes: aString
]

{ #category : 'testing' }
DLTypes >> isCompound: aString [
	"Is it the name of a record or of a sum type, as it was declared?"

	^ declarations at: aString ifPresent: [ :declaration | declaration isCompound ] ifAbsent: [ false ]
]

{ #category : 'testing' }
DLTypes >> isDeclared: aString [

	^ (types includesKey: aString) or: [ declarations includesKey: aString ]
]

{ #category : 'testing' }
DLTypes >> isPrimitive: aString [

	^ self class primitives includes: aString
]

{ #category : 'accessing' }
DLTypes >> kindOf: aString [
	"#number, #unsigned, #float, #symbol, or nil when the type is unknown or is `any`."

	^ (self typeNamed: aString) ifNotNil: [ :type | type kind ]
]

{ #category : 'accessing' }
DLTypes >> namesUnder: aString [
	"The names that the type is made from, near and far."

	| names toVisit |
	names := Set new.
	toVisit := OrderedCollection with: aString.
	[ toVisit isEmpty ] whileFalse: [
			declarations at: toVisit removeLast ifPresent: [ :declaration |
					declaration names do: [ :each |
							(names includes: each) ifFalse: [
									names add: each.
									toVisit add: each ] ] ] ].
	^ names
]

{ #category : 'accessing' }
DLTypes >> numericRoots [

	^ DLFunctor numericKinds collect: [ :each | roots at: each ]
]

{ #category : 'checking' }
DLTypes >> problemsDo: aBlock [
	"Give the kind, the text and the declaration of each problem."

	given do: [ :each |
			(self isPrimitive: each name)
				ifTrue: [ aBlock value: #predefinedType value: each name , ' is a type of the language' value: each ]
				ifFalse: [
						(declarations at: each name) == each ifFalse: [
							aBlock value: #redefinition value: 'There is already a type ' , each name value: each ].
						self problemsOf: each do: aBlock ] ]
]

{ #category : 'checking' }
DLTypes >> problemsOf: aDeclaration do: aBlock [

	| name primitives |
	name := aDeclaration name.
	aDeclaration isCompound ifTrue: [ ^ self problemsOfFieldsIn: aDeclaration do: aBlock ].
	aDeclaration isUnion ifTrue: [
			aDeclaration names do: [ :each |
					((self isPrimitive: each) or: [ declarations includesKey: each ])
						ifFalse: [ self tellUnknown: each of: aDeclaration to: aBlock ]
						ifTrue: [
								(self isCompound: each) ifTrue: [
										aBlock
											value: #mixedUnion
											value: 'The union ' , name , ' cannot contain ' , each , ', whose values are records'
											value: aDeclaration ] ] ].
			primitives := (self namesUnder: name) select: [ :each | self isPrimitive: each ].
			primitives size > 1 ifTrue: [
					aBlock
						value: #mixedUnion
						value: (String streamContents: [ :stream |
									 stream
										 nextPutAll: 'The union ';
										 nextPutAll: name;
										 nextPutAll: ' mixes '.
									 primitives sorted do: [ :each | stream nextPutAll: each ] separatedBy: [ stream nextPutAll: ' and ' ] ])
						value: aDeclaration ] ].
	(self isCircular: name) ifTrue: [ ^ aBlock value: #circularType value: name , ' is made from itself' value: aDeclaration ].
	aDeclaration isUnion ifTrue: [ ^ self ].
	(self typeNamed: aDeclaration names first)
		ifNil: [ self tellUnknown: aDeclaration names first of: aDeclaration to: aBlock ]
		ifNotNil: [ :base |
				aDeclaration isSubset ifFalse: [ ^ self ].
				base isPrimitive ifFalse: [
						^ aBlock
							  value: #subsetOfUnion
							  value: name , ' cannot be a subset of ' , base name , ', whose values are records'
							  value: aDeclaration ].
				base elements size > 1 ifTrue: [
					aBlock value: #subsetOfUnion value: name , ' cannot be a subset of a union' value: aDeclaration ] ]
]

{ #category : 'private' }
DLTypes >> problemsOfFieldsIn: aDeclaration do: aBlock [

	aDeclaration fieldLists do: [ :fields |
			| names |
			names := Set new.
			fields do: [ :each |
					(each hasType and: [ (self isDeclared: each typeName) not ]) ifTrue: [ self tellUnknown: each typeName of: each to: aBlock ].
					(names includes: each name) ifTrue: [ aBlock value: #redefinition value: 'There is already a field ' , each name value: each ].
					names add: each name ] ].
	aDeclaration branches do: [ :each |
			(self declarationsWithBranch: each name) size > 1 ifTrue: [
				aBlock value: #branch value: 'There are several branches ' , each name value: each ] ]
]

{ #category : 'accessing' }
DLTypes >> rootOf: aKind [
	"The type of all numbers, or of all strings."

	^ roots at: aKind
]

{ #category : 'accessing' }
DLTypes >> roots [

	^ roots values
]

{ #category : 'initialization' }
DLTypes >> setDeclarations: someDeclarations [

	given := someDeclarations.
	declarations := Dictionary new.
	owners := Dictionary new.
	given do: [ :each |
			declarations at: each name ifAbsentPut: [ each ].
			each branches do: [ :branch | (owners at: branch name ifAbsentPut: [ OrderedCollection new ]) add: each ] ]
]

{ #category : 'checking' }
DLTypes >> tellUnknown: aString of: aDeclaration to: aBlock [

	aBlock value: #undefinedType value: 'There is no type ' , aString value: aDeclaration
]

{ #category : 'accessing' }
DLTypes >> typeNamed: aString [
	"Answer nil when nothing says what the type is, or when it is made from itself. A record can have itself in a field."

	^ types at: aString ifAbsent: [
			  | declaration parts |
			  declaration := declarations at: aString ifAbsent: [ ^ nil ].
			  (self isCircular: aString) ifTrue: [ ^ nil ].
			  parts := declaration names collect: [ :each | self typeNamed: each ].
			  (parts includes: nil) ifTrue: [ ^ nil ].
			  types at: aString put: (declaration typeFrom: parts in: self) ]
]

{ #category : 'accessing' }
DLTypes >> typeWithBranch: aString [
	"The sum type, or nil when there is none."

	^ (self declarationsWithBranch: aString) ifEmpty: [ nil ] ifNotEmpty: [ :found | self typeNamed: found first name ]
]
