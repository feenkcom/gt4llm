Extension { #name : #GtHomeMultiCardGetStartedSection }

{ #category : #'*Gt4LlmCore' }
GtHomeMultiCardGetStartedSection >> gtLlmCard [
	<gtSectionCard>
	<gtExample>
	<noTest>
	^ self
		conversationOverviewCardFor: [ GtLConversationOverview forChatRegistry: GtL registry ]
]
