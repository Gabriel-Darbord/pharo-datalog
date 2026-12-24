"
I find the relations that are declared `inline` and that Soufflé could not replace by their rules.

This engine computes these relations as the others, so it could do without me. I am here so that a program that it accepts is one that Soufflé accepts.
"
Class {
	#name : 'DLInlineChecker',
	#superclass : 'DLChecker',
	#instVars : [
		'names'
	],
	#category : 'Datalog-Core-Analysis',
	#package : 'Datalog-Core',
	#tag : 'Analysis'
}

{ #category : 'testing' }
DLInlineChecker >> bringsVariables: aClause [

	| known |
	known := aClause head variableNames.
	^ aClause literals anySatisfy: [ :each | (each variableNames copyWithoutAll: known) isNotEmpty ]
]

{ #category : 'checking' }
DLInlineChecker >> check [

	names := program relations select: [ :each | each isInline ] thenCollect: [ :each | each name ].
	names ifEmpty: [ ^ self ].
	self checkFiles.
	self checkCycles.
	self checkCounters.
	self checkNegations.
	self checkSubsumptions.
	self checkAggregates
]

{ #category : 'checking' }
DLInlineChecker >> checkAggregates [

	program rules do: [ :rule |
			(self aggregatesAtopOf: rule) do: [ :aggregate |
					aggregate nodesDo: [ :each |
						(each isAtom and: [ self isInline: each ]) ifTrue: [ self say: 'it is in an aggregate' at: (self placed: each or: rule) ] ] ] ]
]

{ #category : 'checking' }
DLInlineChecker >> checkCounterIn: aNode [

	aNode nodesDo: [ :each | each isCounter ifTrue: [ self say: 'it is used with autoinc()' at: (self placed: each or: aNode) ] ]
]

{ #category : 'checking' }
DLInlineChecker >> checkCounters [

	program rules do: [ :rule |
			rule nodesDo: [ :node | (node isAtom and: [ self isInline: node ]) ifTrue: [ self checkCounterIn: node ] ].
			(rule heads anySatisfy: [ :each | self isInline: each ]) ifTrue: [ self checkCounterIn: rule ] ]
]

{ #category : 'checking' }
DLInlineChecker >> checkCycles [

	| layers |
	layers := DLLayers
		          of: ((program rules flatCollect: [ :each | each clauses ]) select: [ :each | self isInline: each head ])
		          in: program.
	layers groups do: [ :group |
			(layers clauses anySatisfy: [ :each | (group includes: each head relationName) and: [ layers isRecursive: each ] ]) ifTrue: [
				self say: (', ' join: group) , ' depends on itself' at: (program relationNamed: group sorted first) ] ]
]

{ #category : 'checking' }
DLInlineChecker >> checkFiles [

	program directives do: [ :each |
			(each kind ~= #limitsize and: [ names includes: each relationName ]) ifTrue: [
				self say: each relationName , ' is read from a file or written to a file' at: (program relationNamed: each relationName) ] ]
]

{ #category : 'checking' }
DLInlineChecker >> checkNegations [
	"A denied relation cannot bring new variables."

	| opaque |
	opaque := (program rules flatCollect: [ :each | each clauses ])
		          select: [ :each | self bringsVariables: each ]
		          thenCollect: [ :each | each head relationName ].
	program rules do: [ :rule |
			rule nodesDo: [ :each |
					each isNegation ifTrue: [
							((self isInline: each atom) and: [ opaque includes: each atom relationName ]) ifTrue: [
								self say: 'it is denied, and its rules have variables that are not in their heads' at: (self placed: each or: rule) ].
							((self isInline: each atom) and: [ each atom arguments anySatisfy: [ :argument | self hasUnnamed: argument ] ]) ifTrue: [
								self say: 'it is denied with _' at: (self placed: each or: rule) ] ] ] ]
]

{ #category : 'checking relations' }
DLInlineChecker >> checkSubsumptions [

	program rules do: [ :each |
			(each isSubsumption and: [ self isInline: each lesser ]) ifTrue: [
				self say: 'a rule with <= compares its facts' at: (self placed: each lesser or: each) ] ]
]

{ #category : 'testing' }
DLInlineChecker >> hasUnnamed: aTerm [

	aTerm outerNodesDo: [ :each | each isUnnamed ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'testing' }
DLInlineChecker >> isInline: anAtom [

	^ names includes: anAtom relationName
]

{ #category : 'reporting' }
DLInlineChecker >> say: aString at: aNode [

	self report: #inline text: 'A relation cannot be inline here: ' , aString at: aNode
]
