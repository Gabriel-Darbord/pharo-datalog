"
I give a place of the frame to each variable of a plan, and to its expressions what they need from the program.
"
Class {
	#name : 'DLScope',
	#superclass : 'Object',
	#instVars : [
		'program',
		'registers'
	],
	#category : 'Datalog-Core-Planning',
	#package : 'Datalog-Core',
	#tag : 'Planning'
}

{ #category : 'instance creation' }
DLScope class >> on: aProgram [

	^ self new setProgram: aProgram
]

{ #category : 'accessing' }
DLScope >> arithmeticFor: aKindOrNil [

	^ program arithmeticFor: aKindOrNil
]

{ #category : 'accessing' }
DLScope >> counter [

	^ program counter
]

{ #category : 'accessing' }
DLScope >> readOf: aName [

	^ DLRead new
		  register: (self registerOf: aName);
		  yourself
]

{ #category : 'accessing' }
DLScope >> records [

	^ program records
]

{ #category : 'accessing' }
DLScope >> registerOf: aName [

	^ registers at: aName ifAbsentPut: [ registers size + 1 ]
]

{ #category : 'accessing' }
DLScope >> round [

	^ program round
]

{ #category : 'initialization' }
DLScope >> setProgram: aProgram [

	program := aProgram.
	registers := Dictionary new
]

{ #category : 'accessing' }
DLScope >> size [

	^ registers size
]

{ #category : 'accessing' }
DLScope >> valuesIn: aFrame [
	"What the frame has for each variable."

	^ registers collect: [ :each | aFrame at: each ]
]
