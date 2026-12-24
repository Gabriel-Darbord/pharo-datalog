"
I am several views seen as one. I show a relation as it was before a change: what is left of it, with what was removed.
"
Class {
	#name : 'DLUnionView',
	#superclass : 'Object',
	#instVars : [
		'parts'
	],
	#category : 'Datalog-Core-Storage',
	#package : 'Datalog-Core',
	#tag : 'Storage'
}

{ #category : 'instance creation' }
DLUnionView class >> of: someViews [

	^ self new
		  parts: someViews;
		  yourself
]

{ #category : 'testing' }
DLUnionView >> isEmpty [

	^ parts allSatisfy: [ :each | each isEmpty ]
]

{ #category : 'accessing' }
DLUnionView >> parts [

	^ parts
]

{ #category : 'accessing' }
DLUnionView >> parts: someViews [

	parts := someViews
]
