"
I am a session registry for examples whose stored-session stores are the ones given to {{gtMethod:GtLACPStoredSessionSearchRegistryForExamples>>#stores:}}, keyed by store class, never the user's own.
"
Class {
	#name : #GtLACPStoredSessionSearchRegistryForExamples,
	#superclass : #GtLACPSessionRegistry,
	#instVars : [
		'stores'
	],
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #building }
GtLACPStoredSessionSearchRegistryForExamples >> newStoredSessionStoreOfClass: aStoreClass [
	^ stores at: aStoreClass
]

{ #category : #accessing }
GtLACPStoredSessionSearchRegistryForExamples >> stores: aDictionary [
	stores := aDictionary
]
