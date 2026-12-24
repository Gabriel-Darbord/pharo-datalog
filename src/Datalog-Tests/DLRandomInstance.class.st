"
I am an instance of a component of a random program: `.init i1 = C1<number>`. My relations have their full names, the type of my argument in the place of the parameter, and a layer more than in the component, since the ones around me fill my inputs.
"
Class {
	#name : 'DLRandomInstance',
	#superclass : 'Object',
	#instVars : [
		'name',
		'component',
		'argument'
	],
	#category : 'Datalog-Tests-Random',
	#package : 'Datalog-Tests',
	#tag : 'Random'
}

{ #category : 'instance creation' }
DLRandomInstance class >> name: aString of: aComponent with: aType [

	^ self new setName: aString component: aComponent argument: aType
]

{ #category : 'accessing' }
DLRandomInstance >> inputs [
	"Those that are filled from outside."

	^ self mine: component inputs
]

{ #category : 'accessing' }
DLRandomInstance >> mine: someRelations [

	^ someRelations collect: [ :each | each named: name , '.' , each name argument: argument ]
]

{ #category : 'accessing' }
DLRandomInstance >> relations [

	^ self mine: component inputs , component derived
]

{ #category : 'initialization' }
DLRandomInstance >> setName: aString component: aComponent argument: aType [

	name := aString.
	component := aComponent.
	argument := aType
]

{ #category : 'accessing' }
DLRandomInstance >> text [

	^ String streamContents: [ :stream | stream << '.init ' << name << ' = ' << component name << '<' << argument << '>' ]
]
