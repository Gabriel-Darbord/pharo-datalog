"
I have a method that another one reaches only through a symbol, for the question about the methods that can run.
"
Class {
	#name : 'DLCodeSymbolSample',
	#superclass : 'Object',
	#category : 'Datalog-Code-Tests',
	#package : 'Datalog-Code-Tests'
}

{ #category : 'sample' }
DLCodeSymbolSample >> sampleReached [

	^ 1
]

{ #category : 'sample' }
DLCodeSymbolSample >> sampleSymbolIn: aCollection [
	"The selector is a symbol: nothing sends it here."

	^ aCollection collect: #sampleReached
]
