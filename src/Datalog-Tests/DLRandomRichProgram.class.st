"
I write programs at random that also have records, sum types, components, and rules with `<=`.

	(DLRandomRichProgram seed: 42) text

A rule makes only records that are not inside other new ones, so the program ends.

With #choiceSeed: some relations also have a `choice-domain`. Such a program can have several right answers, and #checkText: writes the program that judges one of them.
"
Class {
	#name : 'DLRandomRichProgram',
	#superclass : 'DLRandomProgram',
	#instVars : [
		'components',
		'instances',
		'hasChoice',
		'own',
		'isJudge'
	],
	#category : 'Datalog-Tests-Random',
	#package : 'Datalog-Tests',
	#tag : 'Random'
}

{ #category : 'instance creation' }
DLRandomRichProgram class >> choiceSeed: anInteger [

	^ self new
		  haveChoice;
		  setSeed: anInteger
]

{ #category : 'instance creation' }
DLRandomRichProgram class >> judgeSeed: anInteger [
	"The program that judges an answer of the one of the same seed."

	^ self new
		  haveChoice;
		  beJudge;
		  setSeed: anInteger
]

{ #category : 'writing' }
DLRandomRichProgram >> addRecordTo: someParts [
	"Take apart a record that is known. Souffle 2.5 stops with a failed assertion when the record is in itself, as in `l = [x, l]`."

	| type name part before |
	type := #( P L T ) atRandom: random.
	(name := self knownNameOf: type) ifNil: [ ^ self ].
	before := known collect: [ :each | each copy ].
	part := self part: [ self writeRecordOf: type with: [ :each | self writePatternOf: each ] ].
	(part includesSubstring: ', ' , name , ']')
		ifTrue: [ known := before ]
		ifFalse: [ someParts add: name , ' = ' , part ]
]

{ #category : 'initialization' }
DLRandomRichProgram >> beJudge [

	isJudge := true
]

{ #category : 'choosing' }
DLRandomRichProgram >> bodyOf: aRandomRelation [
	"No constant has the type of a parameter: such a value always comes from an atom."

	| parts |
	parts := OrderedCollection with: (super bodyOf: aRandomRelation).
	(self chance: 30) ifTrue: [ self addRecordTo: parts ].
	((aRandomRelation types includes: #K) and: [ (known at: #K) isEmpty ]) ifTrue: [
			(known at: #K) add: 'k'.
			parts add: (self part: [ self writeFirstColumnOf: given first ]) ].
	^ ', ' join: parts
]

{ #category : 'choosing' }
DLRandomRichProgram >> branches [

	^ {
		  ('A' -> #( number )).
		  ('B' -> #( symbol number )).
		  ('C' -> #(  )) } asOrderedDictionary
]

{ #category : 'choosing' }
DLRandomRichProgram >> chooseComponents [

	| first second |
	first := DLRandomComponent new
		         name: 'C1';
		         inputs: (self inputs: 'a');
		         own: (self relations: 'd' upTo: 2);
		         yourself.
	components add: first.
	(self chance: 60) ifTrue: [
			second := DLRandomComponent new.
			second
				name: 'C2';
				own: (self relations: 'x' upTo: 3).
			(self chance: 50)
				ifTrue: [ second base: first overridden: ((self chance: 70) ifTrue: [ first own atRandom: random ]) ]
				ifFalse: [
						second
							inputs: (self inputs: 'b');
							nested: (DLRandomInstance name: 'n' of: first with: #K) ].
			components add: second ].
	instances := (1 to: (random nextInteger: 2)) collect: [ :each |
		             DLRandomInstance
			             name: 'i' , each printString
			             of: (components atRandom: random)
			             with: (#( number symbol P T ) atRandom: random) ]
]

{ #category : 'choosing' }
DLRandomRichProgram >> chooseRelations [

	components := OrderedCollection new.
	instances := #(  ).
	(self chance: 60) ifTrue: [ self chooseComponents ].
	super chooseRelations.
	own := derived.
	derived := own , (instances flatCollect: [ :each | each relations ])
]

{ #category : 'choosing' }
DLRandomRichProgram >> chooseType [

	| number |
	number := random nextInteger: 100.
	number <= 55 ifTrue: [ ^ #number ].
	number <= 70 ifTrue: [ ^ #symbol ].
	^ #( P L T ) atRandom: random
]

{ #category : 'choosing' }
DLRandomRichProgram >> chosen [
	"The relations with a `choice-domain`."

	^ derived select: [ :each | each key isNotNil ]
]

{ #category : 'choosing' }
DLRandomRichProgram >> constantOf: aType [

	aType = #P ifTrue: [
			^ (self chance: 90) ifTrue: [
					  {
						  (self constantOf: #number).
						  (self constantOf: #symbol) } ] ].
	aType = #L ifTrue: [
			^ (self chance: 70) ifTrue: [
					  {
						  (self constantOf: #number).
						  (self constantOf: #L) } ] ].
	aType = #T ifTrue: [
			| branch |
			branch := self branches associations atRandom: random.
			^ branch key -> (branch value collect: [ :each | self constantOf: each ]) ].
	^ super constantOf: aType
]

{ #category : 'writing' }
DLRandomRichProgram >> declare: aRandomRelation [

	self declare: aRandomRelation words: ''
]

{ #category : 'writing' }
DLRandomRichProgram >> declare: aRandomRelation words: aString [
	"The judge has all that the rules give in a relation of its own, and takes the chosen facts as given."

	| choice |
	aRandomRelation key ifNil: [ ^ self write: '.decl ' , aRandomRelation name columns: aRandomRelation types words: aString ].
	choice := ' choice-domain (' , (', ' join: (aRandomRelation key collect: [ :each | 'c' , each printString ])) , ')'.
	self write: '.decl ' , aRandomRelation name columns: aRandomRelation types words: (isJudge
			 ifTrue: [ aString ]
			 ifFalse: [ aString , choice ]).
	isJudge ifTrue: [ self write: '.decl ' , (self headNameOf: aRandomRelation) columns: aRandomRelation types words: aString ]
]

{ #category : 'accessing' }
DLRandomRichProgram >> derivedNames [

	^ super derivedNames , (isJudge
		   ifTrue: [ self chosen collect: [ :each | self headNameOf: each ] ]
		   ifFalse: [ #(  ) ])
]

{ #category : 'initialization' }
DLRandomRichProgram >> haveChoice [

	hasChoice := true
]

{ #category : 'writing' }
DLRandomRichProgram >> headNameOf: aRandomRelation [

	^ (isJudge and: [ aRandomRelation key isNotNil ])
		  ifTrue: [ aRandomRelation name , '_all' ]
		  ifFalse: [ aRandomRelation name ]
]

{ #category : 'initialization' }
DLRandomRichProgram >> initialize [

	super initialize.
	hasChoice := false.
	isJudge := false
]

{ #category : 'choosing' }
DLRandomRichProgram >> inputs: aString [

	| inputs |
	inputs := (1 to: (random nextInteger: 2)) collect: [ :each | self relation: aString , each printString layer: 0 ].
	inputs do: [ :each | each beginWithParameter ].
	^ inputs
]

{ #category : 'choosing' }
DLRandomRichProgram >> layerCount [

	^ 6
]

{ #category : 'choosing' }
DLRandomRichProgram >> nameOf: aType [

	aType = #P ifTrue: [ ^ #( 'pp' 'pq' ) atRandom: random ].
	aType = #L ifTrue: [ ^ #( 'l' 'll' ) atRandom: random ].
	aType = #T ifTrue: [ ^ #( 'tt' 'tu' ) atRandom: random ].
	aType = #K ifTrue: [ ^ #( 'k' 'kk' ) atRandom: random ].
	^ super nameOf: aType
]

{ #category : 'choosing' }
DLRandomRichProgram >> relation: aString layer: anInteger [

	| relation columns |
	relation := super relation: aString layer: anInteger.
	(hasChoice and: [ anInteger > 0 and: [ self chance: 50 ] ]) ifTrue: [
			columns := (1 to: relation types size) asArray shuffledBy: random.
			relation key: (columns first: (random nextInteger: columns size)) ].
	^ relation
]

{ #category : 'choosing' }
DLRandomRichProgram >> relations: aString upTo: aLayer [

	^ (1 to: (random nextInteger: 2)) collect: [ :each |
			  | relation |
			  relation := self relation: aString , each printString layer: (random nextInteger: aLayer).
			  (self chance: 50) ifTrue: [ relation beginWithParameter ].
			  relation ]
]

{ #category : 'choosing' }
DLRandomRichProgram >> types [

	^ #( number symbol P L T K )
]

{ #category : 'writing' }
DLRandomRichProgram >> within: aComponent do: aBlock [

	| outer |
	outer := {
		         given.
		         derived }.
	given := aComponent inputs.
	derived := aComponent derived.
	aBlock value.
	given := outer first.
	derived := outer second
]

{ #category : 'writing' }
DLRandomRichProgram >> writeComparison [
	"Only equality has a meaning for all the types."

	| type name |
	(self chance: 70) ifTrue: [ ^ super writeComparison ].
	type := #( P L T K ) atRandom: random.
	name := self knownNameOf: type.
	name ifNil: [ ^ super writeComparison ].
	stream << name << ' ' << (#( '=' '!=' ) atRandom: random) << ' '.
	self writeKnownTermOf: type
]

{ #category : 'writing' }
DLRandomRichProgram >> writeComponent: aComponent [

	stream << '.comp ' << aComponent name << '<K>'.
	aComponent base ifNotNil: [ :base | stream << ' : ' << base name << '<K>' ].
	stream
		<< ' {';
		lf.
	aComponent base ifNil: [ aComponent inputs do: [ :each | self declare: each ] ].
	aComponent own do: [ :each | self declare: each words: ' overridable' ].
	aComponent nested ifNotNil: [ :nested |
			stream
				<< nested text;
				lf ].
	aComponent overridden ifNotNil: [ :each |
			(stream << '.override ')
				<< (self headNameOf: each);
				lf ].
	self within: aComponent do: [ aComponent filled do: [ :each | self writeRulesOf: each ] ].
	stream
		<< '}';
		lf
]

{ #category : 'writing' }
DLRandomRichProgram >> writeConditionBelow: anInteger [

	| relation |
	relation := (self relationsBelow: anInteger) atRandom: random.
	stream << relation name << '('.
	relation types
		do: [ :each |
				(self chance: 30)
					ifTrue: [ stream << '_' ]
					ifFalse: [ self writeKnownTermOf: each ] ]
		separatedBy: [ stream << ', ' ].
	stream << ')'
]

{ #category : 'writing' }
DLRandomRichProgram >> writeConstant: aValue [

	aValue ifNil: [ ^ stream << 'nil' ].
	aValue isString ifTrue: [ ^ super writeConstant: aValue ].
	aValue isArray ifTrue: [
			stream << '['.
			aValue do: [ :each | self writeConstant: each ] separatedBy: [ stream << ', ' ].
			^ stream << ']' ].
	aValue isNumber ifTrue: [ ^ super writeConstant: aValue ].
	stream << '$' << aValue key << '('.
	aValue value do: [ :each | self writeConstant: each ] separatedBy: [ stream << ', ' ].
	stream << ')'
]

{ #category : 'writing' }
DLRandomRichProgram >> writeFirstColumnOf: aRandomRelation [

	stream << aRandomRelation name << '(k'.
	aRandomRelation types size - 1 timesRepeat: [ stream << ', _' ].
	stream << ')'
]

{ #category : 'writing' }
DLRandomRichProgram >> writeKnownTermOf: aType [

	(#( number symbol ) includes: aType) ifTrue: [ ^ super writeKnownTermOf: aType ].
	(aType ~= #K and: [ self chance: 25 ]) ifTrue: [
			^ self writeRecordOf: aType with: [ :each |
					  each = #L
						  ifTrue: [ stream << 'nil' ]
						  ifFalse: [ self writeKnownTermOf: each ] ] ].
	(self knownNameOf: aType) ifNotNil: [ :name | ^ stream << name ].
	aType = #K
		ifTrue: [ stream << '_' ]
		ifFalse: [ self writeConstant: (self constantOf: aType) ]
]

{ #category : 'writing' }
DLRandomRichProgram >> writePatternOf: aType [

	| name |
	(aType = #K or: [ (#( number symbol ) includes: aType) or: [ self chance: 60 ] ]) ifFalse: [
		^ self writeRecordOf: aType with: [ :each | self writePatternOf: each ] ].
	aType = #K ifFalse: [ ^ super writePatternOf: aType ].
	name := self nameOf: aType.
	(known at: aType) add: name.
	stream << name
]

{ #category : 'writing' }
DLRandomRichProgram >> writeRecordOf: aType with: aBlock [

	| branch |
	aType = #T ifFalse: [
			stream << '['.
			aBlock value: #number.
			stream << ', '.
			aBlock value: (aType = #P
					 ifTrue: [ #symbol ]
					 ifFalse: [ #L ]).
			^ stream << ']' ].
	branch := self branches associations atRandom: random.
	stream << '$' << branch key << '('.
	branch value do: aBlock separatedBy: [ stream << ', ' ].
	stream << ')'
]

{ #category : 'writing' }
DLRandomRichProgram >> writeRulesOf: aRandomRelation [

	super writeRulesOf: aRandomRelation.
	(aRandomRelation key isNil and: [ (aRandomRelation types includes: #number) and: [ self chance: 30 ] ]) ifTrue: [
		(random nextInteger: 2) timesRepeat: [ self writeSubsumptionOf: aRandomRelation ] ]
]

{ #category : 'writing' }
DLRandomRichProgram >> writeSubsumptionOf: aRandomRelation [
	"A number says which fact is better. The other columns are the same in both facts, or not looked at. Souffle 2.5 forgets the whole rule when a part of its condition has no variable of the facts: every condition has one."

	| place lesser greater condition |
	self forgetNames.
	place := ((1 to: aRandomRelation types size) select: [ :each | (aRandomRelation types at: each) = #number ]) atRandom: random.
	lesser := OrderedCollection new.
	greater := OrderedCollection new.
	aRandomRelation types withIndexDo: [ :type :index |
			| name |
			name := 'n' , index printString.
			(index ~= place and: [ self chance: 15 ])
				ifTrue: [ name := '_' ]
				ifFalse: [ (known at: type) add: name ].
			lesser add: name.
			index = place ifTrue: [ name := 'better' ].
			(name ~= '_' and: [ index ~= place and: [ self chance: 25 ] ]) ifTrue: [ name := 'o' , index printString ].
			greater add: name ].
	(known at: #number) add: 'better'.
	stream << aRandomRelation name << '(' << (', ' join: lesser) << ') <= ' << aRandomRelation name << '(' << (', ' join: greater)
	<< ') :- n' << place printString << ' ' << (#( '<' '<' '<' '>' '>' '>' '<=' '>=' ) atRandom: random) << ' better'.
	(self chance: 25) ifTrue: [
			condition := self part: [ self writeConditionBelow: aRandomRelation layer + (random nextInteger: 2) - 1 ].
			(lesser , greater anySatisfy: [ :each | each ~= '_' and: [ condition includesSubstring: each ] ]) ifTrue: [
				stream << ', ' << condition ] ].
	stream
		<< '.';
		lf
]

{ #category : 'writing' }
DLRandomRichProgram >> writeText [

	stream
		<< '.type P = [ a: number, b: symbol ]';
		lf;
		<< '.type L = [ h: number, t: L ]';
		lf;
		<< '.type T = A { x: number } | B { l: symbol, y: number } | C {}';
		lf.
	components do: [ :each | self writeComponent: each ].
	given , own do: [ :each | self declare: each ].
	instances do: [ :each |
			stream
				<< each text;
				lf ].
	self derivedNames do: [ :each | self writeOutputOf: each ].
	given do: [ :each | self writeFactsOf: each ].
	own , (instances flatCollect: [ :each | each inputs ]) do: [ :each | self writeRulesOf: each ]
]
