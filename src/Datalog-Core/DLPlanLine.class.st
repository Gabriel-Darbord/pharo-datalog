"
I am the line `.plan 0:(2,1), 1:(1,2)` after a rule: an order for the atoms of the body, for each version of the rule.

The planner finds the orders alone, so nobody follows me. But I am checked: an order that Souffle refuses is refused here too.
"
Class {
	#name : 'DLPlanLine',
	#superclass : 'DLNode',
	#instVars : [
		'orders'
	],
	#category : 'Datalog-Core-Rules',
	#package : 'Datalog-Core',
	#tag : 'Rules'
}

{ #category : 'instance creation' }
DLPlanLine class >> orders: aDictionary [

	^ self new
		  orders: aDictionary;
		  yourself
]

{ #category : 'accessing' }
DLPlanLine >> orders [
	"By number of version, the numbers of the atoms."

	^ orders
]

{ #category : 'accessing' }
DLPlanLine >> orders: aDictionary [

	orders := aDictionary
]

{ #category : 'printing' }
DLPlanLine >> writeOn: aStream [

	aStream nextPutAll: '.plan '.
	orders associations
		do: [ :each |
				aStream
					print: each key;
					nextPutAll: ':('.
				each value do: [ :number | aStream print: number ] separatedBy: [ aStream nextPut: $, ].
				aStream nextPut: $) ]
		separatedBy: [ aStream nextPutAll: ', ' ]
]
