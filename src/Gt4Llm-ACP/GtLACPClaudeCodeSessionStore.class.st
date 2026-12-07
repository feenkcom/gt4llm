"
I read Claude Code project transcript metadata. The transcript filename identifies the session, while its recorded cwd identifies the project. I do not infer project paths by reversing the lossy encoded folder name.
"
Class {
	#name : #GtLACPClaudeCodeSessionStore,
	#superclass : #GtLACPExternalSessionStore,
	#category : #'Gt4Llm-ACP-Session discovery'
}

{ #category : #accessing }
GtLACPClaudeCodeSessionStore >> agentName [
 ^ 'Claude Code'
]

{ #category : #defaults }
GtLACPClaudeCodeSessionStore >> defaultDirectory [
 | configured |
 configured := OSEnvironment current at: 'CLAUDE_CONFIG_DIR' ifAbsent: [ nil ].
 ^ configured isEmptyOrNil
  ifTrue: [ (FileLocator home / '.claude') asFileReference ]
  ifFalse: [ configured asFileReference ]
]

{ #category : #accessing }
GtLACPClaudeCodeSessionStore >> issues [
	^ super issues , (sessions values flatCollect: #issues)
]

{ #category : #clients }
GtLACPClaudeCodeSessionStore >> newClient [
	^ GtLACPClaudeCodeClient new
]

{ #category : #reading }
GtLACPClaudeCodeSessionStore >> readSessions [
	self transcriptEntriesDo: [ :entry | self readTranscript: entry reference ]
]

{ #category : #private }
GtLACPClaudeCodeSessionStore >> readSessionsSince: cutoff [
	| entriesById |
	entriesById := Dictionary new.
	self
		transcriptEntriesDo: [ :entry | entriesById at: entry reference basenameWithoutExtension put: entry ].
	entriesById
		valuesDo: [ :entry | 
			(self entry: entry modifiedSince: cutoff)
				ifTrue: [ self readTranscript: entry reference ] ]
]

{ #category : #reading }
GtLACPClaudeCodeSessionStore >> readTranscript: aFile [
	(self sessionAt: aFile basenameWithoutExtension) file: aFile
]

{ #category : #private }
GtLACPClaudeCodeSessionStore >> storedSessionClass [
	^ GtLACPClaudeCodeStoredSession
]

{ #category : #private }
GtLACPClaudeCodeSessionStore >> transcriptEntriesDo: aBlock [
	| projects |
	projects := rootDirectory / 'projects'.
	projects isDirectory ifFalse: [ ^ self ].
	projects directories
		do: [ :project | 
			project entries
				do: [ :entry | 
					| name |
					name := entry reference basename.
					(entry isFile
						and: [ (name endsWith: '.jsonl')
								and: [ (name includesSubstring: '.orphaned-') not
										and: [ (name includesSubstring: '.superseded-') not ] ] ])
						ifTrue: [ aBlock value: entry ] ] ]
]
