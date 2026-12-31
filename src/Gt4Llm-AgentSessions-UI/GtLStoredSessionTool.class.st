"
I am the GT tool that shows a stored session as a chat ({{gtClass:GtLStoredSessionToolElement}}), titled with the session's title. A stored session with a conversation file opens with me first and its plain inspector views next ({{gtMethod:GtLFileStoredSession>>#gtDefaultInspectorTool}}).

My {{gtClass:GtLStoredSessionNavigation}} is optional: the sessions I can move through when I am expanded in the navigation (a maximized pane), those of the stored session's store ({{gtMethod:GtLStoredSessionNavigation class>>#forSession:}}), when it has a folder.

{{gtExample:GtLStoredSessionToolExamples>>#storedSessionOpensOnTheSessionTool|codeExpanded=false|previewExpanded=true|previewHeight=450}}
"
Class {
	#name : #GtLStoredSessionTool,
	#superclass : #GtPhlowTool,
	#instVars : [
		'storedSession',
		'navigation'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Tool'
}

{ #category : #'instance creation' }
GtLStoredSessionTool class >> forStoredSession: aStoredSession [
	^ self new storedSession: aStoredSession
]

{ #category : #accessing }
GtLStoredSessionTool class >> icon [
	^ BrGlamorousVectorIcons chat
]

{ #category : #converting }
GtLStoredSessionTool >> asElementDo: aBlock [
	| anElement |
	anElement := GtLStoredSessionToolElement new
			navigation: self navigation;
			storedSession: storedSession;
			yourself.
	^ aBlock cull: anElement cull: self
]

{ #category : #accessing }
GtLStoredSessionTool >> icon [
	^ self class icon
]

{ #category : #accessing }
GtLStoredSessionTool >> name [
	^ 'Session'
]

{ #category : #accessing }
GtLStoredSessionTool >> navigation [
	"The sessions I move through when I am expanded: those of my session's store, or nil when it has none."

	^ navigation
		ifNil: [ navigation := GtLStoredSessionNavigation forSession: storedSession ]
]

{ #category : #accessing }
GtLStoredSessionTool >> object [
	^ storedSession
]

{ #category : #accessing }
GtLStoredSessionTool >> object: aStoredSession [
	self storedSession: aStoredSession
]

{ #category : #accessing }
GtLStoredSessionTool >> storedSession [
	^ storedSession
]

{ #category : #accessing }
GtLStoredSessionTool >> storedSession: aStoredSession [
	storedSession := aStoredSession
]

{ #category : #converting }
GtLStoredSessionTool >> tabLook [
	^ BrGlamorousTabSwitcherWithIconAptitude
]

{ #category : #accessing }
GtLStoredSessionTool >> title [
	^ storedSession titleOrId
]
