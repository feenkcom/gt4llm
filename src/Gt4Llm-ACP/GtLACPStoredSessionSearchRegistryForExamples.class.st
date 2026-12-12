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
