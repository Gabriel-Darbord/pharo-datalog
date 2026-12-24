"
I say what to load for the Datalog engine.

- `Core`: the engine, and rules as text. It knows nothing about code.
- `Code`: the ready relations and questions about the code of the image.
- `Inspector`: the panes of the inspector.
- `default`: the three above.
- `Tests`: the tests too, with the programs of Soufflé that they read.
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
				package: 'Datalog-Tests' with: [ spec requires: #( 'Datalog-Core' ) ];
				package: 'Datalog-Souffle-Tests' with: [ spec requires: #( 'Datalog-Core' 'Datalog-Tests' ) ].
			spec
				group: 'Core' with: #( 'Datalog-Core' );
				group: 'default' with: #( 'Core' );
				group: 'Tests' with: #( 'Datalog-Tests' 'Datalog-Souffle-Tests' ) ]
]
