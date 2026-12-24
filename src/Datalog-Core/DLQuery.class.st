"
I am a question to a program: a small program of one rule, whose head has the variables that are asked for.

	(DLQuery to: program literal: (reaches @ { 'start'. DLVariable named: #x }) names: #( x )) answers

I see the relations of the program, and I have some of my own. #DLMagic makes these from the rules of the program, so that only the facts that the question needs are computed. What the program has already computed, I use as it is.

My relations are gone with me: a question asked twice is computed twice.
"
Class {
	#name : 'DLQuery',
	#superclass : 'DLProgram',
	#instVars : [
		'outer',
		'openClauses'
	],
	#category : 'Datalog-Core-Evaluation',
	#package : 'Datalog-Core',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
DLQuery class >> to: aProgram ask: aBlockOrString [
	"The arguments of a block, or the variables of a text, are what is asked for."

	| variables body |
	aBlockOrString isString ifTrue: [
			body := (DLParser on: aBlockOrString) parseQuestion.
			^ self to: aProgram literal: body names: body outerVariableNames ].
	variables := aBlockOrString argumentNames collect: [ :each | DLVariable named: each asSymbol ] as: Array.
	^ self to: aProgram literal: (aBlockOrString valueWithArguments: variables) names: (variables collect: [ :each | each name ])
]

{ #category : 'instance creation' }
DLQuery class >> to: aProgram literal: aBody names: someNames [
	"The body is a literal, or a collection of literals that must all be true. The names are those of the variables that are asked for."

	^ self new setOuter: aProgram body: aBody names: someNames
]

{ #category : 'private' }
DLQuery >> addAskedOf: aRelation named: aString columns: someNumbers [

	self addRelation: (DLAskedValues named: aString madeOf: (someNumbers collect: [ :each | aRelation columns at: each ]) in: self)
]

{ #category : 'private' }
DLQuery >> addGivenOf: aRelation named: aString [

	relations at: aString ifAbsent: [ self addRelation: (aRelation givenIn: self named: aString) ]
]

{ #category : 'private' }
DLQuery >> addPartOf: aRelation named: aString [

	self addRelation: (DLRelation named: aString madeOf: aRelation columns in: self)
]

{ #category : 'accessing' }
DLQuery >> answer [

	^ self relationNamed: '?'
]

{ #category : 'accessing' }
DLQuery >> answers [
	"The facts of the answer, each with a value for each name."

	^ outer answering: [ self answer asArray ]
]

{ #category : 'accessing' }
DLQuery >> arithmeticFor: aKindOrNil [

	^ outer arithmeticFor: aKindOrNil
]

{ #category : 'evaluation' }
DLQuery >> clauses [
	"The rules of a relation that only completes others are looked at together with the question."

	^ super clauses , openClauses
]

{ #category : 'accessing' }
DLQuery >> counter [

	^ outer counter
]

{ #category : 'accessing' }
DLQuery >> growthLimit [

	^ outer growthLimit
]

{ #category : 'evaluation' }
DLQuery >> layersOf: someClauses [

	^ super layersOf: ((DLMagic for: self) rewrite: someClauses)
]

{ #category : 'evaluation' }
DLQuery >> prepare [

	components ifNotNil: [ ^ self ].
	outer prepare.
	openClauses := outer openClauses.
	super prepare
]

{ #category : 'declaring' }
DLQuery >> relationNamed: aName ifAbsent: aBlock [

	^ relations at: aName asString ifAbsent: [ outer relationNamed: aName ifAbsent: aBlock ]
]

{ #category : 'initialization' }
DLQuery >> setOuter: aProgram body: aBody names: someNames [

	outer := aProgram.
	self addRelation: (DLAnswer named: '?' columns: someNames in: self).
	self addRule: ((DLAtom relation: '?' arguments: (someNames collect: [ :each | DLVariable named: each ])) if: aBody)
]

{ #category : 'accessing' }
DLQuery >> types [

	^ outer types
]

{ #category : 'accessing' }
DLQuery >> wordSize [

	^ outer wordSize
]
