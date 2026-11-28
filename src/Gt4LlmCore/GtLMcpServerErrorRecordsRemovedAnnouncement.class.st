"
I am announced by GtLMcpServer (see #clearErrors) when its error records are removed. I mirror GtLMcpServerHistoryItemsRemovedAnnouncement.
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
