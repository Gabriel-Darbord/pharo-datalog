"
I stand for any value. Two variables of one rule with the same name have the same value.
"
Class {
	#name : 'DLVariable',
	#superclass : 'DLTerm',
	#instVars : [
		'name'
	],
	#category : 'Datalog-Core-Terms',
	#package : 'Datalog-Core',
	#tag : 'Terms'
}

{ #category : 'instance creation' }
DLVariable class >> named: aString [

	^ self new
		  name: aString;
		  yourself
]

{ #category : 'comparing' }
DLVariable >> = anObject [

	^ self class = anObject class and: [ name = anObject name ]
]

{ #category : 'visiting' }
DLVariable >> accept: aVisitor [

	^ aVisitor visitVariable: self
]

{ #category : 'compiling' }
DLVariable >> expressionIn: aScope [

	^ aScope readOf: name
]

{ #category : 'comparing' }
DLVariable >> hash [

	^ name hash
]

{ #category : 'testing' }
DLVariable >> isSimple [

	^ true
]

{ #category : 'testing' }
DLVariable >> isVariable [

	^ true
]

{ #category : 'accessing' }
DLVariable >> name [

	^ name
]

{ #category : 'accessing' }
DLVariable >> name: aString [

	name := aString
]

{ #category : 'typing' }
DLVariable >> typeKey [

	^ name
]

{ #category : 'printing' }
DLVariable >> writeOn: aStream [

	aStream nextPutAll: name
]
