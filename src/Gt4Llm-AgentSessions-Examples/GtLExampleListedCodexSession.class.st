"
I am a Codex stored session with one action of my own for the lists of sessions.

{{gtMethod:GtLExampleListedCodexSession>>#gtShowTitleFor:}} is a `<gtAction>` whose target is {{gtClass:GtLStoredSessionsListTarget}}, as a consumer writes one: it shows in the context menu of my row only when I have a title. My store is a {{gtClass:GtLExampleListedCodexStore}}.
"
Class {
	#name : #GtLExampleListedCodexSession,
	#superclass : #GtLCodexStoredSession,
	#category : #'Gt4Llm-AgentSessions-Examples-Support'
}

{ #category : #accessing }
GtLExampleListedCodexSession class >> showTitleLabel [
	^ 'Show title'
]

{ #category : #actions }
GtLExampleListedCodexSession >> gtShowTitleFor: anAction [
	<gtAction>
	self title isEmptyOrNil ifTrue: [ ^ anAction noAction ].
	^ anAction button
		label: self class showTitleLabel;
		icon: BrGlamorousVectorIcons inspect;
		target: GtLStoredSessionsListTarget;
		action: [ :aButton | aButton phlow spawnObject: self title ]
]
