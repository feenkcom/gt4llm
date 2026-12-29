"
I am the client for Codex through its ACP adapter codex-acp, launched as {{gtClass:GtLACPCodexClientConfiguration}} says. An advertised command whose name starts with $ is a Codex skill, so I make it a {{gtClass:GtLACPSkill}}; the other commands are {{gtClass:GtLACPCommand}} objects, as for every client.
"
Class {
	#name : #GtLACPCodexClient,
	#superclass : #GtLACPClient,
	#category : #'Gt4Llm-ACP-Core'
}

{ #category : #commands }
GtLACPCodexClient >> commandClassFor: aDictionary [
	(aDictionary at: 'name') first = $$ ifTrue: [ ^ GtLACPSkill ].
	^ super commandClassFor: aDictionary
]

{ #category : #accessing }
GtLACPCodexClient >> defaultConfiguration [
 ^ GtLACPCodexClientConfiguration new
]

{ #category : #accessing }
GtLACPCodexClient >> displayName [
 ^ 'Codex'
]
