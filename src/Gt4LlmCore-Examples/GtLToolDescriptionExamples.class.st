"
I check the descriptions of all tools: every ""Example JSON arguments"" block passes the schema of its tool and the argument reader, and every method or example named in an ""Example JSON arguments"" or ""Example JSON response"" block is a valid {{gtClass:GtLMethodReference}} or {{gtClass:GtLExampleReference}} that resolves in this image, unless its class is a placeholder such as MyClass. I also check that the tools that take references write the form of a reference once in the description and once in the schema comment of each such argument.
"
Class {
	#name : #GtLToolDescriptionExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLToolDescriptionExamples >> descriptionsFitTheClientLimit [
	"Claude Code cuts a tool description longer than 4096 characters and adds '… [truncated]': agents then miss its end, usually the examples"

	<gtExample>
	| aSizes |
	aSizes := Dictionary new.
	self toolClasses
		do: [ :aClass | 
			([ aClass new description ] on: Error do: [ :anError | nil ])
				ifNotNil: [ :aDescription | 
					(aDescription isString and: [ aDescription size > 4096 ])
						ifTrue: [ aSizes at: aClass name put: aDescription size ] ] ].
	self assert: aSizes isEmpty.
	^ aSizes
]

{ #category : #examples }
GtLToolDescriptionExamples >> descriptionsPutJsonUnderExampleHeadings [
	"examplesInClassesRun used to show its arguments as code under Examples:, with a string for the array and a stray ]"

	<gtExample>
	self
		assert: (self jsonBlockHeadingProblemsIn: GtLToolForExampleClassesRun new description)
		equals: #() asOrderedCollection.
	self
		assert: (self
				jsonBlockHeadingProblemsIn: 'Examples:
```
"classNames": "SomeClass"
```')
		equals: {'JSON under another heading: Examples:'} asOrderedCollection.
	^ GtLToolForExampleClassesRun new description
]

{ #category : #private }
GtLToolDescriptionExamples >> endOfJsonObjectIn: aString startingAt: aStart [
	| aDepth isInString isEscaped |
	aDepth := 0.
	isInString := false.
	isEscaped := false.
	aStart
		to: aString size
		do: [ :anIndex | 
			| aCharacter |
			aCharacter := aString at: anIndex.
			isInString
				ifTrue: [ isEscaped
						ifTrue: [ isEscaped := false ]
						ifFalse: [ aCharacter = $\ ifTrue: [ isEscaped := true ].
							aCharacter = $" ifTrue: [ isInString := false ] ] ]
				ifFalse: [ aCharacter = $" ifTrue: [ isInString := true ].
					aCharacter = ${ ifTrue: [ aDepth := aDepth + 1 ].
					aCharacter = $}
						ifTrue: [ aDepth := aDepth - 1.
							aDepth = 0 ifTrue: [ ^ anIndex ] ] ] ].
	^ nil
]

{ #category : #examples }
GtLToolDescriptionExamples >> exampleJsonOfAllTools [
	"Every description can be built and puts its JSON under Example JSON headings, every Example JSON arguments block passes the schema and the argument reader of its tool, and every method or example in an Example JSON response is a valid method or example reference. Only the known unrelated problems are left"

	<gtExample>
	| aProblemsByTool |
	aProblemsByTool := Dictionary new.
	self toolClasses
		do: [ :aClass | 
			(self problemsOfTool: aClass new)
				ifNotEmpty: [ :aProblems | aProblemsByTool at: aClass name put: aProblems ] ].
	self assert: self toolClasses size > 50.
	self
		assert: aProblemsByTool keys asSet
		equals: self toolsWithKnownProblems asSet.
	^ aProblemsByTool
]

{ #category : #private }
GtLToolDescriptionExamples >> exampleReferenceStringsIn: aJson into: aCollection [
	"The values of the JSON fields that name examples"

	aJson isDictionary
		ifTrue: [ aJson
				keysAndValuesDo: [ :aKey :aValue | 
					(aKey = 'exampleReference' and: [ aValue isString ]) ifTrue: [ aCollection add: aValue ].
					self exampleReferenceStringsIn: aValue into: aCollection ] ].
	aJson isArray
		ifTrue: [ aJson do: [ :each | self exampleReferenceStringsIn: each into: aCollection ] ].
	^ aCollection
]

{ #category : #accessing }
GtLToolDescriptionExamples >> expectedReferenceFormCounts [
	"For each tool that takes references: how often the description writes the form, then how often each schema comment that writes it does. renameMethod and previewRefactoring do not list their arguments in the description; previewRefactoring has the RemoveMethod, PushUpMethod and RenameMethod fields"

	^ Dictionary new
		at: #GtLMagritteToolForMethodsSource put: #(1 1);
		at: #GtLMagritteToolForMethodSource put: #(1 1);
		at: #GtLMagritteToolForMethodsRemoval put: #(1 1);
		at: #GtLMagritteToolForMethodRemoval put: #(1 1);
		at: #GtLRefactoringToolForMethodSource put: #(1 1);
		at: #GtLMagritteToolForMethodRename put: #(0 1);
		at: #GtLToolForPreviewRefactoring put: #(0 1 1 1);
		at: #GtLToolForExampleMethodRun put: #(1 1);
		yourself
]

{ #category : #accessing }
GtLToolDescriptionExamples >> inheritedReferencesUsedOnPurpose [
	"getCodeOfMethods shows the answer for an inherited method; examplesInClassesRun and exampleMethodRun show the one for an inherited example method"

	^ #('OrderedCollection>>#isEmpty' 'GtLPdfFileExamples>>#ensureTempDirectory')
]

{ #category : #private }
GtLToolDescriptionExamples >> isPlaceholderClassName: aString [
	^ (aString beginsWith: 'My') or: [ #('Foo' 'Bar' 'Baz') includes: aString ]
]

{ #category : #private }
GtLToolDescriptionExamples >> isToolOfAnotherImage: aTool [
	"The GemStone tools name methods of a GemStone database, which are not in this image"

	^ aTool class withAllSuperclasses anySatisfy: [ :each | each name = #GtGemStoneLlmTool ]
]

{ #category : #private }
GtLToolDescriptionExamples >> jsonBlockHeadingProblemsIn: aString [
	"A JSON value or a code fence must follow an Example JSON heading, where agents and exampleJsonOfAllTools look for it"

	| aProblems aPrevious isJsonLine |
	aProblems := OrderedCollection new.
	isJsonLine := [ :aLine | #('{' '}' '[' ']' '"' '```') anySatisfy: [ :each | aLine beginsWith: each ] ].
	aPrevious := ''.
	aString lines
		do: [ :aLine | 
			| aTrimmed |
			aTrimmed := aLine trimBoth.
			(((aTrimmed beginsWith: '{')
				or: [ (aTrimmed beginsWith: '```') or: [ aTrimmed beginsWith: '"' ] ])
				and: [ aPrevious notEmpty
						and: [ (isJsonLine value: aPrevious) not
								and: [ (aPrevious beginsWith: 'Example JSON') not ] ] ])
				ifTrue: [ aProblems add: 'JSON under another heading: ' , aPrevious ].
			aTrimmed isEmpty ifFalse: [ aPrevious := aTrimmed ] ].
	^ aProblems
]

{ #category : #private }
GtLToolDescriptionExamples >> jsonBlocksIn: aString after: aHeading [
	"The JSON objects that follow each occurrence of aHeading, such as Example JSON arguments"

	| aBlocks anIndex |
	aBlocks := OrderedCollection new.
	anIndex := 1.
	[ (anIndex := aString indexOfSubCollection: aHeading startingAt: anIndex) > 0 ]
		whileTrue: [ | aStart |
			aStart := aString indexOf: ${ startingAt: anIndex.
			aStart > 0
				ifTrue: [ (self endOfJsonObjectIn: aString startingAt: aStart)
						ifNotNil: [ :anEnd | aBlocks add: (aString copyFrom: aStart to: anEnd) ] ].
			anIndex := anIndex + aHeading size ].
	^ aBlocks
]

{ #category : #accessing }
GtLToolDescriptionExamples >> knownProblemReasons [
	"Problems unrelated to method and example references, and not changed here"

	| aReasons |
	aReasons := Dictionary new.
	#(#GtLSmaCCToolForDefinition #GtLSmaCCToolForParserCompilation #GtLSmaCCToolForParserCreation #GtLSmaCCToolForParserTest #GtLSmaCCToolForParserUpdates #GtLToolForStartAgent)
		do: [ :each | aReasons at: each put: 'the example arguments show the inner object without the wrapper property of the schema' ].
	aReasons
		at: #GtGemStoneLlmTool put: 'abstract: its description is a subclass responsibility';
		at: #GtLJsonPlaceholderTool put: 'the description raises until the tool is configured';
		at: #GtLMcpFunctionTool put: 'the description raises until the tool is configured with an MCP client tool';
		at: #GtLToolForChatMethodSearch put: 'the example arguments are under other headings (Examples can be:)';
		at: #GtLToolForTestClassesRun put: 'the example arguments are under other headings (- Run one class:)'.
	^ aReasons
]

{ #category : #accessing }
GtLToolDescriptionExamples >> methodReferenceKeys [
	^ #('methodReference' 'definingMethodReference' 'conflictLocationReference' 'methodToRemove' 'methodToPushUp' 'methodToPushDown' 'methodToRename')
]

{ #category : #private }
GtLToolDescriptionExamples >> methodReferenceStringsIn: aJson into: aCollection [
	"The values of the JSON fields that name methods, also the targets of changes and the missing objects that are methods"

	aJson isDictionary
		ifTrue: [ aJson
				keysAndValuesDo: [ :aKey :aValue | 
					((self methodReferenceKeys includes: aKey) and: [ aValue isString ])
						ifTrue: [ aCollection add: aValue ].
					((#('target' 'missingObjectName') includes: aKey)
						and: [ aValue isString and: [ aValue includesSubstring: '>>' ] ])
						ifTrue: [ aCollection add: aValue ].
					((#('foundMethods' 'references' 'conflictingMethodReferences' 'methodReferences')
						includes: aKey)
						and: [ aValue isArray and: [ aValue allSatisfy: [ :each | each isString ] ] ])
						ifTrue: [ aCollection addAll: aValue ].
					self methodReferenceStringsIn: aValue into: aCollection ] ].
	aJson isArray
		ifTrue: [ aJson do: [ :each | self methodReferenceStringsIn: each into: aCollection ] ].
	^ aCollection
]

{ #category : #examples }
GtLToolDescriptionExamples >> methodToolDescriptionsUseTheFormOfMethodReferences [
	"The tools that take method or example references explain their form with the text of the value class, once in the description when it lists the arguments, and once in the schema comment of each such argument"

	<gtExample>
	| aCounts aToolsTakingReferences |
	aCounts := Dictionary new.
	aToolsTakingReferences := Set new.
	self toolClasses
		do: [ :aClass | 
			| aTool |
			aTool := aClass new.
			(self referenceFormCountsOf: aTool)
				ifNotNil: [ :aCount | aCounts at: aClass name put: aCount ].
			(self takesReferences: aTool) ifTrue: [ aToolsTakingReferences add: aClass name ] ].
	self assert: aCounts equals: self expectedReferenceFormCounts.
	self assert: aToolsTakingReferences equals: self expectedReferenceFormCounts keys asSet.
	self
		assert: (GtLMagritteToolForMethodsSource new description
				includesSubstring: 'or is null when they conflict in the requested class itself').
	^ aCounts
]

{ #category : #private }
GtLToolDescriptionExamples >> problemsOfExampleReferenceString: aString [
	| aReference |
	aReference := [ GtLExampleReference fromString: aString ]
			on: GtLStringEncodedValueParseError
			do: [ :anError | ^ {'names an invalid example: ' , aString} ].
	(self isPlaceholderClassName: aReference methodClassName) ifTrue: [ ^ #() ].
	^ aReference
		exampleIfPresent: [ :anExample | 
			((self referenceIsDefinedByItsClass: aString)
				or: [ self inheritedReferencesUsedOnPurpose includes: aString ])
				ifTrue: [ #() ]
				ifFalse: [ {'names an inherited example: ' , aString} ] ]
		ifMissing: [ :aMissing | {'names a missing example: ' , aString} ]
]

{ #category : #private }
GtLToolDescriptionExamples >> problemsOfMethodReferenceString: aString inTool: aTool [
	| aReference |
	aReference := [ GtLMethodReference fromString: aString ]
			on: GtLStringEncodedValueParseError
			do: [ :anError | ^ {'names an invalid method: ' , aString} ].
	((self isPlaceholderClassName: aReference methodClassName)
		or: [ self isToolOfAnotherImage: aTool ]) ifTrue: [ ^ #() ].
	^ aReference
		compiledMethodIfPresent: [ :aMethod | #() ]
		ifMissing: [ :aMissing | 
			((self inheritedReferencesUsedOnPurpose includes: aString)
				and: [ aReference
						lookupCompiledMethodIfPresent: [ :aMethod | true ]
						ifMissing: [ :anObject | false ] ])
				ifTrue: [ #() ]
				ifFalse: [ {'names a method that is not defined by its class: ' , aString} ] ]
]

{ #category : #private }
GtLToolDescriptionExamples >> problemsOfTool: aTool [
	| aDescription aProblems |
	aProblems := OrderedCollection new.
	aDescription := [ aTool description ]
			on: Error
			do: [ :anError | ^ aProblems copyWith: 'the description raises ' , anError class name ].
	aDescription isString ifFalse: [ ^ aProblems ].
	aProblems addAll: (self jsonBlockHeadingProblemsIn: aDescription).
	(self jsonBlocksIn: aDescription after: 'Example JSON arguments')
		do: [ :aJsonString | 
			[ NeoJSONReader fromString: aJsonString ]
				on: Error
				do: [ :anError | aProblems add: 'arguments are not JSON: ' , aJsonString ].
			(aTool isKindOf: GtLAbstractMagritteFunctionTool)
				ifTrue: [ | anErrors |
					anErrors := aTool
							jsonSchemaArgumentValidationErrorsFor: (GtLFunctionToolCall new
									rawArguments: aJsonString;
									yourself).
					anErrors
						ifEmpty: [ [ aTool parametersDescription readGenericDomainObjectsFrom: aJsonString ]
								on: Error
								do: [ :anError | aProblems add: 'arguments are not read: ' , anError messageText ] ]
						ifNotEmpty: [ aProblems
								add: 'arguments do not match the schema: ' , anErrors first errorMessage ] ] ].
	#('Example JSON arguments' 'Example JSON response')
		do: [ :aHeading | 
			(self jsonBlocksIn: aDescription after: aHeading)
				do: [ :aJsonString | 
					([ NeoJSONReader fromString: aJsonString ] on: Error do: [ :anError | nil ])
						ifNotNil: [ :aJson | 
							(self methodReferenceStringsIn: aJson into: OrderedCollection new)
								do: [ :aString | 
									aProblems
										addAll: (self problemsOfMethodReferenceString: aString inTool: aTool) ].
							(self exampleReferenceStringsIn: aJson into: OrderedCollection new)
								do: [ :aString | aProblems addAll: (self problemsOfExampleReferenceString: aString) ] ] ] ].
	^ aProblems
]

{ #category : #private }
GtLToolDescriptionExamples >> referenceFormCountIn: aString [
	^ {GtLMethodReference encodedStringFormDescription.
		GtLExampleReference encodedStringFormDescription}
		inject: 0
		into: [ :aSum :aForm | aSum + (aString allRangesOfSubstring: aForm) size ]
]

{ #category : #private }
GtLToolDescriptionExamples >> referenceFormCountsOf: aTool [
	"How often the description writes the form of a method or example reference, then how often each schema comment that writes it does; nil when neither writes it"

	| aDescription aComments aDescriptionCount aCommentCounts |
	aDescription := [ aTool description ] on: Error do: [ :anError | ^ nil ].
	aDescription isString ifFalse: [ ^ nil ].
	aComments := [ self schemaCommentsIn: aTool parametersJsonSchemaDictionary into: OrderedCollection new ]
			on: Error
			do: [ :anError | #() ].
	aDescriptionCount := self referenceFormCountIn: aDescription.
	aCommentCounts := (aComments collect: [ :each | self referenceFormCountIn: each ])
			reject: [ :each | each = 0 ].
	(aDescriptionCount = 0 and: [ aCommentCounts isEmpty ]) ifTrue: [ ^ nil ].
	^ {aDescriptionCount} , aCommentCounts asArray
]

{ #category : #private }
GtLToolDescriptionExamples >> referenceIsDefinedByItsClass: aString [
	^ (GtLMethodReference fromString: aString)
		compiledMethodIfPresent: [ :aMethod | true ]
		ifMissing: [ :anObject | false ]
]

{ #category : #private }
GtLToolDescriptionExamples >> schemaCommentsIn: aJson into: aCollection [
	aJson isDictionary
		ifTrue: [ aJson
				keysAndValuesDo: [ :aKey :aValue | 
					(aKey = 'description' and: [ aValue isString ]) ifTrue: [ aCollection add: aValue ].
					self schemaCommentsIn: aValue into: aCollection ] ].
	(aJson isArray or: [ aJson isKindOf: OrderedCollection ])
		ifTrue: [ aJson do: [ :each | self schemaCommentsIn: each into: aCollection ] ].
	^ aCollection
]

{ #category : #private }
GtLToolDescriptionExamples >> schemaPropertyNamesIn: aJson into: aCollection [
	aJson isDictionary
		ifTrue: [ aJson
				keysAndValuesDo: [ :aKey :aValue | 
					(aKey = 'properties' and: [ aValue isDictionary ])
						ifTrue: [ aCollection addAll: aValue keys ].
					self schemaPropertyNamesIn: aValue into: aCollection ] ].
	(aJson isArray or: [ aJson isKindOf: OrderedCollection ])
		ifTrue: [ aJson do: [ :each | self schemaPropertyNamesIn: each into: aCollection ] ].
	^ aCollection
]

{ #category : #private }
GtLToolDescriptionExamples >> takesReferences: aTool [
	"Whether a tool of this image has an argument that is a method or example reference"

	| aNames |
	(self isToolOfAnotherImage: aTool) ifTrue: [ ^ false ].
	aNames := [ self schemaPropertyNamesIn: aTool parametersJsonSchemaDictionary into: Set new ]
			on: Error
			do: [ :anError | ^ false ].
	^ (self methodReferenceKeys , #('methodReferences' 'exampleReference'))
		anySatisfy: [ :each | aNames includes: each ]
]

{ #category : #private }
GtLToolDescriptionExamples >> toolClasses [
	^ (GtLAbstractFunctionTool allSubclasses
		reject: [ :each | each isAbstract or: [ each name endsWith: 'Examples' ] ])
		asSortedCollection: [ :a :b | a name <= b name ]
]

{ #category : #private }
GtLToolDescriptionExamples >> toolsWithKnownProblems [
	^ self knownProblemReasons keys
]
