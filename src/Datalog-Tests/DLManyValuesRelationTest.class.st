"
I test the relations between an object and each of its values.
"
Class {
	#name : 'DLManyValuesRelationTest',
	#superclass : 'DLTestCase',
	#instVars : [
		'words',
		'letter'
	],
	#category : 'Datalog-Tests-Relations',
	#package : 'Datalog-Tests',
	#tag : 'Relations'
}

{ #category : 'running' }
DLManyValuesRelationTest >> setUp [

	super setUp.
	words := OrderedCollection withAll: #( 'abba' 'cab' ).
	letter := program
		          relation: 'letter'
		          of: [ words ]
		          to: #asSet
		          columns: #( word letter )
]

{ #category : 'tests' }
DLManyValuesRelationTest >> testBothKnown [

	self assert: (program holds: [ letter @ { 'cab'. $c } ]).
	self deny: (program holds: [ letter @ { 'abba'. $c } ])
]

{ #category : 'tests' }
DLManyValuesRelationTest >> testCopyOfTheProgram [

	| copy |
	copy := program copyWithoutAnswers.
	words add: 'z'.
	self assert: (copy relationNamed: 'letter') size equals: 6
]

{ #category : 'tests' }
DLManyValuesRelationTest >> testEachFactOnce [

	self
		assertCollection: letter asArray
		hasSameElements: #( #( 'abba' $a ) #( 'abba' $b ) #( 'cab' $c ) #( 'cab' $a ) #( 'cab' $b ) )
]

{ #category : 'tests' }
DLManyValuesRelationTest >> testFromTheObject [

	self
		assertCollection: (program ask: [ :x |
					 letter @ {
						 'cab'.
						 x } ])
		hasSameElements: 'cab'
]

{ #category : 'tests' }
DLManyValuesRelationTest >> testFromTheValue [

	self
		assertCollection: (program ask: [ :x |
					 letter @ {
						 x.
						 $a } ])
		hasSameElements: words.
	self assertEmpty: (program ask: [ :x |
				 letter @ {
					 x.
					 $z } ])
]

{ #category : 'tests' }
DLManyValuesRelationTest >> testObjectOfElsewhereHasNoFact [

	self assertEmpty: (program ask: [ :x |
				 letter @ {
					 'other'.
					 x } ])
]

{ #category : 'tests' }
DLManyValuesRelationTest >> testRefresh [

	self assert: letter size equals: 5.
	words add: 'z'.
	program refresh.
	self assert: letter size equals: 6.
	self
		assert: (program ask: [ :x |
					 letter @ {
						 x.
						 $z } ]) asArray
		equals: #( 'z' )
]

{ #category : 'tests' }
DLManyValuesRelationTest >> testTwoColumns [

	self
		should: [
				program
					relation: 'wrong'
					of: words
					to: #asSet
					columns: #( word ) ]
		raise: DLError
]

{ #category : 'tests' }
DLManyValuesRelationTest >> testValueAnsweredTwice [

	| twice |
	twice := program
		         relation: 'twice'
		         of: words
		         to: #yourself
		         columns: #( word letter ).
	self assert: twice size equals: 5.
	self
		assert: (program ask: [ :x |
					 twice @ {
						 x.
						 $a } ]) size
		equals: 2
]
