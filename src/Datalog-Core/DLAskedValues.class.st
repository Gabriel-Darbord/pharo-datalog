"
I am the relation of a question that has the values asked for in some columns of another relation, such as `?reaches[1]`. The planner takes me for a small relation, because it is why I exist. #DLMagic makes me.
"
Class {
	#name : 'DLAskedValues',
	#superclass : 'DLRelation',
	#category : 'Datalog-Core-Relations',
	#package : 'Datalog-Core',
	#tag : 'Relations'
}

{ #category : 'planning' }
DLAskedValues >> expectedSize [

	^ 100
]

{ #category : 'testing' }
DLAskedValues >> isAskedValues [

	^ true
]
