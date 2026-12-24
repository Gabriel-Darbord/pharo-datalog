"
I measure one question in three ways, from the same facts: the engine, a loop written by hand, and the interpreter of Souffle.

	DLBenchmark reportIn: FileLocator temp / 'datalog-benchmarks'

answers a table in Markdown, with a line for each way and each of my subclasses. A subclass has the facts, the rules, and the loop.

A time goes from the facts to the answers, and is the best of three. For Souffle it is the time of the whole process, which reads the facts from files. The memory is what the answers keep once they are there, with the indexes. For Souffle it is the difference between the most that the process used with the rules and without them.

Souffle runs only when the environment variable `DATALOG_SOUFFLE_SHELL` names a command that runs a shell script where `souffle` and `python3` are found, for example `sh`.
"
Class {
	#name : 'DLBenchmark',
	#superclass : 'Object',
	#instVars : [
		'facts'
	],
	#category : 'Datalog-Benchmarks',
	#package : 'Datalog-Benchmarks'
}

{ #category : 'reporting' }
DLBenchmark class >> reportIn: aDirectory [

	^ String streamContents: [ :stream |
			  stream
				  << '| Question | Computed by | Answers | Time | Memory |';
				  lf;
				  << '| --- | --- | ---: | ---: | ---: |';
				  lf.
			  self subclasses do: [ :each | each new writeOn: stream in: aDirectory asFileReference ] ]
]

{ #category : 'accessing' }
DLBenchmark class >> shellOrNil [

	^ OSEnvironment current at: 'DATALOG_SOUFFLE_SHELL' ifAbsent: [ nil ]
]

{ #category : 'accessing' }
DLBenchmark >> answerName [

	^ self subclassResponsibility
]

{ #category : 'running' }
DLBenchmark >> engine [
	"The program, once it has computed the answers."

	| program |
	program := DLProgram fromString: self rules.
	self facts do: [ :each | (program relationNamed: each key) addAll: each value ].
	program compute.
	^ program
]

{ #category : 'accessing' }
DLBenchmark >> facts [
	"The facts of each given relation: associations between a name and an Array of Arrays of numbers."

	^ facts ifNil: [ facts := self makeFacts ]
]

{ #category : 'running' }
DLBenchmark >> loop [
	"Compute the answers without the engine, from the facts. Answer them in the collections that the loop makes."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
DLBenchmark >> makeFacts [

	^ self subclassResponsibility
]

{ #category : 'measuring' }
DLBenchmark >> measure: aBlock size: sizeBlock [
	"Answer the number of answers, the milliseconds, and the bytes kept."

	| before answers times bytes |
	self facts.
	times := (1 to: 3) collect: [ :each |
			         Smalltalk garbageCollect.
			         aBlock timeToRun asMilliSeconds ].
	before := self memoryInUse.
	answers := aBlock value.
	bytes := self memoryInUse - before.
	^ {
		  (sizeBlock value: answers).
		  times min.
		  bytes }
]

{ #category : 'measuring' }
DLBenchmark >> measureEngine [

	^ self measure: [ self engine ] size: [ :program | (program relationNamed: self answerName) size ]
]

{ #category : 'measuring' }
DLBenchmark >> measureLoop [

	^ self measure: [ self loop ] size: [ :answers | self sizeOfLoop: answers ]
]

{ #category : 'souffle' }
DLBenchmark >> measureSouffleIn: aDirectory with: aShell [
	"The files that the script writes have the milliseconds, the most kilobytes in use, and what Souffle printed."

	| place with without |
	place := (aDirectory / self class name) ensureCreateDirectory.
	self writeFilesIn: place.
	LibC runCommand: aShell , ' ' , (place / 'run.sh') pathString.
	with := (place / 'with.txt') contents substrings.
	without := (place / 'without.txt') contents substrings.
	^ {
		  with last asInteger.
		  with first asInteger.
		  (with second asInteger - without second asInteger * 1024) }
]

{ #category : 'measuring' }
DLBenchmark >> memoryInUse [
	"The bytes of the old objects: the size of their space without what is free in it. The collector does not count the young objects here, so I make enough of them for the others to become old."

	| young |
	young := (1 to: 20000) collect: [ :each | Array new: 100 ].
	3 timesRepeat: [ Smalltalk garbageCollect ].
	young := nil.
	^ (Smalltalk vm parameterAt: 1) - (Smalltalk vm parameterAt: 54)
]

{ #category : 'accessing' }
DLBenchmark >> rules [
	"The declarations and the rules, in the syntax that Souffle has too. #answerName names the relation that is asked for."

	^ self subclassResponsibility
]

{ #category : 'souffle' }
DLBenchmark >> script [

	^ 'for name in with without; do python3 - $name > $name.txt <<END
import resource, subprocess, sys, time
times = []
for each in range(3):
    start = time.time()
    printed = subprocess.run(["souffle", "-F.", "-D.", sys.argv[1] + ".dl"], capture_output=True, text=True, check=True).stdout
    times.append(time.time() - start)
print(round(min(times) * 1000), resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss, printed)
END
done' withUnixLineEndings
]

{ #category : 'running' }
DLBenchmark >> sizeOfLoop: answers [
	"The number of the answers that #loop gave."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
DLBenchmark >> title [

	^ self subclassResponsibility
]

{ #category : 'souffle' }
DLBenchmark >> writeFilesIn: aDirectory [

	| inputs |
	inputs := String streamContents: [ :stream |
			          self facts do: [ :each |
					          (stream << '.input ')
						          << each key;
						          lf ] ].
	self facts do: [ :each |
			aDirectory / (each key , '.facts') writeStreamDo: [ :stream |
					each value do: [ :fact |
							fact do: [ :value | stream print: value ] separatedBy: [ stream tab ].
							stream lf ] ] ].
	aDirectory / 'with.dl' writeStreamDo: [ :stream |
			(stream << self rules withUnixLineEndings << String lf << inputs << '.printsize ')
				<< self answerName;
				lf ].
	aDirectory / 'without.dl' writeStreamDo: [ :stream |
			self rules linesDo: [ :line |
					(line beginsWith: '.decl') ifTrue: [
							stream
								<< line;
								lf ] ].
			stream << inputs.
			self facts do: [ :each |
					(stream << '.printsize ')
						<< each key;
						lf ] ].
	aDirectory / 'run.sh' writeStreamDo: [ :stream |
			(stream << 'cd ')
				<< aDirectory pathString;
				lf;
				<< self script;
				lf ]
]

{ #category : 'reporting' }
DLBenchmark >> writeLine: aString with: aMeasure on: aStream [

	(aStream << '| ' << self title << ' | ' << aString << ' | ' << aMeasure first asStringWithCommas << ' | '
	 << (aMeasure second / 1000.0 printShowingDecimalPlaces: 2) << ' s | ' << (aMeasure third / 1000000 printShowingDecimalPlaces: 0))
		<< ' MB |';
		lf
]

{ #category : 'reporting' }
DLBenchmark >> writeOn: aStream in: aDirectory [

	self writeLine: 'Loop written by hand' with: self measureLoop on: aStream.
	self writeLine: 'This engine' with: self measureEngine on: aStream.
	self class shellOrNil ifNotNil: [ :shell |
		self writeLine: 'Souffle 2.5, interpreter' with: (self measureSouffleIn: aDirectory with: shell) on: aStream ]
]
