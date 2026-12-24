"
I test the terms and comparisons that Pharo messages make, in rules that are written in Pharo.
"
Class {
	#name : 'DLTermTest',
	#superclass : 'DLTestCase',
	#category : 'Datalog-Tests-Core',
	#package : 'Datalog-Tests',
	#tag : 'Core'
}

{ #category : 'tests' }
DLTermTest >> testBlockWithTwoTerms [

	self assert: (self valueOf: [ :v | v with: 3 apply: [ :a :b | a -> b ] ] with: 1) equals: 1 -> 3
]

{ #category : 'tests' }
DLTermTest >> testFloatOnTheLeftOfAComparison [

	self assertCollection: (self valuesFrom: #( 1.0 2.0 3.0 ) where: [ :v | 2.5 >= v ]) hasSameElements: #( 1.0 2.0 )
]

{ #category : 'tests' }
DLTermTest >> testFractionOnTheLeftOfAComparison [

	self
		assertCollection: (self
				 valuesFrom: {
						 (1 / 3).
						 (2 / 3) }
				 where: [ :v | 1 / 2 < v ])
		hasSameElements: { (2 / 3) }
]

{ #category : 'tests' }
DLTermTest >> testIncludesText [

	self
		assertCollection: (self valuesFrom: #( 'datalog' 'prolog' 'data' ) where: [ :v | v includesText: 'log' ])
		hasSameElements: #( 'datalog' 'prolog' )
]

{ #category : 'tests' }
DLTermTest >> testMatches [

	self
		assertCollection: (self valuesFrom: #( 'datalog' 'prolog' 'data' ) where: [ :v | v matches: 'da.*' ])
		hasSameElements: #( 'datalog' 'data' )
]

{ #category : 'tests' }
DLTermTest >> testNumberOnTheLeftOfAComparison [

	self assertCollection: (self valuesFrom: #( 1 2 3 ) where: [ :v | 1 < v ]) hasSameElements: #( 2 3 )
]

{ #category : 'tests' }
DLTermTest >> testNumberOnTheLeftOfArithmetic [

	self assert: (self valueOf: [ :v | 10 - v ] with: 4) equals: 6
]

{ #category : 'tests' }
DLTermTest >> testPartOfAText [

	self assert: (self valueOf: [ :v | v copyFrom: 1 size: 3 ] with: 'datalog') equals: 'ata'
]

{ #category : 'tests' }
DLTermTest >> testSizeOfAText [

	self assert: (self valueOf: [ :v | v textSize ] with: 'datalog') equals: 7
]

{ #category : 'tests' }
DLTermTest >> testTextToFloat [

	self assert: (self valueOf: [ :v | v toFloat ] with: '2.5') equals: 2.5
]

{ #category : 'tests' }
DLTermTest >> testTextToNumber [

	self assert: (self valueOf: [ :v | v toNumber + 1 ] with: '41') equals: 42
]

{ #category : 'helpers' }
DLTermTest >> valueOf: aBlock with: aValue [

	(program relation: 'given' columns: #( v )) add: { aValue }.
	^ (program ask: [ :r |
			   {
				   ((program relationNamed: 'given') @ { (DLVariable named: 'v') }).
				   (r is: (aBlock value: (DLVariable named: 'v'))) } ]) anyOne
]

{ #category : 'helpers' }
DLTermTest >> valuesFrom: someValues where: aBlock [
	"The values for which the block answers a condition that holds."

	(program relation: 'value' columns: #( v )) addAll: (someValues collect: [ :each | { each } ]).
	^ program ask: [ :v |
			  {
				  ((program relationNamed: 'value') @ { v }).
				  (aBlock value: v) } ]
]
