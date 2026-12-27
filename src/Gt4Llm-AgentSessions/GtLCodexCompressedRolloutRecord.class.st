"
I am a compressed Codex rollout (`.jsonl.zst`), known only by the id at the end of its file name.

This package does not decompress rollouts, so I give my session its id and nothing else, and I always carry an issue (metadata not decoded): a session that has only a compressed rollout is listed, with its gap visible, rather than missing, though it has no file to read entries from.
"
Class {
	#name : #GtLCodexCompressedRolloutRecord,
	#superclass : #GtLCodexSessionRecord,
	#category : #'Gt4Llm-AgentSessions-Codex'
}

{ #category : #initialization }
GtLCodexCompressedRolloutRecord >> initialize [
	super initialize.
	format := #codexCompressedRollout
]

{ #category : #accessing }
GtLCodexCompressedRolloutRecord >> issues [
	^ {self
			newIssue: 'Compressed rollout: identity read from filename; metadata not decoded'}
]

{ #category : #metadata }
GtLCodexCompressedRolloutRecord >> metadataKeys [
	^ #('filenameSessionId')
]

{ #category : #accessing }
GtLCodexCompressedRolloutRecord >> selectionReason [
	^ 'Filename identity only; compressed metadata not decoded'
]

{ #category : #accessing }
GtLCodexCompressedRolloutRecord >> sessionId [
	^ metadata at: 'filenameSessionId'
]
