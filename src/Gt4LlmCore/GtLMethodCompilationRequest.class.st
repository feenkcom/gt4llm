"
Request object for compiling a method into a class.
"
Class {
	#name : #GtLMethodCompilationRequest,
	#superclass : #Object,
	#instVars : [
		'methodClassName',
		'sourceCode',
		'protocol',
		'classSide'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #accessing }
GtLMethodCompilationRequest >> classSide [
	^ classSide
]

{ #category : #accessing }
GtLMethodCompilationRequest >> classSide: aBoolean [
	classSide := aBoolean
]

{ #category : #magritte }
GtLMethodCompilationRequest >> classSideDescription [
	<magritteDescription>
	^ MABooleanDescription new
		label: 'Class side';
		accessor: #classSide;
		comment: 'True for a method of the class side.';
		beRequired
]

{ #category : #views }
GtLMethodCompilationRequest >> gtSourceCodeFor: aView [
	<gtView>
	sourceCode ifNil: [ ^ aView empty ].
	
	^ aView textEditor
		title: 'Source code';
		priority: 10;
		text: [ sourceCode ];
		aptitude: BrGlamorousCodeEditorAptitude;
		styler: [ BrRBTextStyler new ]
]

{ #category : #testing }
GtLMethodCompilationRequest >> isClassSide [
	^ classSide
]

{ #category : #accessing }
GtLMethodCompilationRequest >> methodClassName [
	^ methodClassName
]

{ #category : #accessing }
GtLMethodCompilationRequest >> methodClassName: aString [
	methodClassName := aString
]

{ #category : #magritte }
GtLMethodCompilationRequest >> methodClassNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Class name';
		accessor: #methodClassName;
		comment: 'The name of the class or trait, without " class": classSide tells the side.';
		beRequired
]

{ #category : #printing }
GtLMethodCompilationRequest >> printOn: aStream [
	super printOn: aStream.
	aStream parenthesize: [
		self methodClassName ifNotNil: [ :cn | aStream nextPutAll: cn ].
		self isClassSide ifTrue: [ aStream nextPutAll: ' class' ].
		aStream nextPutAll: '>>'.
		self sourceCode ifNotNil: [ :sc |
			| firstLine |
			firstLine := sc lines first.
			aStream nextPutAll: (firstLine first: (30 min: firstLine size)) ] ]
]

{ #category : #accessing }
GtLMethodCompilationRequest >> protocol [
	^ protocol
]

{ #category : #accessing }
GtLMethodCompilationRequest >> protocol: aString [
	protocol := aString
]

{ #category : #magritte }
GtLMethodCompilationRequest >> protocolDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Protocol';
		accessor: #protocol;
		comment: 'Required for a new method, including one that overrides an inherited method or a method provided by a trait; without it the new method is not compiled. Omit it when modifying an existing method: the method keeps its current protocol. Changing the protocol of an extension method (a protocol starting with *) moves the method to a different package.';
		yourself
]

{ #category : #accessing }
GtLMethodCompilationRequest >> sourceCode [
	^ sourceCode
]

{ #category : #accessing }
GtLMethodCompilationRequest >> sourceCode: aString [
	sourceCode := aString
]

{ #category : #magritte }
GtLMethodCompilationRequest >> sourceCodeDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Source code';
		accessor: #sourceCode;
		comment: 'The whole method: its selector, arguments and body, without the class name. It is formatted before compiling.';
		beRequired
]
