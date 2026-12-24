"
I am a value of a sum type in a rule: `$Circle(radius)`. In Pharo:
	program rule: [ :r | (size @ { r }) if: shape @ { (DLTerm branch: 'Circle' with: { r }) } ]
"
Class {
	#name : 'DLBranchTerm',
	#superclass : 'DLRecordTerm',
	#instVars : [
		'tag'
	],
	#category : 'Datalog-Core-Terms',
	#package : 'Datalog-Core',
	#tag : 'Terms'
}

{ #category : 'visiting' }
DLBranchTerm >> accept: aVisitor [

	^ aVisitor visitBranch: self
]

{ #category : 'evaluation' }
DLBranchTerm >> expressionIn: aScope [

	^ DLMakeBranch new
		  setRecords: aScope records arguments: (arguments collect: [ :each | each expressionIn: aScope ]);
		  setTag: tag;
		  yourself
]

{ #category : 'initialization' }
DLBranchTerm >> setTag: aString [

	tag := aString
]

{ #category : 'accessing' }
DLBranchTerm >> tag [

	^ tag
]

{ #category : 'copying' }
DLBranchTerm >> takeNamesFrom: aRenaming [

	tag := aRenaming typeInRule: tag
]

{ #category : 'printing' }
DLBranchTerm >> writeOn: aStream [

	aStream
		nextPut: $$;
		nextPutAll: tag;
		nextPut: $(.
	self writeAll: arguments on: aStream.
	aStream nextPut: $)
]
