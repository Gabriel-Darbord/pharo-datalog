"
I run the examples in the class comments.

An example is the lines that begin with a tab. All the examples of one comment are run as one piece of code, because the later ones use the variables of the first. An example that is no Pharo code, such as a rule in text, is left out.
"
Class {
	#name : 'DLCommentTest',
	#superclass : 'TestCase',
	#category : 'Datalog-Tests-Comments',
	#package : 'Datalog-Tests',
	#tag : 'Comments'
}

{ #category : 'helpers' }
DLCommentTest >> codeOf: aClass [
	"The examples that are Pharo code, as one piece."

	^ (self examplesOf: aClass) inject: '' into: [ :code :each |
			  | longer |
			  longer := code isEmpty
				            ifTrue: [ each ]
				            ifFalse: [ code , '.' , String cr , each ].
			  (self isCode: longer)
				  ifTrue: [ longer ]
				  ifFalse: [ code ] ]
]

{ #category : 'helpers' }
DLCommentTest >> compilerFor: aString [

	^ OpalCompiler new
		  source: aString;
		  isScripting: true;
		  yourself
]

{ #category : 'accessing' }
DLCommentTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'helpers' }
DLCommentTest >> examplesOf: aClass [
	"The blocks of lines with a tab."

	| examples lines |
	examples := OrderedCollection new.
	lines := OrderedCollection new.
	aClass comment lines , #( 'end' ) do: [ :line |
			(line beginsWith: String tab)
				ifTrue: [ lines add: line ]
				ifFalse: [
						(line isEmpty or: [ lines isEmpty ]) ifFalse: [
								examples add: (String cr join: lines) trimRight.
								lines := OrderedCollection new ] ] ].
	^ examples
]

{ #category : 'helpers' }
DLCommentTest >> isCode: aString [

	^ ([ (self compilerFor: aString) parse ]
		   on: Error
		   do: [ ^ false ]) isFaulty not
]

{ #category : 'helpers' }
DLCommentTest >> packages [
	"Without the benchmarks, whose example takes long."

	^ #( 'Datalog-Core' 'Datalog-Code' 'Datalog-Inspector' ) collect: [ :each | each asPackage ]
]

{ #category : 'tests' }
DLCommentTest >> testExamplesRun [

	| done |
	done := OrderedCollection new.
	self packages do: [ :package |
			package definedClasses do: [ :each |
					| code |
					code := self codeOf: each.
					code ifNotEmpty: [
							(self compilerFor: code) evaluate.
							done add: each name ] ] ].
	self
		assertCollection: done
		includesAll: #( DLProgram DLRelation DLProof DLObjectsRelation DLComputedRelation DLManyValuesRelation DLQuery DLTable )
]
