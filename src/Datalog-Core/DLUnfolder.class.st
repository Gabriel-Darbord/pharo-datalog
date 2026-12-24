"
I take away the records that a rule only names to compare them, as Souffle does. Such a record needs no type.
	p(x) :- q(y), [x, 1] = [y, z], z = 1.
is the same as
	p(x) :- q(y), x = y, 1 = z, z = 1.
Two records are different as soon as two of their values are: `!=` gives a clause for each pair of values.
A variable without a type that is equal to a record is only a name for it, and I put the record in its place.
"
Class {
	#name : 'DLUnfolder',
	#superclass : 'Object',
	#instVars : [
		'program'
	],
	#category : 'Datalog-Core-Analysis',
	#package : 'Datalog-Core',
	#tag : 'Analysis'
}

{ #category : 'instance creation' }
DLUnfolder class >> in: aProgram [

	^ self new
		  setProgram: aProgram;
		  yourself
]

{ #category : 'testing' }
DLUnfolder >> comparesRecord: aLiteral [

	^ aLiteral isComparison and: [
		  (aLiteral isEquality or: [ aLiteral operator = '!=' ]) and: [ aLiteral left isRecord or: [ aLiteral right isRecord ] ] ]
]

{ #category : 'testing' }
DLUnfolder >> namesRecord: aLiteral [
	"A value of a sum type always has a type, and needs no other name."

	^ aLiteral isEquality and: [
			  (aLiteral children anySatisfy: [ :each | each isVariable ]) and: [
				  aLiteral children anySatisfy: [ :each | each isRecord and: [ each tag isNil ] ] ] ]
]

{ #category : 'private' }
DLUnfolder >> put: aRecord inPlaceOf: aVariable in: aClause [

	^ aClause transform: [ :each |
			  (each isVariable and: [ each name = aVariable name ])
				  ifTrue: [ aRecord ]
				  ifFalse: [ each ] ]
]

{ #category : 'private' }
DLUnfolder >> replaceAliasOf: aClause [
	"The equality becomes one between the record and itself, so what is inside is still checked."

	| typing grounding |
	(aClause literals anySatisfy: [ :each | self namesRecord: each ]) ifFalse: [ ^ nil ].
	typing := DLTyping constrain: aClause in: program.
	typing isTyped ifFalse: [ ^ nil ].
	grounding := DLGrounding in: program literals: aClause literals.
	aClause literals do: [ :literal |
			(self namesRecord: literal) ifTrue: [
					| variable record |
					variable := literal children detect: [ :each | each isVariable ].
					record := literal children detect: [ :each | each isRecord ].
					((typing typesOf: variable) isNil and: [
						 (grounding names includes: variable name) and: [ (record variableNames includes: variable name) not ] ]) ifTrue: [
						^ { (self put: record inPlaceOf: variable in: aClause) } ] ] ].
	^ nil
]

{ #category : 'initialization' }
DLUnfolder >> setProgram: aProgram [

	program := aProgram
]

{ #category : 'unfolding' }
DLUnfolder >> unfold: aClause [
	"Answer the clauses that say the same. Each turn takes away a literal or a variable, so this ends."

	| waiting done |
	(aClause literals anySatisfy: [ :each | self comparesRecord: each ]) ifFalse: [ ^ { aClause } ].
	done := OrderedCollection new.
	waiting := OrderedCollection with: aClause.
	[ waiting isEmpty ] whileFalse: [
			| clause simpler |
			clause := waiting removeFirst.
			simpler := (self unfoldLiteralOf: clause) ifNil: [ self replaceAliasOf: clause ].
			simpler ifNil: [ done add: clause ] ifNotNil: [ waiting addAllFirst: simpler ] ].
	^ done
]

{ #category : 'private' }
DLUnfolder >> unfoldLiteralOf: aClause [
	"Answer a clause for each way to say the first literal that I can say otherwise, or nil."

	aClause literals withIndexDo: [ :literal :index |
			(self waysToSay: literal) ifNotNil: [ :ways |
					| before after |
					before := aClause literals first: index - 1.
					after := aClause literals allButFirst: index.
					^ ways collect: [ :each | aClause head: aClause head literals: before , each , after ] ] ].
	^ nil
]

{ #category : 'private' }
DLUnfolder >> waysToSay: aLiteral [
	"Answer lists of literals, one of which must be true, or nil when the literal is to stay."

	| left right pairs |
	(self comparesRecord: aLiteral) ifFalse: [ ^ nil ].
	left := aLiteral left.
	right := aLiteral right.
	(aLiteral isEquality and: [ left isUnnamed or: [ right isUnnamed ] ]) ifTrue: [ ^ #( #(  ) ) ].
	(left isRecord and: [ right isRecord and: [ left tag isNil and: [ left fits: right ] ] ]) ifFalse: [ ^ nil ].
	left arguments ifEmpty: [ ^ { { (DLTruth value: aLiteral isEquality) } } ].
	pairs := left arguments with: right arguments collect: [ :one :other |
			         aLiteral copy
				         setLeft: one operator: aLiteral operator right: other;
				         yourself ].
	^ aLiteral isEquality
		  ifTrue: [ { pairs asArray } ]
		  ifFalse: [ pairs collect: [ :each | { each } ] as: Array ]
]
