"
I look for the methods of the whole image that can be reached from `OrderedCollection >> #removeFirst`, when a method can call each method with a selector that it sends.

The methods and the selectors are numbers here, so that Souffle can read the same facts.
"
Class {
	#name : 'DLCallsBenchmark',
	#superclass : 'DLBenchmark',
	#category : 'Datalog-Benchmarks',
	#package : 'Datalog-Benchmarks'
}

{ #category : 'accessing' }
DLCallsBenchmark >> answerName [

	^ 'reached'
]

{ #category : 'running' }
DLCallsBenchmark >> loop [

	| sends implementors sent reached waiting |
	sends := Dictionary new.
	implementors := Dictionary new.
	self facts first value do: [ :each | (implementors at: each second ifAbsentPut: [ OrderedCollection new ]) add: each first ].
	self facts second value do: [ :each | (sends at: each first ifAbsentPut: [ OrderedCollection new ]) add: each second ].
	sent := Set new.
	reached := Set with: self facts last value first first.
	waiting := reached asOrderedCollection.
	[ waiting isEmpty ] whileFalse: [
			sends at: waiting removeLast ifPresent: [ :selectors |
					selectors do: [ :selector |
							(sent includes: selector) ifFalse: [
									sent add: selector.
									implementors at: selector ifPresent: [ :methods |
											methods do: [ :each |
													(reached includes: each) ifFalse: [
															reached add: each.
															waiting add: each ] ] ] ] ] ] ].
	^ {
		  reached.
		  sends.
		  implementors }
]

{ #category : 'accessing' }
DLCallsBenchmark >> makeFacts [

	| methods numbers selectors number |
	methods := DLCode new methods asArray.
	numbers := DLObjectSet new.
	selectors := Dictionary new.
	number := [ :selector | selectors at: selector ifAbsentPut: [ selectors size + 1 ] ].
	^ {
		  ('method' -> (methods withIndexCollect: [ :each :index |
				    {
					    index.
					    (number value: each selector) } ])).
		  ('sends' -> (Array streamContents: [ :stream |
				    methods withIndexDo: [ :each :index |
						    each messages do: [ :selector |
								    stream nextPut: {
										    index.
										    (number value: selector) } ] ] ])).
		  ('start' -> { { (methods indexOf: OrderedCollection >> #removeFirst) } }) }
]

{ #category : 'accessing' }
DLCallsBenchmark >> rules [
	"The relation `sent` keeps each selector once, so that the methods of a selector are looked up once."

	^ '.decl method(m: number, s: number)
.decl sends(m: number, s: number)
.decl start(m: number)
.decl sent(s: number)
.decl reached(m: number)
reached(m) :- start(m).
sent(s) :- reached(m), sends(m, s).
reached(n) :- sent(s), method(n, s).
'
]

{ #category : 'running' }
DLCallsBenchmark >> sizeOfLoop: answers [

	^ answers first size
]

{ #category : 'accessing' }
DLCallsBenchmark >> title [

	^ 'Methods that one method reaches'
]
