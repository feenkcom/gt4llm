Extension { #name : #GtLConversationOverview }

{ #category : #'*Gt4Llm-ACP' }
GtLConversationOverview class >> acpConversationSource [
	<gtConversationOverviewSource>
	^ GtLACPConversationOverviewSource new
		registry: GtLACPSessionRegistry current;
		yourself
]
