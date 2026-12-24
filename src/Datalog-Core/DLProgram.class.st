"
I am a Datalog program: relations, facts and rules. I answer what follows from the facts.

	| program sends reaches |
	program := DLProgram new.
	sends := program relation: 'sends' columns: #( from to ).
	reaches := program relation: 'reaches' columns: #( from to ).
	program rule: [ :a :b | reaches @ { a. b } if: sends @ { a. b } ].
	program rule: [ :a :b :c | reaches @ { a. c } if: { reaches @ { a. b }. sends @ { b. c } } ].
	sends addAll: #( #( start run ) #( run stop ) ).
	reaches asArray

Nothing is computed before the first question, and then only what the question needs.
"
Class {
	#name : 'DLProgram',
	#superclass : 'Object',
	#instVars : [
		'relations',
		'rules',
		'wordSize',
		'growthLimit',
		'arithmetics',
		'counter',
		'components',
		'typeDeclarations',
		'types',
		'directives',
		'redeclared',
		'openNames',
		'records',
		'componentDeclarations',
		'round'
	],
	#category : 'Datalog-Core-Rules',
	#package : 'Datalog-Core',
	#tag : 'Rules'
}

{ #category : 'instance creation' }
DLProgram class >> fromFile: aFile [
	"Answer a program from a file in the syntax of Souffle. It can include the files of its folder."

	^ self fromFile: aFile folders: #(  )
]

{ #category : 'instance creation' }
DLProgram class >> fromFile: aFile folders: someFolders [
	"The program can also include the files of these folders, and of the folders in them."

	^ self new
		  addFile: aFile folders: someFolders;
		  yourself
]

{ #category : 'instance creation' }
DLProgram class >> fromString: aString [
	"Answer a program from a text in the syntax of Souffle."

	^ self new
		  addString: aString;
		  yourself
]

{ #category : 'types' }
DLProgram >> addComponentDeclaration: aDeclaration [

	componentDeclarations add: aDeclaration
]

{ #category : 'declaring' }
DLProgram >> addDirective: aDirective [

	^ directives add: aDirective
]

{ #category : 'declaring' }
DLProgram >> addFact: aRule [
	"A rule without a body whose arguments are values is a given fact, which can be removed. When something is wrong with it, it stays a rule and the check says what."

	| atom relation values |
	atom := aRule heads first.
	relation := self relationNamed: atom relationName ifAbsent: [ ^ self addRule: aRule ].
	(relation isDelta or: [ relation arity ~= atom arity ]) ifTrue: [ ^ self addRule: aRule ].
	values := atom arguments
		          with: relation columns
		          collect: [ :each :column | self valueOf: each as: column ifNone: [ ^ self addRule: aRule ] ].
	relation addTuple: values
]

{ #category : 'adding' }
DLProgram >> addFile: aFile [

	self addFile: aFile folders: #(  )
]

{ #category : 'adding' }
DLProgram >> addFile: aFile folders: someFolders [
	"Add what a file says. It can include the files that are in its folder and in the others, or below them, and nothing else."

	| file |
	file := aFile asFileReference.
	self addTextOf: file contents file: file folders: { file parent } , someFolders
]

{ #category : 'declaring' }
DLProgram >> addRelation: aRelation [

	(relations includesKey: aRelation name) ifTrue: [ DLError signal: 'There is already a relation ' , aRelation name ].
	self forgetAnswers.
	^ relations at: aRelation name put: aRelation
]

{ #category : 'declaring' }
DLProgram >> addRule: aRule [

	self forgetAnswers.
	^ rules add: aRule
]

{ #category : 'adding' }
DLProgram >> addString: aString [
	"Add the declarations, the rules and the facts of a text in the syntax of Souffle. An error leaves me as I was."

	self addString: aString folders: #(  )
]

{ #category : 'adding' }
DLProgram >> addString: aString folders: someFolders [
	"The text can include the files that are in these folders, or below them."

	self addTextOf: aString file: nil folders: someFolders
]

{ #category : 'private' }
DLProgram >> addTextOf: aString file: aFileOrNil folders: someFolders [

	(DLParser reading: (DLSourceReader
			  on: aString
			  file: aFileOrNil
			  folders: someFolders
			  wordSize: wordSize)) parseInto: self
]

{ #category : 'declaring' }
DLProgram >> addTypeDeclaration: aDeclaration [

	types := nil.
	arithmetics := Dictionary new.
	relations do: [ :each | each forgetKinds ].
	self forgetAnswers.
	^ typeDeclarations add: aDeclaration
]

{ #category : 'evaluation' }
DLProgram >> answering: aBlock [
	"Bring everything up to date, and answer the value of the block. When it is stopped before its end, what is half done is forgotten."

	self prepare.
	^ [
		  self update.
		  aBlock value ] ifCurtailed: [ self forgetAnswers ]
]

{ #category : 'accessing' }
DLProgram >> arithmeticFor: aKindOrNil [
	"A type can have any name but an empty one."

	^ arithmetics at: (aKindOrNil ifNil: [ #'' ]) ifAbsentPut: [ self newArithmeticFor: aKindOrNil ]
]

{ #category : 'questions' }
DLProgram >> ask: aQuestion [
	"Answer what makes the question true: the values of its variable, or an Array of values when there are several. Each answer is there once, in no order that you can rely on.

	The question is a block whose arguments are the variables and that answers a literal, or a collection of literals that must all be true. Or it is a text:

		program ask: [ :x | reaches @ { 'start'. x } ]
		program ask: 'reaches(""start"", x)'

	Only what the question needs is computed."

	| query names |
	query := DLQuery to: self ask: aQuestion.
	names := query answer columns.
	names ifEmpty: [ DLError signal: 'This question has no variable. Ask it with holds:' ].
	^ names size = 1
		  ifTrue: [ query answers collect: [ :each | each first ] ]
		  ifFalse: [ query answers ]
]

{ #category : 'evaluation' }
DLProgram >> check [
	"Signal an error that says everything that is wrong in me."

	(DLChecker on: self) check
]

{ #category : 'evaluation' }
DLProgram >> clauses [
	"The clauses of my rules, and those of the relations that are equivalences."

	| unfolder |
	unfolder := DLUnfolder in: self.
	^ (rules flatCollect: [ :rule | rule clauses flatCollect: [ :each | unfolder unfold: each ] ])
	  , (self relations flatCollect: [ :each | self equivalenceClausesOf: each ])
]

{ #category : 'private' }
DLProgram >> columnsFrom: someObjects [

	^ someObjects collect: [ :each | DLColumn from: each ] as: Array
]

{ #category : 'types' }
DLProgram >> componentDeclarations [
	"The `.comp` of the texts read so far. Another text can make instances of them."

	^ componentDeclarations
]

{ #category : 'accessing' }
DLProgram >> components [
	"The relations that have rules, in the order of their computation, with those that need each other together."

	self prepare.
	^ components
]

{ #category : 'evaluation' }
DLProgram >> compute [
	"Compute every relation now, but for those that wait for a question."

	self prepare.
	self relations do: [ :each |
		((openNames includes: each name) or: [ each waitsForAQuestion ]) ifFalse: [ self computeRelation: each ] ]
]

{ #category : 'evaluation' }
DLProgram >> computeRelation: aRelation [
	"Compute what the relation needs, or bring it up to date."

	self prepare.
	(openNames includes: aRelation name) ifTrue: [
			DLError signal:
				aRelation name , ' is inline, and its rules give no value to some of their variables: it can only be used in other rules' ].
	self answering: [ aRelation component ifNotNil: [ :component | component compute ] ]
]

{ #category : 'declaring' }
DLProgram >> computedRelation: aName columns: someColumns [
	"Answer a new relation whose facts are computed when they are needed. Say how with `from:by:`."

	^ self addRelation: (DLComputedRelation named: aName columns: someColumns in: self)
]

{ #category : 'copying' }
DLProgram >> copyWithoutAnswers [
	"Answer a program with the same types, relations, given facts and rules, and nothing computed."

	| copy |
	copy := DLProgram new.
	copy
		wordSize: wordSize;
		growthLimit: growthLimit.
	typeDeclarations do: [ :each | copy addTypeDeclaration: each ].
	directives do: [ :each | copy addDirective: each ].
	relations do: [ :each | copy addRelation: (each copyIn: copy) ].
	rules do: [ :each | copy addRule: each ].
	^ copy
]

{ #category : 'accessing' }
DLProgram >> counter [

	^ counter
]

{ #category : 'declaring' }
DLProgram >> declare: aRelation [
	"A text can declare a relation twice: this is found with the other problems."

	^ (relations includesKey: aRelation name)
		  ifTrue: [ redeclared add: aRelation ]
		  ifFalse: [ self addRelation: aRelation ]
]

{ #category : 'accessing' }
DLProgram >> directives [
	"What the text of the program says about files: `.input`, `.output`, `.printsize`."

	^ directives
]

{ #category : 'files' }
DLProgram >> directives: aKind do: aBlock [

	directives do: [ :each | each kind = aKind ifTrue: [ aBlock value: each value: (self relationNamed: each relationName) ] ]
]

{ #category : 'evaluation' }
DLProgram >> equivalenceClausesOf: aRelation [

	| a b c |
	aRelation isEquivalence ifFalse: [ ^ #(  ) ].
	a := DLVariable named: #a.
	b := DLVariable named: #b.
	c := DLVariable named: #c.
	^ {
		  (aRelation @ {
			   b.
			   a } if: aRelation @ {
				   a.
				   b }).
		  (aRelation @ {
			   a.
			   a } if: aRelation @ {
				   a.
				   b }).
		  (aRelation @ {
			   a.
			   c } if: {
				   (aRelation @ {
					    a.
					    b }).
				   (aRelation @ {
					    b.
					    c }) }) } flatCollect: [ :each | each clauses ]
]

{ #category : 'declaring' }
DLProgram >> excludeFromInline: aName [
	"The relation is computed, even if its declaration says `inline`."

	(self relationNamed: aName ifAbsent: [ ^ self ]) addQualifier: 'no_inline'
]

{ #category : 'explaining' }
DLProgram >> explain [
	"Answer a text with the plan: which relations are computed, in which order, and how each rule is evaluated. The order of the parts of a rule comes from the sizes of the relations, as they are now."

	self prepare.
	self update.
	^ String streamContents: [ :stream | components do: [ :each | each explainOn: stream ] separatedBy: [ stream cr ] ]
]

{ #category : 'explaining' }
DLProgram >> explain: aQuestion [
	"Answer a text with the plan for the question, which is written as for `ask:`. A relation such as `reaches[1]` is the part of `reaches` for the values of its first column that are in `?reaches[1]`."

	^ (DLQuery to: self ask: aQuestion) explain
]

{ #category : 'evaluation' }
DLProgram >> forgetAnswers [
	"The rules are not what they were: the next question computes from nothing."

	components ifNil: [ ^ self ].
	components := nil.
	counter := DLCount new.
	relations do: [ :each | each forgetAnswers ]
]

{ #category : 'accessing' }
DLProgram >> growthLimit [
	"The number of facts at which a computation is stopped, when its rules can make new values without end."

	^ growthLimit
]

{ #category : 'accessing' }
DLProgram >> growthLimit: anInteger [

	growthLimit := anInteger
]

{ #category : 'questions' }
DLProgram >> holds: aQuestion [
	"Is there an answer to the question? It is written as for `ask:`."

	^ (DLQuery to: self ask: aQuestion) answers isNotEmpty
]

{ #category : 'initialization' }
DLProgram >> initialize [

	super initialize.
	relations := OrderedDictionary new.
	rules := OrderedCollection new.
	typeDeclarations := OrderedCollection new.
	componentDeclarations := OrderedCollection new.
	directives := OrderedCollection new.
	redeclared := OrderedCollection new.
	arithmetics := Dictionary new.
	records := DLRecords new.
	counter := DLCount new.
	round := DLRound new.
	openNames := #(  ).
	growthLimit := 1000000
]

{ #category : 'evaluation' }
DLProgram >> isPrepared [
	"Is there an answer that a change of the facts would make wrong?"

	^ components isNotNil
]

{ #category : 'evaluation' }
DLProgram >> layersOf: someClauses [

	^ DLLayers of: someClauses in: self
]

{ #category : 'private' }
DLProgram >> newArithmeticFor: aKindOrNil [
	"The kind of a record is the name of its type."

	(aKindOrNil isNil or: [ DLTypes primitives includes: aKindOrNil ]) ifTrue: [ ^ DLArithmetic for: aKindOrNil wordSize: wordSize ].
	^ DLRecordArithmetic for: (self types typeNamed: aKindOrNil) in: self
]

{ #category : 'evaluation' }
DLProgram >> openClauses [

	^ self clauses select: [ :each | openNames includes: each head relationName ]
]

{ #category : 'evaluation' }
DLProgram >> prepare [

	| checker |
	components ifNotNil: [ ^ self ].
	relations do: [ :each | each needNothing ].
	checker := DLChecker on: self.
	checker check.
	openNames := checker openNames.
	self directives: #limitsize do: [ :directive :relation | relation setSizeLimit: directive sizeLimit ].
	relations do: [ :each | each trim ].
	components := (self layersOf: (checker typedClauses collect: [ :each | DLLowering lower: each in: self ])) components
]

{ #category : 'files' }
DLProgram >> readFactsFrom: aDirectory [
	"Read the file of each `.input`: `<relation>.facts`, or `<relation>.json` when it is in JSON, unless its `filename` says otherwise."

	self directives: #input do: [ :directive :relation | self readFactsOf: relation directive: directive from: aDirectory ]
]

{ #category : 'files' }
DLProgram >> readFactsOf: aRelation directive: aDirective from: aDirectory [

	| file |
	file := aDirectory asFileReference resolve: (aDirective fileNameFor: aRelation).
	file exists ifFalse: [ (DLFileError relationNamed: aRelation name line: nil) signal: 'There is no file ' , file pathString ].
	[ file readStreamDo: [ :stream | (DLFactFile for: aRelation directive: aDirective) readFrom: stream ] ]
		on: ZnCharacterEncodingError
		do: [ (DLFileError relationNamed: aRelation name line: nil) signal: file pathString , ' is not a text in UTF-8' ]
]

{ #category : 'accessing' }
DLProgram >> records [
	"What makes my records, and keeps one of each."

	^ records
]

{ #category : 'accessing' }
DLProgram >> redeclared [
	"The relations with the name of another one."

	^ redeclared
]

{ #category : 'evaluation' }
DLProgram >> refresh [
	"Compute everything from nothing at the next question: objects of the image have changed. The collections are read again, the blocks asked again, and each value is found by its new hash."

	self forgetAnswers.
	relations do: [ :each | each refresh ]
]

{ #category : 'declaring' }
DLProgram >> relation: aName columns: someColumns [
	"Answer a new relation. A column is a name, or an association between a name and the name of a type."

	^ self addRelation: (DLRelation named: aName columns: someColumns in: self)
]

{ #category : 'declaring' }
DLProgram >> relation: aName of: aCollectionOrBlock columns: someColumns [
	"Answer a new relation with a fact for each object. A column is a name with a selector or a block, as `#size -> [ :each | each size ]`, or a name that is the selector too."

	^ self addRelation: (DLObjectsRelation
			   named: aName
			   of: aCollectionOrBlock
			   columns: someColumns
			   in: self)
]

{ #category : 'declaring' }
DLProgram >> relation: aName of: aCollectionOrBlock to: aSelectorOrBlock columns: someColumns [
	"Answer a new relation between each object and each of the values that the selector or the block answers for it: `relation: 'sends' of: methods to: #messages columns: #( method selector )`."

	^ self addRelation: (DLManyValuesRelation
			   named: aName
			   of: aCollectionOrBlock
			   to: aSelectorOrBlock
			   columns: someColumns
			   in: self)
]

{ #category : 'declaring' }
DLProgram >> relationNamed: aName [

	^ self relationNamed: aName ifAbsent: [ DLError signal: 'There is no relation ' , aName ]
]

{ #category : 'declaring' }
DLProgram >> relationNamed: aName ifAbsent: aBlock [

	^ relations at: aName asString ifAbsent: aBlock
]

{ #category : 'accessing' }
DLProgram >> relations [

	^ relations values
]

{ #category : 'declaring' }
DLProgram >> removeRule: aRule [

	rules remove: aRule ifAbsent: [ DLError signal: 'This rule is not in the program: ' , aRule printString ].
	self forgetAnswers.
	^ aRule
]

{ #category : 'accessing' }
DLProgram >> round [
	"The number of the round that is computed."

	^ round
]

{ #category : 'declaring' }
DLProgram >> rule: aBlock [
	"The arguments of the block are the variables of the rule, under the same names. It answers a rule, or an atom for a fact."

	| rule |
	rule := aBlock valueWithArguments: (aBlock argumentNames collect: [ :each | DLVariable named: each asSymbol ] as: Array).
	^ self addRule: (rule isAtom
			   ifTrue: [ rule asRule ]
			   ifFalse: [ rule ])
]

{ #category : 'accessing' }
DLProgram >> rules [

	^ rules
]

{ #category : 'types' }
DLProgram >> type: aString branches: someAssociations [
	"Declare a sum type: `program type: 'Shape' branches: { 'Circle' -> { 'radius' -> 'number' }. 'Point' -> #() }`."

	self addTypeDeclaration: (DLSumDeclaration
			 name: aString
			 branches: (someAssociations collect: [ :each | DLBranch name: each key fields: (self columnsFrom: each value) ]))
]

{ #category : 'types' }
DLProgram >> type: aString recordOf: someColumns [
	"Declare a type of records: `program type: 'List' recordOf: { 'head' -> 'number'. 'tail' -> 'List' }`."

	self addTypeDeclaration: (DLRecordDeclaration name: aString fields: (self columnsFrom: someColumns))
]

{ #category : 'declaring' }
DLProgram >> type: aString subtypeOf: anotherString [
	"Declare a type with fewer values than another one: `program type: 'City' subtypeOf: 'symbol'`."

	self addTypeDeclaration: (DLTypeDeclaration name: aString form: #subset names: { anotherString })
]

{ #category : 'declaring' }
DLProgram >> type: aString unionOf: someStrings [

	self addTypeDeclaration: (DLTypeDeclaration name: aString form: #union names: someStrings asArray)
]

{ #category : 'accessing' }
DLProgram >> typeDeclarations [

	^ typeDeclarations
]

{ #category : 'accessing' }
DLProgram >> types [

	^ types ifNil: [ types := DLTypes for: typeDeclarations ]
]

{ #category : 'evaluation' }
DLProgram >> update [
	"Some facts were added or removed: compute again what depends on them."

	(relations anySatisfy: [ :each | each hasPending ]) ifFalse: [ ^ self ].
	relations do: [ :each | each change begin ].
	relations do: [ :each | each takePending ].
	components do: [ :each | each isComputed ifTrue: [ each update ] ].
	relations do: [ :each | each compact ]
]

{ #category : 'private' }
DLProgram >> valueOf: aTerm as: aColumn ifNone: aBlock [

	| kind |
	kind := self types kindOf: aColumn typeName.
	aTerm isRecord ifTrue: [ ^ self valueOfRecord: aTerm as: kind ifNone: aBlock ].
	aTerm isConstant ifFalse: [ ^ aBlock value ].
	kind ifNil: [
			^ aColumn hasType
				  ifTrue: [ aBlock value ]
				  ifFalse: [ aTerm value ] ].
	aTerm value ifNil: [ ^ (self types typeNamed: aColumn typeName) isRecord ifFalse: [ aBlock value ] ].
	^ ((aTerm possibleKinds includes: kind) and: [ (self arithmeticFor: kind) holds: aTerm value ])
		  ifTrue: [ aTerm value ]
		  ifFalse: [ aBlock value ]
]

{ #category : 'private' }
DLProgram >> valueOfRecord: aRecordTerm as: aKind ifNone: aBlock [
	"The type says what the fields are."

	| fields |
	fields := aKind ifNotNil: [
		          (self types typeNamed: aKind) ifNotNil: [ :type | type isPrimitive ifFalse: [ type fieldsOf: aRecordTerm tag ] ] ].
	(fields isNotNil and: [ fields size = aRecordTerm arguments size ]) ifFalse: [ ^ aBlock value ].
	^ self records
		  tag: aRecordTerm tag
		  withAll:
		  (aRecordTerm arguments with: fields collect: [ :each :field | self valueOf: each as: field ifNone: [ ^ aBlock value ] ])
]

{ #category : 'questions' }
DLProgram >> why: aQuestion [
	"Answer a proof of a fact: `program why: 'reaches(""start"", ""stop"")'`. The question is one atom, written as for `ask:`. When it has variables, I prove one of the facts that fit. Only what the question needs is computed."

	^ (DLQuery to: self ask: aQuestion) why
]

{ #category : 'accessing' }
DLProgram >> wordSize [

	^ wordSize
]

{ #category : 'accessing' }
DLProgram >> wordSize: anIntegerOrNil [
	"With 32 or 64, integers wrap around as in a processor and as in Souffle. With nil, they have no limit."

	wordSize := anIntegerOrNil.
	arithmetics := Dictionary new.
	self forgetAnswers
]

{ #category : 'files' }
DLProgram >> writeAnswersOn: aStream [
	"Write what goes to the terminal in Souffle: each `.output` with `IO=stdout`, and the size for each `.printsize`."

	self directives: #output do: [ :directive :relation |
		directive isForTerminal ifTrue: [ (DLFactFile for: relation directive: directive) writeTitledOn: aStream ] ].
	self directives: #printsize do: [ :directive :relation |
			aStream
				nextPutAll: relation name;
				tab;
				print: relation size;
				lf ]
]

{ #category : 'files' }
DLProgram >> writeAnswersTo: aDirectory [
	"Write the file of each `.output`: `<relation>.csv`, or `<relation>.json` when it is in JSON, unless its `filename` says otherwise."

	self directives: #output do: [ :directive :relation |
			directive isForTerminal ifFalse: [
					| file |
					file := aDirectory asFileReference resolve: (directive fileNameFor: relation).
					file parent exists ifFalse: [
						(DLFileError relationNamed: relation name line: nil) signal: 'There is no directory ' , file parent pathString ].
					file ensureDelete.
					file writeStreamDo: [ :stream | (DLFactFile for: relation directive: directive) writeOn: stream ] ] ]
]
