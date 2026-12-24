"
I am a record in a rule: `[head, tail]`.
When my arguments have values, I make a record. When the record is known, I take it apart, and give a value to each of my variables. In Pharo:
	program rule: [ :h :t | (first @ { h }) if: list @ { (DLTerm record: { h. t }) } ]
"
Class {
	#name : 'DLRecordTerm',
	#superclass : 'DLTerm',
	#instVars : [
		'arguments'
	],
	#category : 'Datalog-Core-Terms',
	#package : 'Datalog-Core',
	#tag : 'Terms'
}

{ #category : 'instance creation' }
DLRecordTerm class >> arguments: someObjects [

	^ self new
		  setArguments: (someObjects collect: [ :each | DLTerm from: each ]);
		  yourself
]

{ #category : 'instance creation' }
DLRecordTerm class >> tag: aStringOrNil arguments: someObjects [
	"With nil, a plain record."

	^ aStringOrNil ifNil: [ self arguments: someObjects ] ifNotNil: [
			  (DLBranchTerm arguments: someObjects)
				  setTag: aStringOrNil asString;
				  yourself ]
]

{ #category : 'visiting' }
DLRecordTerm >> accept: aVisitor [

	^ aVisitor visitRecord: self
]

{ #category : 'accessing' }
DLRecordTerm >> arguments [

	^ arguments
]

{ #category : 'converting' }
DLRecordTerm >> asConstantIn: aProgram [
	"Answer a constant with the record when all my values are known, and me otherwise."

	^ (arguments allSatisfy: [ :each | each isConstant ])
		  ifTrue: [ DLConstant value: (aProgram records tag: self tag withAll: (arguments collect: [ :each | each value ])) ]
		  ifFalse: [ self ]
]

{ #category : 'accessing' }
DLRecordTerm >> children [

	^ arguments
]

{ #category : 'evaluation' }
DLRecordTerm >> expressionIn: aScope [

	^ DLMakeRecord new
		  setRecords: aScope records arguments: (arguments collect: [ :each | each expressionIn: aScope ]);
		  yourself
]

{ #category : 'testing' }
DLRecordTerm >> fits: aRecordTerm [
	"Can both be the same record?"

	^ aRecordTerm isRecord and: [ self tag = aRecordTerm tag and: [ arguments size = aRecordTerm arguments size ] ]
]

{ #category : 'testing' }
DLRecordTerm >> isComputedAlone [

	^ true
]

{ #category : 'testing' }
DLRecordTerm >> isRecord [

	^ true
]

{ #category : 'initialization' }
DLRecordTerm >> setArguments: someTerms [

	arguments := someTerms asArray
]

{ #category : 'accessing' }
DLRecordTerm >> tag [
	"The name of the branch of a sum type, or nil."

	^ nil
]

{ #category : 'copying' }
DLRecordTerm >> withChildren: someNodes [

	^ self copy
		  setArguments: someNodes;
		  yourself
]

{ #category : 'printing' }
DLRecordTerm >> writeOn: aStream [

	aStream nextPut: $[.
	self writeAll: arguments on: aStream.
	aStream nextPut: $]
]
