"
I show the tools API of {{gtClass:GtLMcpServer}} and when it announces {{gtClass:GtLMcpServerToolsChangedAnnouncement}}.
"
Class {
	#name : #GtLMcpServerToolsChangeExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #examples }
GtLMcpServerToolsChangeExamples >> serverWithAddedTools [
	"addTool: and addTools: announce once per call, also for several tools; adding no tools announces nothing"

	<gtExample>
	| server |
	server := GtLMcpServer new.
	self
		assert: (self
				toolsChangedAnnouncementsOf: server
				during: [ server addTool: (self toolNamed: 'One') ])
		equals: 1.
	self
		assert: (self
				toolsChangedAnnouncementsOf: server
				during: [ server
						addTools: {self toolNamed: 'Two'.
								self toolNamed: 'Three'} ])
		equals: 1.
	self
		assert: (self toolsChangedAnnouncementsOf: server during: [ server addTools: #() ])
		equals: 0.
	self assert: (self toolNamesOf: server) equals: #('One' 'Two' 'Three').
	^ server
]

{ #category : #examples }
GtLMcpServerToolsChangeExamples >> serverWithRemovedTools [
	"removeTool: and removeToolNamed: announce once; an unknown name signals NotFound and announces nothing"

	<gtExample>
	| server notFound |
	server := self serverWithAddedTools.
	self
		assert: (self
				toolsChangedAnnouncementsOf: server
				during: [ server removeTool: (server detectToolNamed: 'One') ])
		equals: 1.
	self
		assert: (self
				toolsChangedAnnouncementsOf: server
				during: [ self assert: (server removeToolNamed: 'Two') name equals: 'Two' ])
		equals: 1.
	self
		assert: (self
				toolsChangedAnnouncementsOf: server
				during: [ notFound := [ server removeToolNamed: 'Two'.
						false ] on: NotFound do: [ :anException | true ] ])
		equals: 0.
	self assert: notFound.
	self assert: (self toolNamesOf: server) equals: #('Three').
	^ server
]

{ #category : #examples }
GtLMcpServerToolsChangeExamples >> serverWithReplacedAndResetTools [
	"replaceToolsWith: serves new tools, given as a collection or a GtLTools group, with one announcement, so that a client never reloads an empty list in between; resetTools announces only when there were tools"

	<gtExample>
	| server |
	server := self serverWithAddedTools.
	self
		assert: (self
				toolsChangedAnnouncementsOf: server
				during: [ server
						replaceToolsWith: (GtLTools new
								addAll: {self toolNamed: 'Five'.
										self toolNamed: 'Six'};
								yourself) ])
		equals: 1.
	self assert: (self toolNamesOf: server) equals: #('Five' 'Six').
	self
		assert: (self
				toolsChangedAnnouncementsOf: server
				during: [ server replaceToolsWith: {self toolNamed: 'Five'} ])
		equals: 1.
	self assert: (self toolNamesOf: server) equals: #('Five').
	self
		assert: (self toolsChangedAnnouncementsOf: server during: [ server resetTools ])
		equals: 1.
	self assert: server tools isEmpty.
	self
		assert: (self toolsChangedAnnouncementsOf: server during: [ server resetTools ])
		equals: 0.
	^ server
]

{ #category : #examples }
GtLMcpServerToolsChangeExamples >> serverWithToolsAddedReplacingSameNames [
	"addTools: and addTool: never serve a name twice: a new tool replaces the served one of the same name, and of equal names in one list the last wins"

	<gtExample>
	| server oldTool newTool lastTool |
	server := self serverWithAddedTools.
	oldTool := server tools detect: [ :aTool | aTool name = 'Two' ].
	newTool := (self toolNamed: 'Two') description: 'Newer'.
	self
		assert: (self toolsChangedAnnouncementsOf: server during: [ server addTool: newTool ])
		equals: 1.
	self assert: (server tools anySatisfy: [ :aTool | aTool == oldTool ]) not.
	self
		assert: (server tools detect: [ :aTool | aTool name = 'Two' ])
		equals: newTool.
	lastTool := (self toolNamed: 'Four') description: 'Last'.
	self
		assert: (self
				toolsChangedAnnouncementsOf: server
				during: [ server
						addTools: {self toolNamed: 'Four'.
								self toolNamed: 'One'.
								lastTool} ])
		equals: 1.
	self
		assert: (server tools detect: [ :aTool | aTool name = 'Four' ])
		equals: lastTool.
	self
		assert: (self toolNamesOf: server) asSet size
		equals: (self toolNamesOf: server) size.
	self
		assert: (self toolNamesOf: server) asSet
		equals: #('One' 'Two' 'Three' 'Four') asSet.
	^ server
]

{ #category : #examples }
GtLMcpServerToolsChangeExamples >> serverWithToolsAddedUnlessServed [
	"addToolsUnlessServed: adds and answers only the tools whose name is not served yet, the first of each name; it announces once, and not when every tool is served"

	<gtExample>
	| server added |
	server := self serverWithAddedTools.
	self
		assert: (self
				toolsChangedAnnouncementsOf: server
				during: [ added := server
							addToolsUnlessServed: {self toolNamed: 'One'.
									self toolNamed: 'Four'.
									self toolNamed: 'Four'} ])
		equals: 1.
	self assert: (added collect: [ :aTool | aTool name ]) equals: #('Four').
	self
		assert: (self
				toolsChangedAnnouncementsOf: server
				during: [ added := server addToolsUnlessServed: {self toolNamed: 'One'} ])
		equals: 0.
	self assert: added isEmpty.
	self assert: (self toolNamesOf: server) equals: #('One' 'Two' 'Three' 'Four').
	^ server
]

{ #category : #utils }
GtLMcpServerToolsChangeExamples >> toolNamed: aString [
	^ GtLFunctionTool new
		name: aString;
		parameters: {};
		description: 'An example tool';
		block: [ :aFunctionCall | aString ]
]

{ #category : #utils }
GtLMcpServerToolsChangeExamples >> toolNamesOf: aServer [
	^ (aServer tools collect: [ :aTool | aTool name ]) asArray
]

{ #category : #utils }
GtLMcpServerToolsChangeExamples >> toolsChangedAnnouncementsOf: aServer during: aBlock [
	"The number of tools changed announcements of aServer while aBlock is evaluated"

	| announcements |
	announcements := OrderedCollection new.
	aServer
		when: GtLMcpServerToolsChangedAnnouncement
		send: #add:
		to: announcements.
	aBlock ensure: [ aServer unsubscribe: announcements ].
	self assert: (announcements allSatisfy: [ :each | each mcpServer == aServer ]).
	^ announcements size
]
