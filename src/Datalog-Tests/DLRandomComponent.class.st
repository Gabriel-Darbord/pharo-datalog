"
I am a component of a random program. My parameter is a type, `K`.

My inputs get their facts from outside, and my rules fill my own relations. I can inherit from another component and replace the rules of one of its relations. Or I can have an instance of it in me, whose inputs I fill.
"
Class {
	#name : 'DLRandomComponent',
	#superclass : 'Object',
	#instVars : [
		'name',
		'inputs',
		'own',
		'base',
		'overridden',
		'nested'
	],
	#category : 'Datalog-Tests-Random',
	#package : 'Datalog-Tests',
	#tag : 'Random'
}

{ #category : 'accessing' }
DLRandomComponent >> base [

	^ base
]

{ #category : 'accessing' }
DLRandomComponent >> base: aComponent overridden: aRelationOrNil [
	"The inputs are inherited."

	base := aComponent.
	overridden := aRelationOrNil
]

{ #category : 'accessing' }
DLRandomComponent >> derived [
	"All that my rules can read, but for my inputs."

	^ own , (base ifNil: [ #(  ) ] ifNotNil: [ base derived ]) , (nested ifNil: [ #(  ) ] ifNotNil: [ nested relations ])
]

{ #category : 'accessing' }
DLRandomComponent >> filled [
	"The relations that have rules in me."

	^ own , (nested ifNil: [ #(  ) ] ifNotNil: [ nested inputs ]) , (overridden ifNil: [ #(  ) ] ifNotNil: [ { overridden } ])
]

{ #category : 'initialization' }
DLRandomComponent >> initialize [

	super initialize.
	inputs := #(  ).
	own := #(  )
]

{ #category : 'accessing' }
DLRandomComponent >> inputs [

	^ base ifNil: [ inputs ] ifNotNil: [ base inputs ]
]

{ #category : 'accessing' }
DLRandomComponent >> inputs: someRelations [

	inputs := someRelations
]

{ #category : 'accessing' }
DLRandomComponent >> name [

	^ name
]

{ #category : 'accessing' }
DLRandomComponent >> name: aString [

	name := aString
]

{ #category : 'accessing' }
DLRandomComponent >> nested [

	^ nested
]

{ #category : 'accessing' }
DLRandomComponent >> nested: anInstance [

	nested := anInstance
]

{ #category : 'accessing' }
DLRandomComponent >> overridden [

	^ overridden
]

{ #category : 'accessing' }
DLRandomComponent >> own [

	^ own
]

{ #category : 'accessing' }
DLRandomComponent >> own: someRelations [

	own := someRelations
]
