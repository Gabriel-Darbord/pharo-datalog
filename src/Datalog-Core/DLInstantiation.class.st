"
I am an `.init` of a text: `.init calls = Graph<symbol>`. A `DLInstance` is what is made from me; there are many when I am in a component that has many instances.
"
Class {
	#name : 'DLInstantiation',
	#superclass : 'DLComponentReference',
	#instVars : [
		'instanceName'
	],
	#category : 'Datalog-Core-Components',
	#package : 'Datalog-Core',
	#tag : 'Components'
}

{ #category : 'instance creation' }
DLInstantiation class >> name: aString of: aReference [

	^ (self componentName: aReference componentName arguments: aReference arguments)
		  setInstanceName: aString;
		  yourself
]

{ #category : 'accessing' }
DLInstantiation >> instanceName [

	^ instanceName
]

{ #category : 'initialization' }
DLInstantiation >> setInstanceName: aString [

	instanceName := aString
]

{ #category : 'printing' }
DLInstantiation >> writeOn: aStream [

	aStream
		nextPutAll: '.init ';
		nextPutAll: instanceName;
		nextPutAll: ' = '.
	super writeOn: aStream
]
