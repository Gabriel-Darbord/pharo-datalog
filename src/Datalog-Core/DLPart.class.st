"
I am the part of a relation that a question needs, such as `reaches[1]`. #DLMagic makes me. A proof says that my facts are those of the #whole relation, which they are.
"
Class {
	#name : 'DLPart',
	#superclass : 'DLRelation',
	#instVars : [
		'whole'
	],
	#category : 'Datalog-Core-Relations',
	#package : 'Datalog-Core',
	#tag : 'Relations'
}

{ #category : 'accessing' }
DLPart >> whole [

	^ whole
]

{ #category : 'accessing' }
DLPart >> whole: aRelation [

	whole := aRelation
]
