"
I announce that a session was added to a {{gtClass:GtLACPSessionRegistry}}.
"
Class {
	#name : #GtLACPSessionRegistered,
	#superclass : #GtLACPSessionRegistryAnnouncement,
	#instVars : [
		'session'
	],
	#category : #'Gt4Llm-ACP-Announcements'
}

{ #category : #testing }
GtLACPSessionRegistered >> isSessionRegistration [
	^ true
]

{ #category : #accessing }
GtLACPSessionRegistered >> session [
	^ session
]

{ #category : #accessing }
GtLACPSessionRegistered >> session: aSession [
	session := aSession
]
