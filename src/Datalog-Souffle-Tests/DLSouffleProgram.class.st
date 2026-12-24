"
I am one of the test programs of Soufflé: a directory with a `.dl` file, the facts that it reads, and what Soufflé answers.

	(DLSouffleProgram on: 'tests/souffle/evaluation/access1' asFileReference) verdict

My verdict is one of these:

- #same: the engine gives the same relations.
- #refused: Soufflé and the engine refuse the program, for the same reasons at the same lines.
- #excluded: the program uses a part of Soufflé that this engine does not have. The details name it.
- #different: anything else. The details say what.

Integers have 32 bits, as in the Soufflé that wrote the answers. Its floats have 32 bits too, and the ones of Pharo have 64: two floats are the same here when the first six digits are.
"
Class {
	#name : 'DLSouffleProgram',
	#superclass : 'Object',
	#instVars : [
		'directory',
		'program',
		'verdict',
		'details'
	],
	#category : 'Datalog-Souffle-Tests',
	#package : 'Datalog-Souffle-Tests'
}

{ #category : 'instance creation' }
DLSouffleProgram class >> allIn: aDirectory [
	"Every directory with a program that has its name."

	^ ((aDirectory directories select: [ :each | (each / each basename , 'dl') exists ]) sorted: [ :a :b | a basename < b basename ])
		  collect: [ :each | self on: each ]
]

{ #category : 'accessing' }
DLSouffleProgram class >> kinds [
	"The beginning of a message of Souffle, and the kind of the same problem here."

	^ {
		  ('Unable to stratify' -> #stratification).
		  ('Undefined relation' -> #undefinedRelation).
		  ('Attribute ' -> #undefinedColumn).
		  ('Subsumpti' -> #subsumption).
		  ('Relation "' -> #subsumption).
		  ('Unexpected rules' -> #delta).
		  ('Unexpected facts' -> #delta).
		  ('Mismatching arity of relation' -> #arity).
		  ('Underscore in head' -> #unnamedInHead).
		  ('Underscore in' -> #unnamed).
		  ('Argument in fact is not constant' -> #notConstant).
		  ('Mutually dependent aggregate' -> #aggregate).
		  ('Auto-increment functor' -> #counter).
		  ('Undefined type in attribute' -> #undefinedType).
		  ('Undefined' -> #undefinedType).
		  ('Doubly defined' -> #redefinition).
		  ('Name clash' -> #redefinition).
		  ('Redefinition of the predefined type' -> #predefinedType).
		  ('Redefinition of' -> #redefinition).
		  ('Component ' -> #component).
		  ('Referencing undefined component' -> #component).
		  ('Invalid number of type parameters' -> #component).
		  ('Invalid cycle in inheritance' -> #component).
		  ('Override of' -> #component).
		  ('Domains of equivalence' -> #equivalence).
		  ('Equivalence relation' -> #equivalence).
		  ('IO relation' -> #inline).
		  ('Cannot inline' -> #inline).
		  ('Witness problem' -> #witness).
		  ('Ungrounded' -> #ungrounded).
		  ('Infinite descent' -> #circularType).
		  ('Union type' -> #mixedUnion).
		  ('Subset type' -> #subsetOfUnion).
		  ('Branch argument' -> #type).
		  ('Branch ' -> #branch).
		  ('Invalid execution order' -> #plan).
		  ('execution plan' -> #plan).
		  ('Ignored execution plan' -> #plan).
		  ('syntax error' -> #syntax) }
]

{ #category : 'instance creation' }
DLSouffleProgram class >> on: aDirectory [

	^ self new setDirectory: aDirectory
]

{ #category : 'comparing' }
DLSouffleProgram >> answerOf: aRelation [
	"With the magic sets of Souffle, a relation is computed as the answer to a question."

	| variables |
	((self textIn: 'dl') includesSubstring: '.pragma "magic-transform"') ifFalse: [ ^ aRelation ].
	variables := aRelation columns collect: [ :each | DLVariable named: each name asSymbol ].
	^ (DLQuery to: program literal: aRelation @ variables names: (variables collect: [ :each | each name ])) answer
]

{ #category : 'private' }
DLSouffleProgram >> beginningOfPlaceFor: aKind [
	"Most errors say the line themselves. For some, the lines after them say it, and there can be several."

	aKind = #stratification ifTrue: [ ^ 'has cyclic' ].
	aKind = #branch ifTrue: [ ^ 'Branch ' ].
	^ 'Error: '
]

{ #category : 'comparing' }
DLSouffleProgram >> compare [

	self say: #same because: ''.
	(directory / (directory basename , '.err')) exists ifFalse: [ ^ self say: #excluded because: 'no expected answer' ].
	self hasCompressedFacts ifTrue: [ ^ self say: #excluded because: 'compressed file' ].
	[
		[
			program := DLProgram new.
			program
				wordSize: 32;
				addString: (self textIn: 'dl');
				check.
			self showOnTerminal.
			self expectedProblems ifNotEmpty: [ :problems |
				^ self say: #different because: 'nothing is refused, instead of ' , (self printedProblems: problems) ].
			self readFacts.
			self expectedFileProblem ifNotNil: [ program writeAnswersTo: FileSystem memory workingDirectory ].
			self compareAnswers ]
			on: DLFileError
			do: [ :error | self compareFileError: error ] ]
		on: DLError
		do: [ :error | self compareError: error ]
]

{ #category : 'comparing' }
DLSouffleProgram >> compare: aRelation with: someFacts [

	| found missing extra |
	found := aRelation asArray.
	missing := someFacts asSet difference: found.
	extra := found asSet difference: someFacts.
	missing do: [ :fact |
			extra detect: [ :each | self is: each near: fact ] ifFound: [ :each |
					extra remove: each.
					missing := missing copyWithout: fact ] ].
	(missing isEmpty and: [ extra isEmpty ]) ifTrue: [ ^ self ].
	self say: #different because: (String streamContents: [ :stream |
				 stream
					 nextPutAll: aRelation name;
					 nextPutAll: ' has not ';
					 print: (missing asArray first: (missing size min: 3));
					 nextPutAll: ' and has ';
					 print: (extra asArray first: (extra size min: 3));
					 nextPutAll: ', of ';
					 print: someFacts size ])
]

{ #category : 'comparing' }
DLSouffleProgram >> compare: aRelation with: aFile directive: aDirective [
	"First the text, and the values only when it differs: a string with the end of a line in it cannot be read back."

	| found |
	found := String streamContents: [ :stream | (DLFactFile for: aRelation directive: aDirective) writeOn: stream ].
	found lines sorted = aFile contents lines sorted ifFalse: [
		self compare: aRelation with: (self factsIn: aFile for: aRelation directive: aDirective) ]
]

{ #category : 'comparing' }
DLSouffleProgram >> compareAnswers [

	| names |
	names := Set new.
	program directives: #output do: [ :directive :relation |
			directive isForTerminal ifFalse: [
					| file |
					file := directory / (directive fileNameFor: relation) basename.
					names add: file basename.
					file exists
						ifFalse: [ self say: #different because: 'no file for ' , relation name ]
						ifTrue: [ self compare: (self answerOf: relation) with: file directive: directive ] ] ].
	directory files do: [ :each |
			((#( 'csv' 'json' ) includes: each extension) and: [ (names includes: each basename) not ]) ifTrue: [
				self say: #different because: 'no relation for ' , each basename ] ].
	self compareTerminal
]

{ #category : 'comparing' }
DLSouffleProgram >> compareError: anError [

	| found expected |
	(anError isKindOf: DLProgramError) ifFalse: [ ^ self say: #different because: anError messageText ].
	anError problems
		detect: [ :each | each kind = #unsupported ]
		ifFound: [ :each | ^ self say: #excluded because: (each text copyAfterLast: $:) trimBoth ].
	found := (anError problems collect: [ :each | each kind -> (each place ifNotNil: [ :place | place line ]) ]) asSet.
	expected := self expectedProblems.
	"A cycle through a negation has one error in Souffle and one for each negation here."
	((found collect: [ :each | each key ]) asArray = #( stratification ) and: [
		 expected isNotEmpty and: [ found includesAll: expected ] ]) ifTrue: [ found := expected ].
	found = expected ifTrue: [ ^ self say: #refused because: (self printedProblems: found) ].
	self say: #different because: (String streamContents: [ :stream |
				 stream
					 nextPutAll: 'refused for ';
					 nextPutAll: (self printedProblems: (found difference: expected));
					 nextPutAll: ' and not for ';
					 nextPutAll: (self printedProblems: (expected difference: found)) ])
]

{ #category : 'comparing' }
DLSouffleProgram >> compareFileError: anError [
	"The relation and the line are the same. Souffle names the file instead of the relation when it cannot write."

	| expected |
	expected := self expectedFileProblem ifNil: [ ^ self say: #different because: anError messageText ].
	(expected = 'write' or: [ expected = (anError relationName -> anError line) ])
		ifTrue: [ self say: #refused because: anError messageText ]
		ifFalse: [ self say: #different because: anError messageText , ' instead of ' , expected printString ]
]

{ #category : 'comparing' }
DLSouffleProgram >> compareTerminal [
	"The lines, in any order."

	| found |
	found := String streamContents: [ :stream | program writeAnswersOn: stream ].
	found lines sorted = (self textIn: 'out') lines sorted ifFalse: [
		self say: #different because: 'the terminal shows ' , found printString ]
]

{ #category : 'accessing' }
DLSouffleProgram >> details [
	"What is different, or the word for what the engine does not have."

	self verdict.
	^ details
]

{ #category : 'accessing' }
DLSouffleProgram >> directory [

	^ directory
]

{ #category : 'comparing' }
DLSouffleProgram >> expectedFileProblem [
	"An association between a relation and a line, nil for the whole file. `write` for a file that cannot be written, and nil when all the files are good."

	| text |
	text := self textIn: 'err'.
	(text beginsWith: 'Cannot write to') ifTrue: [ ^ 'write' ].
	(text beginsWith: 'Error loading ') ifFalse: [ ^ nil ].
	^ (text substrings: ' ') third
	  -> ((text includesSubstring: ' in line ') ifTrue: [ ((text splitOn: ' in line ') last copyUpTo: $;) asInteger ])
]

{ #category : 'comparing' }
DLSouffleProgram >> expectedProblems [
	"Associations between a kind and a line. An error about a variable that Souffle itself made when it put a relation inline tells again what another one tells."

	| problems kind mark |
	problems := Set new.
	(self textIn: 'err') linesDo: [ :line |
			(line beginsWith: 'Error: ') ifTrue: [ kind := self kindOf: (line allButFirst: 7) ].
			mark := self beginningOfPlaceFor: kind.
			((line beginsWith: mark) and: [ (line includesSubstring: '<inlined_') not ]) ifTrue: [
				problems add: kind -> (self lineIn: line) ] ].
	^ problems
]

{ #category : 'expected' }
DLSouffleProgram >> factsIn: aFile for: aRelation directive: aDirective [

	| relation |
	relation := aRelation copyIn: (DLProgram new
			             wordSize: 32;
			             yourself).
	program typeDeclarations do: [ :each | relation program addTypeDeclaration: each ].
	relation removeAll: (Array streamContents: [ :stream | relation givenDo: [ :each | stream nextPut: each ] ]).
	aFile readStreamDo: [ :stream | (DLFactFile for: relation directive: aDirective) readFrom: stream ].
	^ Array streamContents: [ :stream | relation givenDo: [ :each | stream nextPut: each ] ]
]

{ #category : 'testing' }
DLSouffleProgram >> hasCompressedFacts [
	"Souffle opens a compressed file without being told."

	| facts |
	facts := directory / 'facts'.
	^ facts exists and: [
		  facts files anySatisfy: [ :each | (each binaryReadStreamDo: [ :stream | (stream next: 2) asByteArray ]) = #[ 16r1F 16r8B ] ] ]
]

{ #category : 'comparing' }
DLSouffleProgram >> is: aFact near: anotherFact [
	"The same but for the last digits of the floats."

	aFact with: anotherFact do: [ :one :other |
			(one = other or: [
					 one isFloat and: [
						 other isFloat and: [ (one isNaN and: [ other isNaN ]) or: [ (one - other) abs <= (1.0e-6 * (one abs max: other abs)) ] ] ] ])
				ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'expected' }
DLSouffleProgram >> kindOf: aString [
	"All the messages that have no kind of their own are about types."

	^ (self class kinds detect: [ :each | aString beginsWith: each key ] ifNone: [ nil -> #type ]) value
]

{ #category : 'expected' }
DLSouffleProgram >> lineIn: aString [
	"The number after the last `at line`."

	^ (aString splitOn: ' at line ') last asInteger
]

{ #category : 'accessing' }
DLSouffleProgram >> name [

	^ directory parent basename , '/' , directory basename
]

{ #category : 'printing' }
DLSouffleProgram >> printOn: aStream [

	aStream
		nextPutAll: self name;
		nextPutAll: ': ';
		nextPutAll: self verdict.
	self details ifNotEmpty: [
			aStream
				nextPutAll: ', ';
				nextPutAll: self details ]
]

{ #category : 'comparing' }
DLSouffleProgram >> printedProblems: someAssociations [

	^ ', ' join:
		  ((someAssociations collect: [ :each | each key , ' ' , each value printString ] as: Array) sorted: [ :a :b | a < b ])
]

{ #category : 'comparing' }
DLSouffleProgram >> readFacts [
	"Souffle stops at the first file that is wrong, in an order of its own. So read them all, and let the one that it names come first."

	| errors |
	errors := OrderedCollection new.
	program directives: #input do: [ :directive :relation |
			[ program readFactsOf: relation directive: directive from: directory / 'facts' ]
				on: DLFileError
				do: [ :error | errors add: error ] ].
	errors ifEmpty: [ ^ self ].
	(errors detect: [ :each | self expectedFileProblem = (each relationName -> each line) ] ifNone: [ errors first ]) signal
]

{ #category : 'comparing' }
DLSouffleProgram >> say: aSymbol because: aString [

	verdict := aSymbol.
	details := aString
]

{ #category : 'initialization' }
DLSouffleProgram >> setDirectory: aDirectory [

	directory := aDirectory
]

{ #category : 'comparing' }
DLSouffleProgram >> showOnTerminal [
	"The option `-D-` that Souffle has for one test: every output goes to the terminal, with the names of the columns."

	directory basename = 'output_stdout' ifFalse: [ ^ self ].
	program directives: #output do: [ :directive :relation |
			directive parameters
				at: 'IO' put: 'stdout';
				at: 'headers' put: 'true' ]
]

{ #category : 'accessing' }
DLSouffleProgram >> textIn: anExtension [
	"Some tests have no `.err` or no `.out`, which is the same as an empty one."

	| file |
	file := directory / (directory basename , '.' , anExtension).
	^ file exists
		  ifTrue: [ file contents ]
		  ifFalse: [ '' ]
]

{ #category : 'accessing' }
DLSouffleProgram >> verdict [

	verdict ifNil: [ self compare ].
	^ verdict
]
