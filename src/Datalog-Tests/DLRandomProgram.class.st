"
I write a small program at random, in the syntax of Soufflé, always the same one for a seed.

Some relations have only facts, and the others only rules. The rules have recursion, negation, comparisons, arithmetic, text functions and aggregates. A relation has a layer: a negation and an aggregate use only the layers below, so the program has no cycle through them. The numbers that a rule computes are taken modulo a small number, so the program ends.

	(DLRandomProgram seed: 42) text

I am used to compare the engine with Soufflé, and to check the changes and the proofs.
"
Class {
	#name : 'DLRandomProgram',
	#superclass : 'Object',
	#instVars : [
		'random',
		'stream',
		'given',
		'derived',
		'known',
		'seed'
	],
	#category : 'Datalog-Tests-Random',
	#package : 'Datalog-Tests',
	#tag : 'Random'
}

{ #category : 'instance creation' }
DLRandomProgram class >> seed: anInteger [

	^ self new setSeed: anInteger
]

{ #category : 'writing' }
DLRandomProgram >> addComputedTo: someParts [
	"A variable that gets its value from the others."

	| left right name |
	left := self knownNameOf: #number.
	right := self knownNameOf: #number.
	left ifNil: [ ^ self ].
	name := (self chance: 80)
		        ifTrue: [ 'v' ]
		        ifFalse: [ self knownNameOf: #number ].
	someParts add: (String streamContents: [ :aStream |
			 aStream << name << ' = (' << left << ' ' << (#( '+' '-' '*' 'band' 'bor' 'bxor' ) atRandom: random) << ' ' << right << ') % 7' ]).
	(known at: #number) add: name
]

{ #category : 'choosing' }
DLRandomProgram >> bodyBelow: anInteger strictlyBelow: anotherInteger [
	"The atoms come first, because the other parts use the variables that they give a value to. The order is then mixed."

	| parts candidates |
	parts := OrderedCollection new.
	candidates := self relationsBelow: anInteger.
	(random nextInteger: 3) timesRepeat: [ parts add: (self part: [ self writeAtomOf: (candidates atRandom: random) ]) ].
	(self chance: 35) ifTrue: [ self addComputedTo: parts ].
	(self chance: 30) ifTrue: [ parts add: (self part: [ self writeAggregateBelow: anotherInteger ]) ].
	(self chance: 35) ifTrue: [ parts add: (self part: [ self writeNegationBelow: anotherInteger ]) ].
	(self chance: 35) ifTrue: [ parts add: (self part: [ self writeComparison ]) ].
	^ ', ' join: (parts asArray shuffledBy: random)
]

{ #category : 'choosing' }
DLRandomProgram >> bodyOf: aRandomRelation [

	^ self bodyBelow: aRandomRelation layer + 1 strictlyBelow: aRandomRelation layer
]

{ #category : 'choosing' }
DLRandomProgram >> chance: aPercentage [

	^ (random nextInteger: 100) <= aPercentage
]

{ #category : 'choosing' }
DLRandomProgram >> chooseRelations [

	given := (1 to: 2 + (random nextInteger: 2)) collect: [ :each | self relation: 'e' , each printString layer: 0 ].
	derived := (1 to: 2 + (random nextInteger: 3)) collect: [ :each |
		           self relation: 'r' , each printString layer: (random nextInteger: self layerCount) ]
]

{ #category : 'choosing' }
DLRandomProgram >> chooseType [

	^ (self chance: 70)
		  ifTrue: [ #number ]
		  ifFalse: [ #symbol ]
]

{ #category : 'choosing' }
DLRandomProgram >> constantOf: aType [

	^ aType = #number
		  ifTrue: [ (random nextInteger: 7) - 1 ]
		  ifFalse: [ #( 'a' 'b' 'ab' 'c' 'ba' ) atRandom: random ]
]

{ #category : 'writing' }
DLRandomProgram >> declare: aRandomRelation [

	self write: '.decl ' , aRandomRelation name columns: aRandomRelation types words: ''
]

{ #category : 'accessing' }
DLRandomProgram >> derivedNames [

	^ derived collect: [ :each | each name ]
]

{ #category : 'choosing' }
DLRandomProgram >> factOf: aRandomRelation [

	^ aRandomRelation types collect: [ :each | self constantOf: each ] as: Array
]

{ #category : 'writing' }
DLRandomProgram >> forgetNames [

	known := Dictionary new.
	self types do: [ :each | known at: each put: Set new ]
]

{ #category : 'accessing' }
DLRandomProgram >> given [
	"The relations that have only facts."

	^ given
]

{ #category : 'writing' }
DLRandomProgram >> headNameOf: aRandomRelation [

	^ aRandomRelation name
]

{ #category : 'choosing' }
DLRandomProgram >> knownNameOf: aType [
	"A variable that has a value already, or nil."

	^ (known at: aType) ifNotEmpty: [ :names | names asArray sorted atRandom: random ] ifEmpty: [ nil ]
]

{ #category : 'choosing' }
DLRandomProgram >> layerCount [

	^ 3
]

{ #category : 'choosing' }
DLRandomProgram >> nameOf: aType [

	^ (aType = #number
		   ifTrue: [ #( 'x' 'y' 'z' 'w' ) ]
		   ifFalse: [ #( 's' 't' ) ]) atRandom: random
]

{ #category : 'writing' }
DLRandomProgram >> part: aBlock [

	| outer |
	outer := stream.
	^ [
		  String streamContents: [ :inner |
				  stream := inner.
				  aBlock value ] ] ensure: [ stream := outer ]
]

{ #category : 'choosing' }
DLRandomProgram >> relation: aString layer: anInteger [

	| arity |
	arity := (self chance: 55)
		         ifTrue: [ 2 ]
		         ifFalse: [ random nextInteger: 3 ].
	^ DLRandomRelation name: aString types: ((1 to: arity) collect: [ :each | self chooseType ]) layer: anInteger
]

{ #category : 'choosing' }
DLRandomProgram >> relationsBelow: anInteger [

	^ given , (derived select: [ :each | each layer < anInteger ])
]

{ #category : 'accessing' }
DLRandomProgram >> seed [

	^ seed
]

{ #category : 'initialization' }
DLRandomProgram >> setSeed: anInteger [

	seed := anInteger.
	random := Random seed: anInteger.
	self chooseRelations
]

{ #category : 'accessing' }
DLRandomProgram >> text [

	^ String streamContents: [ :aStream |
			  stream := aStream.
			  self writeText ]
]

{ #category : 'choosing' }
DLRandomProgram >> types [

	^ #( number symbol )
]

{ #category : 'writing' }
DLRandomProgram >> write: aString columns: someTypes words: anotherString [

	stream << aString << '('.
	someTypes doWithIndex: [ :type :index |
			index > 1 ifTrue: [ stream << ', ' ].
			stream << 'c' << index printString << ':' << type ].
	stream
		<< ')';
		<< anotherString;
		lf
]

{ #category : 'writing' }
DLRandomProgram >> writeAggregateBelow: anInteger [
	"The names inside are of two kinds: those that have a value outside too, and those of the aggregate alone."

	| relation operator outer isTargetPlaced |
	relation := (self relationsBelow: (anInteger max: 1)) atRandom: random.
	operator := #( 'count' 'sum' 'min' 'max' ) atRandom: random.
	(operator ~= 'count' and: [ (relation types includes: #number) not ]) ifTrue: [ operator := 'count' ].
	outer := known copy.
	stream << 'g = ' << operator.
	operator = 'count' ifFalse: [ stream << ' q' ].
	stream << ' : { ' << relation name << '('.
	isTargetPlaced := operator = 'count'.
	relation types
		do: [ :each |
				(isTargetPlaced not and: [ each = #number ])
					ifTrue: [
							isTargetPlaced := true.
							stream << 'q' ]
					ifFalse: [ self writeArgumentOfAggregateOf: each ] ]
		separatedBy: [ stream << ', ' ].
	stream << ') }'.
	(outer at: #number) add: 'g'
]

{ #category : 'writing' }
DLRandomProgram >> writeArgumentOfAggregateOf: aType [

	| name |
	name := self knownNameOf: aType.
	(name isNil or: [ self chance: 40 ]) ifTrue: [
			^ stream << ((self chance: 50)
				   ifTrue: [ '_' ]
				   ifFalse: [ 'only' , (aType first: 1) ]) ].
	stream << name
]

{ #category : 'writing' }
DLRandomProgram >> writeAtomOf: aRandomRelation [

	stream << aRandomRelation name << '('.
	aRandomRelation types do: [ :each | self writePatternOf: each ] separatedBy: [ stream << ', ' ].
	stream << ')'
]

{ #category : 'writing' }
DLRandomProgram >> writeComparison [

	| type name |
	type := (self chance: 75)
		        ifTrue: [ #number ]
		        ifFalse: [ #symbol ].
	name := self knownNameOf: type.
	name ifNil: [ ^ stream << '1 < 2' ].
	stream << name << ' ' << (#( '=' '!=' '<' '<=' '>' '>=' ) atRandom: random) << ' '.
	self writeKnownTermOf: type
]

{ #category : 'writing' }
DLRandomProgram >> writeConstant: aValue [

	aValue isString
		ifTrue: [ stream << '"' << aValue << '"' ]
		ifFalse: [ stream << aValue printString ]
]

{ #category : 'writing' }
DLRandomProgram >> writeFactOf: aRandomRelation [

	stream << aRandomRelation name << '('.
	(self factOf: aRandomRelation) do: [ :each | self writeConstant: each ] separatedBy: [ stream << ', ' ].
	stream
		<< ').';
		lf
]

{ #category : 'writing' }
DLRandomProgram >> writeFactsOf: aRandomRelation [

	(random nextInteger: 12) timesRepeat: [ self writeFactOf: aRandomRelation ]
]

{ #category : 'writing' }
DLRandomProgram >> writeKnownTermOf: aType [

	| name |
	name := self knownNameOf: aType.
	(name isNil or: [ self chance: 8 ]) ifTrue: [ ^ self writeConstant: (self constantOf: aType) ].
	(self chance: 12) ifFalse: [ ^ stream << name ].
	aType = #number
		ifTrue: [ stream << '(' << name << ' + ' << (random nextInteger: 5) printString << ') % 7' ]
		ifFalse: [ stream << 'substr(cat(' << name << ', "b"), 0, 2)' ]
]

{ #category : 'writing' }
DLRandomProgram >> writeNegationBelow: anInteger [

	| relation |
	relation := (self relationsBelow: (anInteger max: 1)) atRandom: random.
	stream << '!' << relation name << '('.
	relation types
		do: [ :each |
				(self chance: 15)
					ifTrue: [ stream << '_' ]
					ifFalse: [ self writeKnownTermOf: each ] ]
		separatedBy: [ stream << ', ' ].
	stream << ')'
]

{ #category : 'writing' }
DLRandomProgram >> writeOutputOf: aString [

	(stream << '.output ')
		<< aString;
		lf
]

{ #category : 'writing' }
DLRandomProgram >> writePatternOf: aType [

	| choice name |
	choice := random nextInteger: 100.
	choice <= 10 ifTrue: [ ^ stream << '_' ].
	choice <= 20 ifTrue: [ ^ self writeConstant: (self constantOf: aType) ].
	name := self nameOf: aType.
	(known at: aType) add: name.
	stream << name
]

{ #category : 'writing' }
DLRandomProgram >> writeRuleOf: aRandomRelation [

	| body |
	self forgetNames.
	body := self bodyOf: aRandomRelation.
	stream << (self headNameOf: aRandomRelation) << '('.
	aRandomRelation types do: [ :each | self writeKnownTermOf: each ] separatedBy: [ stream << ', ' ].
	(stream << ') :- ' << body)
		<< '.';
		lf
]

{ #category : 'writing' }
DLRandomProgram >> writeRulesOf: aRandomRelation [

	(random nextInteger: 3) timesRepeat: [ self writeRuleOf: aRandomRelation ]
]

{ #category : 'writing' }
DLRandomProgram >> writeText [

	given do: [ :each | self declare: each ].
	derived do: [ :each |
			self declare: each.
			self writeOutputOf: each name ].
	given do: [ :each | self writeFactsOf: each ].
	derived do: [ :each | self writeRulesOf: each ]
]
