"
I let the program `souffle` judge the answers of the engine for programs with `choice-domain`, which can have several right answers.

The program that I give to Souffle has no choice. It takes the facts that the engine chose for a relation `r` as given, and gives all that the rules of `r` say to `r_all`. The answer of the engine is right when

- each fact that was chosen is in `r_all`,
- no two of them have the same key,
- each other fact of `r_all` has the key of a chosen one,
- all the other relations are the same.
"
Class {
	#name : 'DLRandomChoiceComparison',
	#superclass : 'DLRandomComparison',
	#category : 'Datalog-Souffle-Tests',
	#package : 'Datalog-Souffle-Tests'
}

{ #category : 'running' }
DLRandomChoiceComparison >> differencesOf: aProgram written: aRandomProgram in: aDirectory [

	| chosen |
	chosen := aRandomProgram chosen.
	^ (super differencesOf: aProgram written: aRandomProgram in: aDirectory) , (chosen reject: [ :each |
			   self
				   is: (self linesOf: (aProgram relationNamed: each name))
				   aChoiceOf: each key
				   from: (self linesFor: each name , '_all' in: aDirectory) ])
]

{ #category : 'comparing' }
DLRandomChoiceComparison >> is: someLines aChoiceOf: someColumns from: otherLines [

	| keys |
	keys := someLines collect: [ :each | self key: someColumns of: each ].
	^ keys size = someLines size and: [
		  (otherLines includesAll: someLines) and: [ otherLines allSatisfy: [ :each | keys includes: (self key: someColumns of: each) ] ] ]
]

{ #category : 'comparing' }
DLRandomChoiceComparison >> key: someColumns of: aLine [

	| values |
	values := String tab split: aLine.
	^ someColumns collect: [ :each | values at: each ]
]

{ #category : 'running' }
DLRandomChoiceComparison >> programFor: aSeed [

	^ DLRandomRichProgram choiceSeed: aSeed
]

{ #category : 'running' }
DLRandomChoiceComparison >> textFor: aSeed [
	"The answers of the engine become given facts."

	| program |
	program := self computed: (self programFor: aSeed).
	^ String streamContents: [ :stream |
			  stream nextPutAll: (DLRandomRichProgram judgeSeed: aSeed) text.
			  (self programFor: aSeed) chosen do: [ :each |
					  (program relationNamed: each name) do: [ :fact |
							  (DLAtom relation: each name arguments: (fact collect: [ :value | DLConstant value: value ])) writeOn: stream.
							  stream
								  nextPut: $.;
								  lf ] ] ]
]
