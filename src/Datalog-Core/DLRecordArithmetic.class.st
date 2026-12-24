"
I say what can be in a column whose type is a record or a sum type, and make the record from what a user gives: an Array, a Dictionary, or a record of another program. The values in it must have the types of its fields.
"
Class {
	#name : 'DLRecordArithmetic',
	#superclass : 'DLArithmetic',
	#instVars : [
		'type',
		'program'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'instance creation' }
DLRecordArithmetic class >> for: aType in: aProgram [

	^ self new
		  setType: aType program: aProgram;
		  yourself
]

{ #category : 'testing' }
DLRecordArithmetic >> holds: aValue [

	self stored: aValue ifNot: [ ^ false ].
	^ true
]

{ #category : 'initialization' }
DLRecordArithmetic >> setType: aType program: aProgram [

	type := aType.
	program := aProgram
]

{ #category : 'private' }
DLRecordArithmetic >> store: someValues in: someFields ifNot: aBlock [
	"Each value as a column of the type of its field would keep it."

	^ someValues
		  with: someFields
		  collect: [ :value :field |
		  (program arithmeticFor: (program types kindOf: field typeName)) stored: value ifNot: [ ^ aBlock value ] ]
]

{ #category : 'conversions' }
DLRecordArithmetic >> stored: aValue ifNot: aBlock [
	"The type says which fields the value has."

	aValue ifNil: [ ^ type hasNil ifFalse: [ aBlock value ] ].
	^ program records
		  whileReading: aValue
		  do: [
				  type
					  open: aValue
					  do: [ :tag :fields :values | program records tag: tag withAll: (self store: values in: fields ifNot: [ ^ aBlock value ]) ]
					  ifNot: aBlock ]
		  ifInItself: aBlock
]

{ #category : 'accessing' }
DLRecordArithmetic >> type [

	^ type
]
