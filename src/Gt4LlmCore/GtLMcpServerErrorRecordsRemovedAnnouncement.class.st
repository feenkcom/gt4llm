"
I am announced by {{gtClass:GtLMcpServer}} (see {{gtMethod:GtLMcpServer>>#clearErrors}}) when its error records are removed. I mirror {{gtClass:GtLMcpServerHistoryItemsRemovedAnnouncement}}.
"
Class {
	#name : #GtLMcpServerErrorRecordsRemovedAnnouncement,
	#superclass : #GtLMcpServerErrorsAnnouncement,
	#instVars : [
		'removedErrorRecords'
	],
	#category : #'Gt4LlmCore-Announcements'
}

{ #category : #accessing }
GtLMcpServerErrorRecordsRemovedAnnouncement >> removedErrorRecords [
	^ removedErrorRecords
]

{ #category : #accessing }
GtLMcpServerErrorRecordsRemovedAnnouncement >> removedErrorRecords: aCollection [
	removedErrorRecords := aCollection
]
