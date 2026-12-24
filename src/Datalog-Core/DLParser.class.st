"
I read the text of a program, in the syntax of Soufflé, and put what it says in a program.

	(DLProgram fromString: '
		.decl edge(from: number, to: number)
		.decl path(from: number, to: number)
		edge(1, 2). edge(2, 3).
		path(a, b) :- edge(a, b).
		path(a, c) :- path(a, b), edge(b, c).') relationNamed: 'path'

A column may have no type: `.decl edge(from, to)`. It then takes any object.

I refuse the parts of Soufflé that this engine does not have, and name them: functors in C++ and lattices. My words come from a DLSourceReader, which knows the macros and the included files.

I change the program only when I could read the whole text: until then, my statements wait in a DLComponentDeclaration, which has no name.
"
Class {
	#name : 'DLParser',
	#superclass : 'Object',
	#instVars : [
		'tokens',
		'index',
		'levels',
		'exclusions',
		'unit'
	],
	#category : 'Datalog-Core-Text',
	#package : 'Datalog-Core',
	#tag : 'Text'
}

{ #category : 'accessing' }
DLParser class >> fileWords [
	"The words of a declaration that say what to do with files."

	^ #( 'input' 'output' 'printsize' )
]

{ #category : 'accessing' }
DLParser class >> functorWords [

	^ #( 'cat' 'ord' 'range' 'strlen' 'substr' 'to_float' 'to_number' 'to_string' 'to_unsigned' )
]

{ #category : 'instance creation' }
DLParser class >> on: aString [

	^ self reading: (DLSourceReader on: aString)
]

{ #category : 'instance creation' }
DLParser class >> reading: aSourceReader [

	^ self new setTokens: aSourceReader tokens
]

{ #category : 'accessing' }
DLParser class >> reservedWords [
	"The words that cannot be a variable or a relation."

	^ self functorWords
	  , #( 'count' 'sum' 'min' 'max' 'mean' 'as' 'nil' 'true' 'false' 'match' 'contains' 'autoinc' 'band' 'bor' 'bxor' 'bnot' 'bshl'
		     'bshr' 'bshru' 'land' 'lor' 'lxor' 'lnot' 'recursive_iteration_cnt' )
]

{ #category : 'statements' }
DLParser >> addDirective: aKind relationName: aString parameters: aDictionary place: aPlace [

	unit addDirective: ((DLDirective kind: aKind relationName: aString parameters: aDictionary)
			 place: aPlace;
			 yourself)
]

{ #category : 'rules' }
DLParser >> addFact: anAtom [

	unit addRule: (anAtom asRule
			 place: anAtom place;
			 yourself)
]

{ #category : 'rules' }
DLParser >> addRule: aRule at: aToken [

	self expect: '.'.
	aRule
		place: aToken place;
		plan: self parsePlan.
	unit addRule: aRule
]

{ #category : 'terms' }
DLParser >> call: aString with: someTerms at: aToken [

	^ self placed: (DLCall functor: (DLFunctor named: aString) arguments: someTerms) at: aToken
]

{ #category : 'relations' }
DLParser >> declareRelation: aString columns: someColumns words: someStrings choices: someArrays at: aPlace [

	unit addRelation:
		((DLRelationDeclaration name: aString columns: someColumns qualifiers: (someStrings copyWithoutAll: self class fileWords))
			 place: aPlace;
			 choices: someArrays;
			 yourself).
	self useFilesOf: aString words: someStrings at: aPlace
]

{ #category : 'types' }
DLParser >> declareType: aDeclaration at: aToken [

	aDeclaration place: aToken place.
	unit addType: aDeclaration
]

{ #category : 'types' }
DLParser >> declareType: aString form: aSymbol names: someStrings at: aToken [

	self declareType: (DLTypeDeclaration name: aString form: aSymbol names: someStrings) at: aToken
]

{ #category : 'tokens' }
DLParser >> distanceToClosing [
	"I am at an opening parenthesis: how far is the token after the closing one?"

	| depth distance |
	depth := 0.
	distance := 0.
	[
		| token |
		token := self tokenAfter: distance.
		token isEnd ifTrue: [ ^ distance ].
		token kind = #symbol ifTrue: [
				('([{' includesSubstring: token value) ifTrue: [ depth := depth + 1 ].
				(')]}' includesSubstring: token value) ifTrue: [ depth := depth - 1 ] ].
		distance := distance + 1.
		depth = 0 ] whileFalse.
	^ distance
]

{ #category : 'tokens' }
DLParser >> expect: aString [

	(self skip: aString) ifFalse: [ self refuseTokenInsteadOf: aString ]
]

{ #category : 'tokens' }
DLParser >> list: aBlock [
	"Read things with commas between them."

	| list |
	list := OrderedCollection with: aBlock value.
	[ self skip: ',' ] whileTrue: [ list add: aBlock value ].
	^ list
]

{ #category : 'tokens' }
DLParser >> name [

	self token isIdentifier ifFalse: [ self refuseTokenInsteadOf: 'a name' ].
	^ self next value
]

{ #category : 'terms' }
DLParser >> negate: aTerm at: aToken [
	"A minus before a number is part of the number."

	(aTerm isConstant and: [ aTerm value isNumber and: [ aTerm value > 0 ] ]) ifFalse: [ ^ self call: '-' with: { aTerm } at: aToken ].
	^ aTerm
		  value: aTerm value negated;
		  yourself
]

{ #category : 'tokens' }
DLParser >> next [

	| token |
	token := self token.
	token isEnd ifFalse: [ index := index + 1 ].
	^ token
]

{ #category : 'rules' }
DLParser >> number [

	self token kind = #number ifFalse: [ self refuseTokenInsteadOf: 'a number' ].
	^ self next value
]

{ #category : 'aggregates' }
DLParser >> parseAggregate [

	| start targets hasTarget body |
	self seesFunctorWithNameOfAggregate ifTrue: [
			start := self next.
			(DLFunctor names includes: start value) ifFalse: [
				self refuse: start value , ' is an aggregate, and needs a body in { }' kind: #syntax at: start ].
			^ self call: start value with: self parseArguments at: start ].
	start := self next.
	targets := (self sees: ':')
		           ifTrue: [ #(  ) ]
		           ifFalse: [ self list: [ self parseTerm ] ].
	hasTarget := start value ~= 'count'.
	targets size = (hasTarget
		 ifTrue: [ 1 ]
		 ifFalse: [ 0 ]) ifFalse: [ self refuse: start value , ' has a wrong number of terms' kind: #aggregate at: start ].
	self expect: ':'.
	body := self parseAggregateBody.
	body ways size = 1 ifFalse: [ self refuse: 'An aggregate cannot have `;` in its body' kind: #aggregate at: start ].
	^ self
		  placed: (DLAggregate operator: start value asSymbol target: (hasTarget ifTrue: [ targets first ]) body: body ways first)
		  at: start
]

{ #category : 'aggregates' }
DLParser >> parseAggregateBody [

	| body |
	(self skip: '{') ifFalse: [ ^ self parseAtom ].
	body := self parseBody.
	self expect: '}'.
	^ body
]

{ #category : 'rules' }
DLParser >> parseArguments [

	| arguments |
	self expect: '('.
	(self skip: ')') ifTrue: [ ^ #(  ) ].
	arguments := self list: [ self parseTerm ].
	self expect: ')'.
	^ arguments
]

{ #category : 'rules' }
DLParser >> parseAtom [

	| place name arguments |
	place := self token place.
	name := self qualifiedName.
	arguments := self parseArguments.
	^ (DLAtom relation: name arguments: arguments)
		  place: place;
		  yourself
]

{ #category : 'bodies' }
DLParser >> parseBody [

	| parts |
	parts := OrderedCollection with: self parseConjunction.
	[ self skip: ';' ] whileTrue: [ parts add: self parseConjunction ].
	^ parts size = 1
		  ifTrue: [ parts first ]
		  ifFalse: [ DLDisjunction with: parts ]
]

{ #category : 'rules' }
DLParser >> parseBodyOfRule [

	self expect: ':-'.
	self skipAnnotations.
	^ self parseBody
]

{ #category : 'parsing' }
DLParser >> parseBranch [
	"`$Circle(3)`. The parentheses are there even when the branch has no field."

	| start name |
	start := self next.
	name := self qualifiedName.
	^ self placed: (DLTerm branch: name with: self parseArguments) at: start
]

{ #category : 'parsing' }
DLParser >> parseBranchDeclaration [

	| start |
	self skipAnnotations.
	start := self token.
	^ self
		  placed: (DLBranch name: self name fields: (self
					    expect: '{';
					    parseFieldsUntil: '}'))
		  at: start
]

{ #category : 'parsing' }
DLParser >> parseBranches [

	| branches |
	branches := OrderedCollection with: self parseBranchDeclaration.
	[ self skip: '|' ] whileTrue: [ branches add: self parseBranchDeclaration ].
	^ branches
]

{ #category : 'terms' }
DLParser >> parseCastAt: aToken [

	| term type |
	self expect: '('.
	term := self parseTerm.
	self expect: ','.
	type := self qualifiedName.
	self expect: ')'.
	^ self placed: (DLCast term: term typeName: type) at: aToken
]

{ #category : 'relations' }
DLParser >> parseChoices [
	"`choice-domain key, (one, two)`: the columns of each key."

	(self seesAnyOf: #( 'choice' )) ifFalse: [ ^ #(  ) ].
	self next.
	self expect: '-'.
	(self seesAnyOf: #( 'domain' )) ifFalse: [ self refuseTokenInsteadOf: 'choice-domain' ].
	self next.
	^ (self list: [ self parseKey ]) asArray
]

{ #category : 'relations' }
DLParser >> parseColumn [
	"The type can be left out, which Souffle does not know: the column then takes any object."

	| name place column |
	self skipAnnotations.
	place := self token place.
	name := self name.
	(self skip: ':')
		ifTrue: [
				place := self token place.
				column := DLColumn name: name typeName: self qualifiedName.
				(self sees: '<') ifTrue: [ self refusePart: 'lattice' ] ]
		ifFalse: [ column := DLColumn from: name ].
	^ column
		  place: place;
		  yourself
]

{ #category : 'bodies' }
DLParser >> parseComparison [

	| start left operator |
	start := self token.
	left := self parseTerm.
	operator := #( '=' '!=' '<=' '>=' '<' '>' )
		            detect: [ :each | self sees: each ]
		            ifNone: [ self refuseTokenInsteadOf: 'a comparison' ].
	self next.
	^ self placed: (DLComparison left: left operator: operator right: self parseTerm) at: start
]

{ #category : 'components' }
DLParser >> parseComponentAt: aToken [

	| reference outer |
	reference := self parseComponentReference.
	outer := unit.
	unit := self placed: (DLComponentDeclaration name: reference componentName parameters: reference arguments) at: aToken.
	outer addComponent: unit.
	[ (self skip: ':') or: [ self skip: ',' ] ] whileTrue: [ unit addBase: self parseComponentReference ].
	self expect: '{'.
	[
		self skipAnnotations.
		self skip: '}' ] whileFalse: [
			self token isEnd ifTrue: [ self refuseTokenInsteadOf: '}' ].
			self parseStatement ].
	unit := outer
]

{ #category : 'components' }
DLParser >> parseComponentReference [
	"`Graph<symbol>`: a name, and names for the parameters."

	| start name arguments |
	start := self token.
	name := self name.
	arguments := #(  ).
	(self skip: '<') ifTrue: [
			arguments := self list: [ self name ].
			self expect: '>' ].
	^ self placed: (DLComponentReference componentName: name arguments: arguments asArray) at: start
]

{ #category : 'bodies' }
DLParser >> parseConjunction [

	| parts |
	parts := self list: [ self parseLiteral ].
	^ parts size = 1
		  ifTrue: [ parts first ]
		  ifFalse: [ DLConjunction with: parts ]
]

{ #category : 'terms' }
DLParser >> parseConstant [

	| token |
	token := self next.
	^ self placed: (DLConstant value: token value kind: (token kind = #unsigned ifTrue: [ #unsigned ])) at: token
]

{ #category : 'relations' }
DLParser >> parseDeltaRelation: someNames [
	"`.decl news = debug_delta(path)`"

	| source words |
	(self seesAnyOf: #( 'debug_delta' )) ifFalse: [ self refuseTokenInsteadOf: 'debug_delta' ].
	self
		next;
		expect: '('.
	source := self qualifiedName.
	self expect: ')'.
	words := self parseRelationWords.
	someNames do: [ :each |
			unit addRelation: ((DLDeltaDeclaration name: each key columns: #(  ) qualifiers: (words copyWithoutAll: self class fileWords))
					 place: each value;
					 sourceName: source;
					 yourself).
			self useFilesOf: each key words: words at: each value ]
]

{ #category : 'statements' }
DLParser >> parseDirective: aToken [

	| name parts |
	name := aToken value.
	parts := Dictionary newFromPairs: #( 'functor' 'functor in C++' 'lattice' lattice ).
	parts at: name ifPresent: [ :part | self refusePart: part ].
	name = 'decl' ifTrue: [ ^ self parseRelation ].
	name = 'type' ifTrue: [ ^ self parseType ].
	name = 'comp' ifTrue: [ ^ self parseComponentAt: aToken ].
	name = 'init' ifTrue: [ ^ self parseInstantiationAt: aToken ].
	name = 'override' ifTrue: [ ^ self parseOverrideAt: aToken ].
	name = 'number_type' ifTrue: [
			^ self
				  declareType: self name
				  form: #subset
				  names: #( 'number' )
				  at: self token ].
	name = 'symbol_type' ifTrue: [
			^ self
				  declareType: self name
				  form: #subset
				  names: #( 'symbol' )
				  at: self token ].
	name = 'pragma' ifTrue: [ ^ self parsePragma ].
	name = 'plan' ifTrue: [ self refuse: 'A plan must follow a rule' kind: #syntax at: self token ].
	self parseUseOfFiles: name asSymbol
]

{ #category : 'parsing' }
DLParser >> parseFieldsUntil: aString [
	"The fields of a record, or of a branch of a sum type."

	| fields |
	fields := (self sees: aString)
		          ifTrue: [ #(  ) ]
		          ifFalse: [ self list: [ self parseColumn ] ].
	self expect: aString.
	^ fields
]

{ #category : 'components' }
DLParser >> parseInstantiationAt: aToken [

	| name |
	name := self name.
	self expect: '='.
	unit addInstantiation: (self placed: (DLInstantiation name: name of: self parseComponentReference) at: aToken)
]

{ #category : 'accessing' }
DLParser >> parseInto: aProgram [

	[ self token isEnd ] whileFalse: [ self parseStatement ].
	DLInstantiator add: unit to: aProgram.
	exclusions do: [ :each | aProgram excludeFromInline: each ].
	^ aProgram
]

{ #category : 'relations' }
DLParser >> parseKey [

	| names |
	(self skip: '(') ifFalse: [ ^ { self name } ].
	names := self list: [ self name ].
	self expect: ')'.
	^ names asArray
]

{ #category : 'terms' }
DLParser >> parseLevel: anInteger [
	"The operators of the first level bind the least."

	| start left |
	anInteger > levels size ifTrue: [ ^ self parseSigned ].
	start := self token.
	left := self parseLevel: anInteger + 1.
	[ (levels at: anInteger) anySatisfy: [ :each | self sees: each ] ] whileTrue: [
			| operator |
			operator := self next value.
			left := self
				        call: operator
				        with: {
						        left.
						        (self parseLevel: anInteger + 1) }
				        at: start ].
	^ left
]

{ #category : 'bodies' }
DLParser >> parseLiteral [
	"A parenthesis opens a body, unless something follows it that needs a term on its left."

	| body |
	(self skip: '!') ifTrue: [ ^ self parseLiteral not ].
	((self sees: '(') and: [ #( ',' ';' ')' '.' '}' ) anySatisfy: [ :each | (self tokenAfter: self distanceToClosing) is: each ] ])
		ifTrue: [
				self next.
				body := self parseBody.
				self expect: ')'.
				^ body ].
	(self seesAnyOf: #( 'true' 'false' )) ifTrue: [ ^ self placed: (DLTruth value: self token value = 'true') at: self next ].
	(self seesAnyOf: #( 'match' 'contains' )) ifTrue: [ ^ self parseTextLiteral ].
	^ self seesAtom
		  ifTrue: [ self parseAtom ]
		  ifFalse: [ self parseComparison ]
]

{ #category : 'components' }
DLParser >> parseOverrideAt: aToken [

	unit name ifNil: [ self refuse: 'An `.override` is in a component' kind: #syntax at: aToken ].
	unit addOverridden: self name
]

{ #category : 'rules' }
DLParser >> parsePlan [
	"`.plan 0:(2,1), 1:(1,2)`: an order for the atoms, for each version of the rule. Answer nil when there is none."

	| orders place |
	(self token isDirective and: [ self token value = 'plan' ]) ifFalse: [ ^ nil ].
	place := self next.
	orders := OrderedDictionary new.
	self list: [
			| version |
			version := self number.
			self expect: ':'.
			self expect: '('.
			orders at: version put: ((self sees: ')')
					 ifTrue: [ #(  ) ]
					 ifFalse: [ (self list: [ self number ]) asArray ]).
			self expect: ')' ].
	^ self placed: (DLPlanLine orders: orders) at: place
]

{ #category : 'terms' }
DLParser >> parsePower [

	| start base |
	start := self token.
	base := self parsePrimary.
	^ (self skip: '^')
		  ifTrue: [
				  self
					  call: '^'
					  with: {
							  base.
							  self parseSigned }
					  at: start ]
		  ifFalse: [ base ]
]

{ #category : 'statements' }
DLParser >> parsePragma [
	"Options of the command of Souffle. Only the one that says what not to put inline changes something here."

	| words |
	words := OrderedCollection new.
	[ self token kind = #string ] whileTrue: [ words add: self next value ].
	(words size = 2 and: [ words first = 'inline-exclude' ]) ifFalse: [ ^ self ].
	exclusions addAll: ((words last splitOn: ',') collect: [ :each | each trimBoth ])
]

{ #category : 'terms' }
DLParser >> parsePrimary [

	| start |
	start := self token.
	(#( #string #float #unsigned #number ) includes: start kind) ifTrue: [ ^ self parseConstant ].
	start isIdentifier ifTrue: [ ^ self parseWord ].
	(self skip: '_') ifTrue: [ ^ self placed: DLTerm any at: start ].
	(self skip: '(') ifTrue: [
			| term |
			term := self parseTerm.
			self expect: ')'.
			^ term ].
	(self sees: '[') ifTrue: [ ^ self parseRecord ].
	(self sees: '@') ifTrue: [ self refusePart: 'functor in C++' ].
	(self sees: '$') ifFalse: [ self refuseTokenInsteadOf: 'a term' ].
	(self tokenAfter: 1) isIdentifier ifTrue: [ ^ self parseBranch ].
	^ self placed: DLCounter new at: self next
]

{ #category : 'bodies' }
DLParser >> parseQuestion [
	"The body of a rule, alone."

	| body |
	body := self parseBody.
	self skip: '.'.
	self token isEnd ifFalse: [ self refuseTokenInsteadOf: 'the end of the question' ].
	^ body
]

{ #category : 'parsing' }
DLParser >> parseRecord [

	| start arguments |
	start := self next.
	arguments := (self sees: ']')
		             ifTrue: [ #(  ) ]
		             ifFalse: [ self list: [ self parseTerm ] ].
	self expect: ']'.
	^ self placed: (DLTerm record: arguments) at: start
]

{ #category : 'relations' }
DLParser >> parseRelation [

	| names columns words choices |
	names := self list: [
			         | place |
			         place := self token place.
			         self name -> place ].
	(self skip: '=') ifTrue: [ ^ self parseDeltaRelation: names ].
	self expect: '('.
	columns := (self sees: ')')
		           ifTrue: [ #(  ) ]
		           ifFalse: [ self list: [ self parseColumn ] ].
	self expect: ')'.
	words := self parseRelationWords.
	choices := self parseChoices.
	names do: [ :each |
			self
				declareRelation: each key
				columns: columns
				words: words
				choices: choices
				at: each value ]
]

{ #category : 'relations' }
DLParser >> parseRelationWords [

	| known words |
	known := #( 'overridable' 'inline' 'no_inline' 'magic' 'no_magic' 'brie' 'btree' 'btree_delete' 'eqrel' 'output' 'input' 'printsize' ).
	words := OrderedCollection new.
	[ self seesAnyOf: known ] whileTrue: [ words add: self next value ].
	^ words
]

{ #category : 'rules' }
DLParser >> parseRule [

	| start heads |
	start := self token.
	heads := OrderedCollection with: self parseAtom.
	(self skip: '<=') ifTrue: [ ^ self parseSubsumptionOf: heads first at: start ].
	(self skip: '.') ifTrue: [ ^ self addFact: heads first ].
	[ self skip: ',' ] whileTrue: [
			self skipAnnotations.
			heads add: self parseAtom ].
	self addRule: (DLRule heads: heads body: self parseBodyOfRule) at: start
]

{ #category : 'terms' }
DLParser >> parseSigned [

	| start |
	start := self token.
	(self seesAnyOf: #( 'bnot' 'lnot' )) ifTrue: [
			self next.
			^ self call: start value with: { self parseSigned } at: start ].
	(self skip: '-') ifFalse: [ ^ self parsePower ].
	^ self negate: self parseSigned at: start
]

{ #category : 'statements' }
DLParser >> parseStatement [

	self skipAnnotations.
	self token isEnd ifTrue: [ ^ self ].
	self token isDirective ifTrue: [ ^ self parseDirective: self next ].
	self parseRule
]

{ #category : 'rules' }
DLParser >> parseSubsumptionOf: anAtom at: aToken [
	"`best(x, a) <= best(x, b) :- a < b.`: the first fact goes when the second is there."

	| greater |
	greater := self parseAtom.
	self addRule: (DLSubsumptionRule lesser: anAtom greater: greater condition: self parseBodyOfRule) at: aToken
]

{ #category : 'terms' }
DLParser >> parseTerm [

	^ self parseLevel: 1
]

{ #category : 'bodies' }
DLParser >> parseTextLiteral [

	| token arguments |
	token := self next.
	arguments := self parseArguments.
	arguments size = 2 ifFalse: [ self refuse: token value , ' has two arguments' kind: #syntax at: token ].
	^ self placed: (DLComparison left: arguments first operator: token value right: arguments last) at: token
]

{ #category : 'types' }
DLParser >> parseType [

	| name place names |
	place := self token.
	name := self name.
	(self skip: '<:') ifTrue: [
			^ self
				  declareType: name
				  form: #subset
				  names: { self qualifiedName }
				  at: place ].
	(self skip: '=') ifFalse: [
			^ self
				  declareType: name
				  form: #subset
				  names: #( 'symbol' )
				  at: place ].
	(self skip: '[') ifTrue: [ ^ self declareType: (DLRecordDeclaration name: name fields: (self parseFieldsUntil: ']')) at: place ].
	self skipAnnotations.
	((self tokenAfter: 1) is: '{') ifTrue: [
		^ self declareType: (DLSumDeclaration name: name branches: self parseBranches) at: place ].
	names := OrderedCollection with: self qualifiedName.
	[ self skip: '|' ] whileTrue: [ names add: self qualifiedName ].
	self
		declareType: name
		form: (names size = 1
				 ifTrue: [ #alias ]
				 ifFalse: [ #union ])
		names: names asArray
		at: place
]

{ #category : 'statements' }
DLParser >> parseUseOfFiles: aKind [

	| names parameters place |
	place := self token place.
	names := self list: [ self qualifiedName ].
	parameters := Dictionary new.
	((self skip: '(') and: [ (self skip: ')') not ]) ifTrue: [
			self list: [
					| name |
					name := self name.
					self expect: '='.
					parameters at: name put: self next value asString ].
			self expect: ')' ].
	names do: [ :each |
			self
				addDirective: aKind
				relationName: each
				parameters: parameters
				place: place ]
]

{ #category : 'terms' }
DLParser >> parseWord [

	| start word |
	start := self token.
	word := start value.
	(self seesAnyOf: #( 'count' 'sum' 'min' 'max' 'mean' )) ifTrue: [ ^ self parseAggregate ].
	self next.
	word = 'nil' ifTrue: [ ^ self placed: (DLTerm from: nil) at: start ].
	word = 'as' ifTrue: [ ^ self parseCastAt: start ].
	word = 'autoinc' ifTrue: [
			self expect: '('.
			self expect: ')'.
			^ self placed: DLCounter new at: start ].
	word = 'recursive_iteration_cnt' ifTrue: [
			self expect: '('.
			self expect: ')'.
			^ self placed: DLIteration new at: start ].
	(self class functorWords includes: word) ifTrue: [ ^ self call: word with: self parseArguments at: start ].
	(self class reservedWords includes: word) ifTrue: [
		self refuse: word , ' is a word of the language, not a variable' kind: #syntax at: start ].
	^ self placed: (DLVariable named: word asSymbol) at: start
]

{ #category : 'bodies' }
DLParser >> placed: aNode at: aToken [

	^ aNode
		  place: aToken place;
		  yourself
]

{ #category : 'tokens' }
DLParser >> qualifiedName [

	| name |
	name := self name.
	[ (self sees: '.') and: [ (self tokenAfter: 1) isIdentifier ] ] whileTrue: [
			self next.
			name := String streamContents: [ :stream |
					        stream
						        nextPutAll: name;
						        nextPut: $.;
						        nextPutAll: self name ] ].
	^ name
]

{ #category : 'errors' }
DLParser >> refuse: aString kind: aSymbol at: aToken [

	DLProgramError signalProblems: { (DLProblem kind: aSymbol text: aString node: aToken) }
]

{ #category : 'errors' }
DLParser >> refusePart: aString [

	self refuse: 'Not supported here: ' , aString kind: #unsupported at: self token
]

{ #category : 'errors' }
DLParser >> refuseTokenInsteadOf: aString [

	self
		refuse: (String streamContents: [ :stream |
					 stream
						 nextPutAll: 'Expected ';
						 nextPutAll: aString;
						 nextPutAll: ' and found ';
						 print: self token ])
		kind: #syntax
		at: self token
]

{ #category : 'tokens' }
DLParser >> sees: aString [

	^ self token is: aString
]

{ #category : 'bodies' }
DLParser >> seesAnyOf: someStrings [

	^ self token isIdentifier and: [ someStrings includes: self token value ]
]

{ #category : 'bodies' }
DLParser >> seesAtom [
	"A name, with points in it for those of a component, and a parenthesis."

	| distance |
	(self token isIdentifier and: [ (self class reservedWords includes: self token value) not ]) ifFalse: [ ^ false ].
	distance := 1.
	[ ((self tokenAfter: distance) is: '.') and: [ (self tokenAfter: distance + 1) isIdentifier ] ] whileTrue: [
		distance := distance + 2 ].
	^ (self tokenAfter: distance) is: '('
]

{ #category : 'aggregates' }
DLParser >> seesFunctorWithNameOfAggregate [
	"`min(a, b)` is the smaller of two terms, and `min (a) : { ... }` is an aggregate: only the first has a comma between its parentheses."

	| depth |
	((self tokenAfter: 1) is: '(') ifFalse: [ ^ false ].
	depth := 0.
	1 to: tokens size - index do: [ :each |
			| token |
			token := self tokenAfter: each.
			token kind = #symbol ifTrue: [
					(depth = 1 and: [ token is: ',' ]) ifTrue: [ ^ true ].
					('([{' includesSubstring: token value) ifTrue: [ depth := depth + 1 ].
					(')]}' includesSubstring: token value) ifTrue: [ depth := depth - 1 ].
					depth = 0 ifTrue: [ ^ false ] ] ].
	^ false
]

{ #category : 'initialization' }
DLParser >> setTokens: someTokens [

	tokens := someTokens.
	index := 1.
	unit := DLComponentDeclaration new.
	exclusions := OrderedCollection new.
	levels := #( #( 'lor' ) #( 'lxor' ) #( 'land' ) #( 'bor' ) #( 'bxor' ) #( 'band' ) #( 'bshl' 'bshr' 'bshru' )
	             #( '+' '-' ) #( '*' '/' '%' ) )
]

{ #category : 'tokens' }
DLParser >> skip: aString [
	"Answer whether it was there."

	(self sees: aString) ifFalse: [ ^ false ].
	self next.
	^ true
]

{ #category : 'statements' }
DLParser >> skipAnnotations [
	"`@[...]` and `@![...]` say something to other tools."

	[ (self sees: '@') and: [ ((self tokenAfter: 1) is: '[') or: [ (self tokenAfter: 1) is: '!' ] ] ] whileTrue: [
			self next.
			self skip: '!'.
			self distanceToClosing timesRepeat: [ self next ] ]
]

{ #category : 'tokens' }
DLParser >> token [

	^ tokens at: index
]

{ #category : 'tokens' }
DLParser >> tokenAfter: anInteger [

	^ tokens at: index + anInteger ifAbsent: [ tokens last ]
]

{ #category : 'relations' }
DLParser >> useFilesOf: aString words: someStrings at: aPlace [

	someStrings do: [ :each |
			(self class fileWords includes: each) ifTrue: [
					self
						addDirective: each asSymbol
						relationName: aString
						parameters: Dictionary new
						place: aPlace ] ]
]
