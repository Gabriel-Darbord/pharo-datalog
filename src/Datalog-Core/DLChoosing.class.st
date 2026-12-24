"
I keep the smallest value or the largest one. Without any value there is none.
"
Class {
	#name : 'DLChoosing',
	#superclass : 'DLAccumulator',
	#instVars : [
		'selector',
		'best',
		'empty'
	],
	#category : 'Datalog-Core-Execution',
	#package : 'Datalog-Core',
	#tag : 'Execution'
}

{ #category : 'accumulating' }
DLChoosing >> add: aValue [

	(empty or: [ aValue perform: selector with: best ]) ifFalse: [ ^ self ].
	best := aValue.
	empty := false
]

{ #category : 'testing' }
DLChoosing >> hasResult [

	^ empty not
]

{ #category : 'accumulating' }
DLChoosing >> reset [

	empty := true.
	best := nil
]

{ #category : 'accessing' }
DLChoosing >> result [

	^ best
]

{ #category : 'initialization' }
DLChoosing >> selector: aSymbol [
	"`<` to keep the smallest value, `>` for the largest."

	selector := aSymbol
]
