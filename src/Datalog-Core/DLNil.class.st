"
I am `nil`, the record that is none.
"
Class {
	#name : 'DLNil',
	#superclass : 'DLConstant',
	#category : 'Datalog-Core-Terms',
	#package : 'Datalog-Core',
	#tag : 'Terms'
}

{ #category : 'visiting' }
DLNil >> accept: aVisitor [

	^ aVisitor visitNil: self
]
