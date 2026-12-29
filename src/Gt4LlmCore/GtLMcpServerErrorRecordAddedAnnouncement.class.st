"
I am announced by {{gtClass:GtLMcpServer}} (see {{gtMethod:GtLMcpServer>>#privateAddErrorRecord:}}) whenever a new {{gtClass:GtLMcpServerErrorRecord}} is added to its errors collection. I mirror {{gtClass:GtLMcpServerHistoryItemAddedAnnouncement}}.
"
Class {
	#name : #GtLMcpServerErrorRecordAddedAnnouncement,
	#superclass : #GtLMcpServerErrorsAnnouncement,
	#instVars : [
		'errorRecord'
	],
	#category : #'Gt4LlmCore-Announcements'
}

{ #category : #accessing }
GtLMcpServerErrorRecordAddedAnnouncement >> errorRecord [
	^ errorRecord
]

{ #category : #accessing }
GtLMcpServerErrorRecordAddedAnnouncement >> errorRecord: aGtLMcpServerErrorRecord [
	errorRecord := aGtLMcpServerErrorRecord
]
