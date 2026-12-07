"
I show the errors an agent gets for keys that the schema of a tool does not have ({{gtMethod:GtLAbstractMagritteFunctionTool>>#refusesUnknownKeys}}): they name the unknown and the allowed keys with their path, come before the other errors, and inside the alternatives of an anyOf name the one the item fits.
"
Class {
	#name : #GtLToolUnknownKeysExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Support'
}

{ #category : #support }
GtLToolUnknownKeysExamples >> errorOf: aTool arguments: aDictionary [
	"The JSON error that an agent gets for aDictionary"

	^ self jsonOf: (self executeTool: aTool withArguments: aDictionary)
]

{ #category : #examples }
GtLToolUnknownKeysExamples >> errorsInsideAnAlternative [
	"The transformations of previewRefactoring are alternatives (anyOf), each an object with one key. An error inside the alternative an item has, or an extra key next to it, is reported with its path; an item that fits none lists the keys of the alternatives and its own"

	<gtExample>
	| tool json |
	tool := GtLToolForPreviewRefactoring new.
	json := self
			errorOf: tool
			arguments: {'transformations'
						-> {{'AddClass'
										-> {'packageName' -> 'P'.
												'superclassName' -> 'Object'.
												'targetClassName' -> 'GtLUnknownKeysExampleClass'.
												'slotNames' -> #('a')} asDictionary} asDictionary}} asDictionary.
	self
		assert: (json at: 'errorMessage')
		equals: 'Unknown keys in transformations/0/AddClass: slotNames. The allowed keys are: instanceSlotNames, packageName, packageTagName, superclassName, targetClassName.'.
	self
		assert: (json at: 'path') asArray
		equals: #('transformations' 0 'AddClass').
	json := self
			errorOf: tool
			arguments: {'transformations'
						-> {{'RenameClass'
										-> {'className' -> 1.
												'newClassName' -> 'B'} asDictionary} asDictionary}} asDictionary.
	self
		assert: (json at: 'errorMessage')
		equals: '@[transformations/0/RenameClass/className] string expected'.
	json := self
			errorOf: tool
			arguments: {'transformations'
						-> {{'RenameClass'
										-> {'className' -> 'A'.
												'newClassName' -> 'B'} asDictionary.
									'comment' -> 'x'} asDictionary}} asDictionary.
	self
		assert: (json at: 'errorMessage')
		equals: 'Unknown keys in transformations/0: comment. The allowed keys are: RenameClass.'.
	json := self
			errorOf: tool
			arguments: {'transformations'
						-> {{'RenameKlass' -> {'className' -> 'A'} asDictionary} asDictionary}}
					asDictionary.
	self
		assert: ((json at: 'errorMessage')
				beginsWith: '@[transformations/0] anyOf expected: an object with the keys of one of the alternatives: RenameClass; AddClass; ').
	self
		assert: ((json at: 'errorMessage') endsWith: ' Its keys are: RenameKlass.').
	^ json
]

{ #category : #examples }
GtLToolUnknownKeysExamples >> misspelledKeyComesBeforeTheMissingOne [
	"A misspelled key also leaves a required key missing: the agent sees the unknown key first, with the allowed keys. A missing key alone is reported at the root path"

	<gtExample>
	| json |
	json := self
			errorOf: GtLToolForResultPage new
			arguments: {'iterator_id' -> 'abc'.
					'offset' -> 0} asDictionary.
	self
		assert: (json at: 'errorMessage')
		equals: 'Unknown keys in the arguments of getResultPage: iterator_id. The allowed keys are: iteratorId, offset, outputSettings, pageSize.'.
	json := self
			errorOf: GtLMagritteToolForClassRename new
			arguments: Dictionary new.
	self
		assert: (json at: 'missingPropertyNames') asArray
		equals: #('className' 'newClassName').
	self assert: (json at: 'path') asArray equals: {nil}.
	^ json
]

{ #category : #examples }
GtLToolUnknownKeysExamples >> unknownArgumentNamesTheAllowedKeys [
	"An unknown argument is refused instead of ignored, and the error names the allowed keys; a tool without arguments says so"

	<gtExample>
	| json |
	json := self
			errorOf: GtLMagritteToolForClassLookup new
			arguments: {'className' -> 'Object'.
					'includeMethods' -> true} asDictionary.
	self
		assert: (json at: 'errorMessage')
		equals: 'Unknown keys in the arguments of lookupClass: includeMethods. The allowed keys are: className.'.
	self assert: (json at: 'path') asArray equals: {nil}.
	json := self
			errorOf: GtLToolForListTransformations new
			arguments: {'name' -> 'RenameClass'} asDictionary.
	self
		assert: (json at: 'errorMessage')
		equals: 'Unknown keys in the arguments of listTransformations: name. No keys are allowed.'.
	^ json
]

{ #category : #examples }
GtLToolUnknownKeysExamples >> unknownKeyInsideASnippet [
	"The snippets of createLepiterSnippets are alternatives too: an unknown key inside the one an item has is named with its path. Nothing is created"

	<gtExample>
	| json |
	json := self
			errorOf: GtLToolForLepiterSnippetsCreate new
			arguments: {'snippets'
						-> {{'TextSnippet'
										-> {'pageUid' -> 'unknownPage'.
												'snippetText' -> 'a'.
												'pageId' -> 'unknownPage'} asDictionary} asDictionary}} asDictionary.
	self
		assert: (json at: 'errorMessage')
		equals: 'Unknown keys in snippets/0/TextSnippet: pageId. The allowed keys are: databaseId, pageUid, parentSnippetUid, snippetText.'.
	self assert: (json at: 'path') asArray equals: #('snippets' 0 'TextSnippet').
	^ json
]
