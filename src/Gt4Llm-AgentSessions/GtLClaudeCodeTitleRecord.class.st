"
I am a title candidate of a Claude Code session.

I am a line of its transcript, or its `custom-title.json` (its line reads `sidecar` in the view, though it is not a sub-agent's sidecar), with a custom title, an AI title, a summary or a slug. I explain the session's title in its Title evidence view: {{gtMethod:GtLClaudeCodeTitleRecord>>#titleStep}} is the step of the session's title rule ({{gtClass:GtLClaudeCodeTitleRule}}) that reads me, {{gtMethod:GtLClaudeCodeTitleRecord>>#priority}} my rank under that rule (0 when no step reads me), and {{gtMethod:GtLClaudeCodeTitleRecord>>#selectionReason}} says why I was taken or not.

I only show the evidence: the rule works out the title from the file, not from me.
"
Class {
	#name : #GtLClaudeCodeTitleRecord,
	#superclass : #GtLClaudeCodeMetadataRecord,
	#category : #'Gt4Llm-AgentSessions-Claude Code'
}

{ #category : #views }
GtLClaudeCodeTitleRecord >> gtSelectionFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Selection';
		priority: -10;
		question: 'Is this title candidate the session''s title and, if not, why not; which field, rule step, file and line does it have?';
		items: [ {'Title' -> self title.
				'Field' -> self titleField.
				'Rule step' -> (self titleStep ifNil: [ '' ]).
				'Decision' -> self selectionReason.
				'File' -> file.
				'Line' -> lineNumber} ];
		column: 'Property' text: [ :aRow | aRow key ];
		column: 'Value' text: [ :aRow | aRow value asString ];
		send: [ :aRow | aRow value ]
]

{ #category : #accessing }
GtLClaudeCodeTitleRecord >> isTitleRecord [
	^ true
]

{ #category : #accessing }
GtLClaudeCodeTitleRecord >> isUsable [
	^ self belongsToSession
		and: [ self title isString and: [ self title trimBoth notEmpty ] ]
]

{ #category : #accessing }
GtLClaudeCodeTitleRecord >> priority [
	"My rank under the title rule of my session (GtLClaudeCodeTitleRule>>#rankOf:), higher first; 0 when the rule does not read me or I have no session."

	^ session
		ifNil: [ 0 ]
		ifNotNil: [ :aSession | aSession titleRule rankOf: self ]
]

{ #category : #accessing }
GtLClaudeCodeTitleRecord >> reasonTheRuleCannotTakeMe [
	"Why the title rule cannot take me, whatever the other records are, or nil when it can."

	self belongsToSession ifFalse: [ ^ 'Different session' ].
	self isUsable ifFalse: [ ^ 'Missing or invalid text' ].
	self priority = 0 ifTrue: [ ^ 'Not read by the title rule' ].
	^ nil
]

{ #category : #accessing }
GtLClaudeCodeTitleRecord >> selectionReason [
	"Why the title rule of my session takes me or not."

	^ self reasonTheRuleCannotTakeMe
		ifNil: [ self selectionReasonBeside: session selectedTitleRecord ]
]

{ #category : #accessing }
GtLClaudeCodeTitleRecord >> selectionReasonBeside: aSelectedRecord [
	"Why the title rule takes me or not, aSelectedRecord being the record it takes (or nil): a view of many records finds that record once for all of them."

	self reasonTheRuleCannotTakeMe ifNotNil: [ :aReason | ^ aReason ].
	(self sameLocationAs: aSelectedRecord) ifTrue: [ ^ 'Selected' ].
	self priority < aSelectedRecord priority
		ifTrue: [ ^ 'An earlier rule step gives the title' ].
	^ 'Superseded by later record'
]

{ #category : #accessing }
GtLClaudeCodeTitleRecord >> title [
	^ rawData at: self titleField
]

{ #category : #accessing }
GtLClaudeCodeTitleRecord >> titleField [
	^ self class titleFields detect: [ :key | rawData includesKey: key ]
]

{ #category : #accessing }
GtLClaudeCodeTitleRecord >> titleStep [
	"The step of my session's title rule that reads me, or nil."

	^ session ifNotNil: [ :aSession | aSession titleRule stepOf: self ]
]
