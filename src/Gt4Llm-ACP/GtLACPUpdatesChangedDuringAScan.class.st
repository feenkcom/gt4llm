"
I am the updates of a session for examples: I run a block on my next {{gtMethod:GtLACPUpdatesChangedDuringAScan>>#at:}}, so that an example can add an update while the session looks at me.
"
Class {
	#name : #GtLACPUpdatesChangedDuringAScan,
	#superclass : #OrderedCollection,
	#instVars : [
		'onNextAt'
	],
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #accessing }
GtLACPUpdatesChangedDuringAScan >> at: anIndex [
	onNextAt
		ifNotNil: [ :aBlock | 
			onNextAt := nil.
			aBlock value ].
	^ super at: anIndex
]

{ #category : #accessing }
GtLACPUpdatesChangedDuringAScan >> onNextAt: aBlock [
	onNextAt := aBlock
]
