"
I say what to load for the Datalog engine.

- `Core`: the engine, and rules as text. It knows nothing about code.
- `Code`: the ready relations and questions about the code of the image.
- `Inspector`: the panes of the inspector.
- `default`: the three above.
- `Benchmarks`: the measures of docs/performance.md.
- `Tests`: the tests too. Some of them read the programs of Souffle that are in the repository.
"
Class {
	#name : 'BaselineOfDatalog',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfDatalog',
	#package : 'BaselineOfDatalog'
}

{ #category : 'baselines' }
BaselineOfDatalog >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec
				package: 'Datalog-Core';
				package: 'Datalog-Code' with: [ spec requires: #( 'Datalog-Core' ) ];
				package: 'Datalog-Inspector' with: [ spec requires: #( 'Datalog-Core' ) ];
				package: 'Datalog-Benchmarks' with: [ spec requires: #( 'Datalog-Code' ) ];
				package: 'Datalog-Tests' with: [ spec requires: #( 'Datalog-Core' ) ];
				package: 'Datalog-Code-Tests' with: [ spec requires: #( 'Datalog-Code' 'Datalog-Benchmarks' ) ];
				package: 'Datalog-Inspector-Tests' with: [ spec requires: #( 'Datalog-Inspector' ) ];
				package: 'Datalog-Souffle-Tests' with: [ spec requires: #( 'Datalog-Core' 'Datalog-Tests' ) ].
			spec
				group: 'Core' with: #( 'Datalog-Core' );
				group: 'Code' with: #( 'Datalog-Code' );
				group: 'Inspector' with: #( 'Datalog-Inspector' );
				group: 'default' with: #( 'Core' 'Code' 'Inspector' );
				group: 'Benchmarks' with: #( 'Datalog-Benchmarks' );
				group: 'Tests' with: #( 'default' 'Datalog-Tests' 'Datalog-Code-Tests' 'Datalog-Inspector-Tests'
						   'Datalog-Souffle-Tests' ) ]
]
