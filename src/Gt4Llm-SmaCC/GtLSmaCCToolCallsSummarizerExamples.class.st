Class {
	#name : #GtLSmaCCToolCallsSummarizerExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4Llm-SmaCC-Examples'
}

{ #category : #private }
GtLSmaCCToolCallsSummarizerExamples >> createIn: aModel definition: aString [
	^ self
		run: (GtLSmaCCToolForParserCreation new model: aModel)
		with: {'parserCreation'
					-> {'parserClass' -> 'GtLSmaCCSummaryExampleParser'.
							'scannerClass' -> 'GtLSmaCCSummaryExampleScanner'.
							'package' -> 'Gt4Llm-SmaCC'.
							'definition' -> aString} asDictionary} asDictionary
]

{ #category : #examples }
GtLSmaCCToolCallsSummarizerExamples >> grammarCopy [
	<gtExample>
	| grammar copy token production added changedSource originalChanges copiedChanges |
	grammar := (GtSmaCCGrammar
			forDefinition: '<number> : \d+;' , String cr , 'Expression : <number>;')
			parserClassName: 'GtLSmaCCSummaryExampleParser';
			scannerClassName: 'GtLSmaCCSummaryExampleScanner';
			package: 'Gt4Llm-SmaCC';
			yourself.
	self assert: grammar copy isModified not.
	token := grammar rules first.
	production := grammar rules second.
	token source: '<number> : [0-9];'.
	production delete.
	added := grammar addProductionNamed: 'Number' for: production.
	added source: 'Number : <number>;'.
	grammar isGLR: true.
	changedSource := grammar source.
	copy := grammar copy.
	self assert: copy isModified.
	self assert: copy rules first source == token source.
	self assert: copy rules first ast == token ast.
	self assert: copy source equals: changedSource.
	self assert: copy parserClassName equals: grammar parserClassName.
	self assert: copy scannerClassName equals: grammar scannerClassName.
	self assert: copy package equals: grammar package.
	self assert: copy announcer ~~ grammar announcer.
	self assert: copy isGLR.
	self assert: copy rules second isDeleted.
	self assert: copy rules last originalAST isNil.
	grammar rules
		with: copy rules
		do: [ :original :copied | 
			self assert: original ~~ copied.
			self assert: original grammar == grammar.
			self assert: copied grammar == copy.
			self assert: original announcer ~~ copied announcer.
			self assert: copied isModified equals: original isModified ].
	originalChanges := OrderedCollection new.
	copiedChanges := OrderedCollection new.
	grammar
		when: GtSmaCCGrammarItemChanged
		do: [ :change | originalChanges add: change ]
		for: self.
	copy
		when: GtSmaCCGrammarItemChanged
		do: [ :change | copiedChanges add: change ]
		for: self.
	token source: '<number> : \d;'.
	self assert: originalChanges size equals: 1.
	self assert: copiedChanges isEmpty.
	self assert: copy source equals: changedSource.
	(copy ruleNamed: 'Number') source: 'Number : <number>+;'.
	self assert: added source equals: 'Number : <number>;'.
	self assert: originalChanges size equals: 1.
	self assert: copiedChanges size equals: 1.
	grammar unsubscribe: self.
	copy unsubscribe: self.
	^ copy
]

{ #category : #examples }
GtLSmaCCToolCallsSummarizerExamples >> mixedParserActivity [
	<gtExample>
	| model create update definition compile passed failed saved missing malformed unrelated group registry summarizer activities |
	model := GtLSmaCCModel new.
	create := self
			createIn: model
			definition: '<number> : \d+;' , String cr , 'Expression : <number>;'.
	update := self
			updateIn: model
			from: 'Expression : <number>;'
			to: 'Expression : <number>+;'.
	definition := self
			run: (GtLSmaCCToolForDefinition new model: model)
			with: {'parserDefinition'
						-> {'parserClass' -> 'GtLSmaCCSummaryExampleParser'} asDictionary}
					asDictionary.
	compile := GtLFunctionToolCall new
			name: 'compileSmaCCParserDefinition';
			rawArguments: '{"compileParser":{"parserClass":"GtLSmaCCSummaryExampleParser"}}';
			result: (GtLWrappedObjectModel new
					model: (GtLSmaCCParserReference new parserClass: 'GtLSmaCCSummaryExampleParser'));
			yourself.
	passed := GtLSmaCCToolForParserTestExamples new testJSParser
			name: 'testSmaCCParser';
			yourself.
	failed := GtLSmaCCToolForParserTestExamples new failJSParser
			name: 'testSmaCCParser';
			yourself.
	saved := GtLFunctionToolCall new
			function: {'name' -> 'testSmaCCParser'.
					'arguments' -> '{"testParse":{"parserClass":"JSParser","example":"1"}}'}
					asDictionary;
			yourself.
	missing := GtLFunctionToolCall new
			name: 'testSmaCCParser';
			rawArguments: Dictionary new;
			yourself.
	malformed := GtLFunctionToolCall new
			name: 'testSmaCCParser';
			rawArguments: '{broken';
			yourself.
	unrelated := GtLFunctionToolCall new
			name: 'lookupClass';
			yourself.
	group := GtLMessagesGroup new.
	{create.
		passed.
		update.
		definition.
		compile.
		unrelated.
		missing.
		malformed.
		failed.
		saved}
		do: [ :call | 
			| message |
			message := GtLToolMessage new
					toolCall: call;
					yourself.
			call result ifNotNil: [ :result | message output: result ].
			group add: message ].
	registry := GtLToolCallSummarizersRegistry new.
	registry addDefaultSpecifications.
	summarizer := (registry relevantSummarizersForMessages: group)
			detect: [ :each | each class = GtLSmaCCToolCallsSummarizer ].
	activities := summarizer parserActivities.
	self
		assert: (activities collect: #parserClass) asArray
		equals: #('GtLSmaCCSummaryExampleParser' 'JSParser').
	self
		assert: activities first items asArray
		equals: {create.
				update.
				definition.
				compile}.
	self
		assert: activities second items asArray
		equals: {passed.
				failed.
				saved}.
	self assert: (activities second outcomeFor: passed) equals: 'Succeeded'.
	self assert: (activities second outcomeFor: failed) equals: 'Failed'.
	self assert: (activities second outcomeFor: saved) equals: 'Result unavailable'.
	^ summarizer
]

{ #category : #examples }
GtLSmaCCToolCallsSummarizerExamples >> replacementWithStableHistory [
	<gtExample>
	| model first second update nextUpdate initialSource replacementSource firstEdit |
	model := GtLSmaCCModel new.
	initialSource := '<number> : \d+;' , String cr , 'Expression : <number>;'.
	replacementSource := '<number> : \d+;' , String cr , 'Expression : <number>+;'.
	firstEdit := 'Expression : <number>*;'.
	first := (self createIn: model definition: initialSource) result targetObject.
	self assert: first previousGrammar isNil.
	second := (self createIn: model definition: replacementSource) result
			targetObject.
	self assert: second previousGrammar source equals: initialSource.
	update := (self
			updateIn: model
			from: 'Expression : <number>+;'
			to: firstEdit) result targetObject.
	nextUpdate := (self
			updateIn: model
			from: firstEdit
			to: 'Expression : <number>;') result targetObject.
	self assert: first createGrammar source equals: initialSource.
	self assert: second createGrammar source equals: replacementSource.
	self assert: update oldGrammar source equals: replacementSource.
	self assert: update newGrammar source equals: nextUpdate oldGrammar source.
	self assert: (update newGrammar source includesSubstring: firstEdit).
	self assert: nextUpdate newGrammar source equals: initialSource.
	^ second
]

{ #category : #private }
GtLSmaCCToolCallsSummarizerExamples >> run: aTool with: arguments [
	| call |
	call := self executeTool: aTool withArguments: arguments.
	^ call
		name: aTool name;
		yourself
]

{ #category : #examples }
GtLSmaCCToolCallsSummarizerExamples >> unrelatedCalls [
	<gtExample>
	| group summarizer |
	group := GtLMessagesGroup new.
	group
		add: (GtLToolMessage new
				toolCall: (GtLFunctionToolCall new name: 'lookupClass');
				yourself).
	summarizer := GtLSmaCCToolCallsSummarizer forMessages: group.
	self assert: summarizer isRelevant not.
	^ summarizer
]

{ #category : #private }
GtLSmaCCToolCallsSummarizerExamples >> updateIn: aModel from: oldSource to: newSource [
	^ self
		run: (GtLSmaCCToolForParserUpdates new model: aModel)
		with: {'parserUpdate'
					-> {'parserClass' -> 'GtLSmaCCSummaryExampleParser'.
							'edits'
								-> {{'type' -> 'modify'.
											'oldSource' -> oldSource.
											'newSource' -> newSource} asDictionary}} asDictionary} asDictionary
]
