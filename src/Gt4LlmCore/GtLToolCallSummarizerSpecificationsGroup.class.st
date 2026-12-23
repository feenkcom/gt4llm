"
Group of tool call summarizer specifications.
"
Class {
	#name : #GtLToolCallSummarizerSpecificationsGroup,
	#superclass : #GtBasicGroup,
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #enumerating }
GtLToolCallSummarizerSpecificationsGroup >> buildForConversation: aSummarizedConversation [
	^ GtLToolCallsSummarizerGroup
		withAll: ((self selectApplicableToConversation: aSummarizedConversation)
				collect: [ :aSpecification | aSpecification buildForConversation: aSummarizedConversation ])
]

{ #category : #enumerating }
GtLToolCallSummarizerSpecificationsGroup >> buildForMessages: aMessagesGroup [
	^ GtLToolCallsSummarizerGroup
		withAll: ((self selectApplicableToMessages: aMessagesGroup)
				collect: [ :aSpecification | aSpecification buildForMessages: aMessagesGroup ])
]

{ #category : #enumerating }
GtLToolCallSummarizerSpecificationsGroup >> buildForToolCalls: aToolCallGroup [
	^ GtLToolCallsSummarizerGroup
		withAll: ((self selectApplicableToToolCalls: aToolCallGroup)
				collect: [ :aSpecification | aSpecification buildForToolCalls: aToolCallGroup ])
]

{ #category : #'gt-views' }
GtLToolCallSummarizerSpecificationsGroup >> gtItemsFor: aView [
	<gtView>
	
	^ aView columnedList
		title: 'Items';
		priority: 5;
		items: [ self items ];
		column: 'Id' text: [ :each | each id ];
		column: 'Summarizer' text: [ :each | each summarizerClassName ];
		column: 'Active' text: [ :each | each isActive asString ]
]

{ #category : #enumerating }
GtLToolCallSummarizerSpecificationsGroup >> selectApplicableToConversation: aSummarizedConversation [
	^ self
		select: [ :each | each isApplicableToConversation: aSummarizedConversation ]
]

{ #category : #enumerating }
GtLToolCallSummarizerSpecificationsGroup >> selectApplicableToMessages: aMessagesGroup [
	^ self select: [ :each | each isApplicableToMessages: aMessagesGroup ]
]

{ #category : #enumerating }
GtLToolCallSummarizerSpecificationsGroup >> selectApplicableToToolCalls: aToolCallGroup [
	^ self select: [ :each | each isApplicableToToolCalls: aToolCallGroup ]
]
