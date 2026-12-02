"
I call the tools that take or answer methods as an agent calls them: through a {{gtClass:GtLMcpServer}}, with JSON arguments, reading the JSON text of the result. Methods are named by method references, written as Collection class>>#withAll: (see {{gtClass:GtLMethodReference}}). Examples that compile or remove methods use a subject class that they create and remove.
"
Class {
	#name : #GtLMethodReferenceToolCallExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #private }
GtLMethodReferenceToolCallExamples >> call: aToolName arguments: aDictionary on: aServer [
	"The result of the tools/call request, a dictionary with content and isError"

	| anExamples |
	anExamples := GtLMcpServerExamples new.
	^ anExamples
		toolCallResultFrom: (aServer
				handleRequest: (anExamples
						toolCallRequestWithId: 1
						name: aToolName
						arguments: aDictionary))
]

{ #category : #examples }
GtLMethodReferenceToolCallExamples >> compileAndRemoveMethods [
	"compileMethods takes a class and a side and answers method references, which removeMethods takes"

	<gtExample>
	| aServer aClassName aCompiled aRemoved aReferences |
	aServer := self
			serverWith: {GtLMagritteToolForMethodsCompilation new.
					GtLMagritteToolForMethodsRemoval new}.
	[ aClassName := self createSubjectClass name asString.
	aCompiled := self
			jsonOf: (self
					call: 'compileMethods'
					arguments: {'methods'
								-> {{'methodClassName' -> aClassName.
											'sourceCode' -> 'answer ^ 42'.
											'protocol' -> 'examples'.
											'classSide' -> false} asDictionary.
										{'methodClassName' -> aClassName.
											'sourceCode' -> 'create ^ self new'.
											'protocol' -> 'examples'.
											'classSide' -> true} asDictionary}} asDictionary
					on: aServer).
	aReferences := (aCompiled at: 'methodCompilationResults')
			collect: [ :each | each at: 'methodReference' ].
	self
		assert: aReferences asArray
		equals: {aClassName , '>>#answer'.
				aClassName , ' class>>#create'}.
	aRemoved := self
			jsonOf: (self
					call: 'removeMethods'
					arguments: {'methodReferences' -> aReferences asArray} asDictionary
					on: aServer).
	self
		assert: ((aRemoved at: 'methods') collect: [ :each | each at: 'methodReference' ]) asArray
		equals: aReferences asArray.
	self
		assert: ((aRemoved at: 'methods') collect: [ :each | each at: 'status' ]) asArray
		equals: #('removed' 'removed').
	self assert: (self subjectClassName asClass includesSelector: #answer) not ]
		ensure: [ self removeSubjectClass ].
	^ aRemoved
]

{ #category : #private }
GtLMethodReferenceToolCallExamples >> createSubjectClass [
	self removeSubjectClass.
	^ ((Object << self subjectClassName)
		slots: {};
		package: 'Gt4LlmCore-Examples') install
]

{ #category : #examples }
GtLMethodReferenceToolCallExamples >> getCodeOfMethod [
	<gtExample>
	| aResult aJson |
	aResult := self
			call: GtLMagritteToolForMethodSource new name
			arguments: {'methodReference' -> 'TGtLExampleTrait classTrait>>#classTraitMethod'}
					asDictionary
			on: (self serverWith: {GtLMagritteToolForMethodSource new}).
	self assert: (aResult at: 'isError') not.
	aJson := self jsonOf: aResult.
	self
		assert: (aJson at: 'methodReference')
		equals: 'TGtLExampleTrait class>>#classTraitMethod'.
	^ aJson
]

{ #category : #examples }
GtLMethodReferenceToolCallExamples >> getCodeOfMethods [
	<gtExample>
	| aResult aJson aMethods |
	aResult := self
			call: 'getCodeOfMethods'
			arguments: {'methodReferences'
						-> {'Collection class>>#withAll:'.
								'GtLMethodReferenceToolCallExamples>>#printString'}} asDictionary
			on: (self serverWith: {GtLMagritteToolForMethodsSource new}).
	self assert: (aResult at: 'isError') not.
	aJson := self jsonOf: aResult.
	aMethods := aJson at: 'methods'.
	self
		assert: (aMethods first at: 'methodReference')
		equals: 'Collection class>>#withAll:'.
	self
		assert: (aMethods first at: 'sourceCode')
		equals: (Collection class >> #withAll:) sourceCode.
	self
		assert: (aMethods second at: 'definingMethodReference')
		equals: 'Object>>#printString'.
	self
		assert: (aMethods second at: 'missingObjectName')
		equals: 'GtLMethodReferenceToolCallExamples>>#printString'.
	^ aJson
]

{ #category : #private }
GtLMethodReferenceToolCallExamples >> jsonOf: aToolCallResult [
	^ STONJSON fromString: ((aToolCallResult at: 'content') first at: 'text')
]

{ #category : #examples }
GtLMethodReferenceToolCallExamples >> previewRenameListsMethodReferences [
	"The method changes of a refactoring are flat entries with a kind and a method reference"

	<gtExample>
	| aJson aMethods |
	[ | aClass |
	aClass := self createSubjectClass.
	aClass compile: 'gtLlmReferenceExampleAnswer ^ 42' classified: 'examples'.
	aClass class
		compile: 'answerOfNew ^ self new gtLlmReferenceExampleAnswer'
		classified: 'examples'.
	aJson := self
			jsonOf: (self
					call: GtLToolForPreviewRefactoring new name
					arguments: {'transformations'
								-> {{'RenameMethod'
												-> {'methodToRename' -> (aClass name asString , '>>#gtLlmReferenceExampleAnswer').
														'newMethodName' -> 'gtLlmReferenceExampleRenamedAnswer'}
														asDictionary} asDictionary}} asDictionary
					on: (self serverWith: {GtLToolForPreviewRefactoring new})) ]
		ensure: [ self removeSubjectClass ].
	aMethods := (aJson at: 'methodChanges') at: 'methods'.
	self
		assert: (aMethods collect: [ :each | (each at: 'kind') -> (each at: 'methodReference') ]) asSet
		equals: {'added method'
					-> (self subjectClassName asString , '>>#gtLlmReferenceExampleRenamedAnswer').
				'removed method'
					-> (self subjectClassName asString , '>>#gtLlmReferenceExampleAnswer').
				'modified method' -> (self subjectClassName asString , ' class>>#answerOfNew')} asSet.
	self
		assert: (aMethods allSatisfy: [ :each | each keys asSet = #('kind' 'methodReference') asSet ]).
	^ aJson
]

{ #category : #examples }
GtLMethodReferenceToolCallExamples >> removeMethod [
	<gtExample>
	| aResult aJson |
	[ self createSubjectClass compile: 'answer ^ 42' classified: 'examples'.
	aResult := self
			call: GtLMagritteToolForMethodRemoval new name
			arguments: {'methodReference' -> (self subjectClassName asString , '>>#answer')} asDictionary
			on: (self serverWith: {GtLMagritteToolForMethodRemoval new}).
	self assert: (aResult at: 'isError') not.
	aJson := self jsonOf: aResult.
	self assert: (aJson at: 'methodReference') equals: self subjectClassName asString , '>>#answer'.
	self assert: (aJson at: 'status') equals: 'removed' ]
		ensure: [ self removeSubjectClass ].
	^ aJson
]

{ #category : #private }
GtLMethodReferenceToolCallExamples >> removeSubjectClass [
	self subjectClassName asClassIfPresent: [ :aClass | aClass removeFromSystem ]
]

{ #category : #examples }
GtLMethodReferenceToolCallExamples >> renameMethodTakesAReference [
	<gtExample>
	| aJson |
	[ | aClass |
	aClass := self createSubjectClass.
	aClass compile: 'gtLlmReferenceExampleAnswer ^ 42' classified: 'examples'.
	aJson := self
			jsonOf: (self
					call: GtLMagritteToolForMethodRename new name
					arguments: {'methodToRename'
								-> (aClass name asString , '>>#gtLlmReferenceExampleAnswer').
							'newMethodName' -> 'gtLlmReferenceExampleRenamedAnswer'} asDictionary
					on: (self serverWith: {GtLMagritteToolForMethodRename new})).
	self assert: (aJson at: 'status') equals: 'applied'.
	self assert: (aClass includesSelector: #gtLlmReferenceExampleRenamedAnswer).
	self
		assert: (((aJson at: 'methodChanges') at: 'methods')
				collect: [ :each | each at: 'methodReference' ]) asSet
		equals: {self subjectClassName asString , '>>#gtLlmReferenceExampleAnswer'.
				self subjectClassName asString , '>>#gtLlmReferenceExampleRenamedAnswer'} asSet ]
		ensure: [ self removeSubjectClass ].
	^ aJson
]

{ #category : #examples }
GtLMethodReferenceToolCallExamples >> searchToolsAnswerReferences [
	"The search tools answer method references: each value parses back to a method reference that prints the same, class-side methods included"

	<gtExample>
	| aServer anAnswers |
	aServer := self
			serverWith: {GtLMagritteToolForMethodImplementors new.
					GtLMagritteToolForMethodReferences new.
					GtLMagritteToolForSubstringLiteralSearch new.
					GtLMagritteToolForClassReferences new}.
	anAnswers := {(self
				jsonOf: (self
						call: GtLMagritteToolForMethodImplementors new name
						arguments: {'methodName' -> 'encodedStringFormDescription'} asDictionary
						on: aServer)) at: 'foundMethods'.
			(self
				jsonOf: (self
						call: GtLMagritteToolForMethodReferences new name
						arguments: {'methodName' -> 'encodedStringFormDescription'} asDictionary
						on: aServer)) at: 'foundMethods'.
			(self
				jsonOf: (self
						call: GtLMagritteToolForSubstringLiteralSearch new name
						arguments: {'query' -> 'gtLlmReferenceExample'} asDictionary
						on: aServer)) at: 'foundMethods'.
			(self
				jsonOf: (self
						call: GtLMagritteToolForClassReferences new name
						arguments: {'className' -> 'GtLExampleDescriptionKindVisitor'} asDictionary
						on: aServer)) at: 'references'}.
	anAnswers do: [ :each | self assert: each notEmpty ].
	self
		assert: (anAnswers first
				anySatisfy: [ :each | (GtLMethodReference fromString: each) isClassSide ]).
	anAnswers
		do: [ :anAnswer | 
			anAnswer
				do: [ :each | self assert: (GtLMethodReference fromString: each) signatureString equals: each ] ].
	^ anAnswers
]

{ #category : #private }
GtLMethodReferenceToolCallExamples >> serverWith: aCollectionOfTools [
	| aServer |
	aServer := GtLMcpServer new.
	aCollectionOfTools do: [ :each | aServer addTool: each ].
	^ aServer
]

{ #category : #private }
GtLMethodReferenceToolCallExamples >> subjectClassName [
	^ #GtLMethodReferenceToolCallSubject
]

{ #category : #examples }
GtLMethodReferenceToolCallExamples >> transformationsNameTheirMethodByReference [
	"RemoveMethod, PushUpMethod and RenameMethod name their method with one method reference (methodToRemove, methodToPushUp, methodToRename), which also tells the side"

	<gtExample>
	| aJson aMethods aSubclassName |
	aSubclassName := (self subjectClassName , 'Sub') asSymbol.
	[ | aClass aSubclass |
	aClass := self createSubjectClass.
	aSubclass := ((aClass << aSubclassName)
			slots: {};
			package: 'Gt4LlmCore-Examples') install.
	aClass class
		compile: 'gtLlmReferenceExampleCreate ^ self new'
		classified: 'examples'.
	aClass class
		compile: 'gtLlmReferenceExampleAnswer ^ 42'
		classified: 'examples'.
	aSubclass class
		compile: 'gtLlmReferenceExampleShared ^ 1'
		classified: 'examples'.
	aJson := self
			jsonOf: (self
					call: GtLToolForPreviewRefactoring new name
					arguments: {'transformations'
								-> {{'RemoveMethod'
												-> {'methodToRemove' -> (aClass name asString , ' class>>#gtLlmReferenceExampleCreate')}
														asDictionary} asDictionary.
										{'PushUpMethod'
												-> {'methodToPushUp' -> (aSubclassName asString , ' class>>#gtLlmReferenceExampleShared').
														'targetClassName' -> aClass name asString} asDictionary} asDictionary.
										{'RenameMethod'
												-> {'methodToRename' -> (aClass name asString , ' class>>#gtLlmReferenceExampleAnswer').
														'newMethodName' -> 'gtLlmReferenceExampleRenamedAnswer'}
														asDictionary} asDictionary}} asDictionary
					on: (self serverWith: {GtLToolForPreviewRefactoring new})) ]
		ensure: [ aSubclassName asClassIfPresent: [ :aClass | aClass removeFromSystem ].
			self removeSubjectClass ].
	aMethods := (aJson at: 'methodChanges') at: 'methods'.
	self
		assert: (aMethods collect: [ :each | (each at: 'kind') -> (each at: 'methodReference') ]) asSet
		equals: {'removed method'
					-> (self subjectClassName asString , ' class>>#gtLlmReferenceExampleCreate').
				'removed method' -> (aSubclassName asString , ' class>>#gtLlmReferenceExampleShared').
				'added method' -> (self subjectClassName asString , ' class>>#gtLlmReferenceExampleShared').
				'removed method'
					-> (self subjectClassName asString , ' class>>#gtLlmReferenceExampleAnswer').
				'added method'
					-> (self subjectClassName asString , ' class>>#gtLlmReferenceExampleRenamedAnswer')}
				asSet.
	^ aJson
]
