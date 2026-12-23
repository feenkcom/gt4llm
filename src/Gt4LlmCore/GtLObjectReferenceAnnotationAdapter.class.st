Class {
	#name : #GtLObjectReferenceAnnotationAdapter,
	#superclass : #LeObjectReferenceAnnotationAdapter,
	#instVars : [
		'storedObject'
	],
	#category : #'Gt4LlmCore-UI'
}

{ #category : #'context menu' }
GtLObjectReferenceAnnotationAdapter >> contextMenuModelForHostElement: aHostElement [
	^ GtLObjectReferenceAnnotationActionTarget
		menuItemsForObject: self
		hostElement: aHostElement
]

{ #category : #'context menu' }
GtLObjectReferenceAnnotationAdapter >> gtBrowseClassFor: anAction [
	<gtAction>
	storedObject ifNil: [ ^ anAction noAction ].
	^ anAction button
		id: #'gt-object--browse-class';
		label: 'Browse class';
		icon: BrGlamorousVectorIcons inspect;
		priority: 20;
		target: GtLObjectReferenceAnnotationActionTarget;
		menuItemGroup: BrMenuItemGroupConfiguration navigation;
		menuItemPreview: [ storedObject storedValue class name asString ];
		action: [ :aButton | aButton phlow spawnObject: storedObject storedValue class ]
]

{ #category : #'context menu' }
GtLObjectReferenceAnnotationAdapter >> gtBrowseObjectFor: anAction [
	<gtAction>
	storedObject ifNil: [ ^ anAction noAction ].
	^ anAction button
		id: #'gt-object--browse-object';
		label: 'Browse object';
		icon: BrGlamorousVectorIcons inspect;
		priority: 10;
		target: GtLObjectReferenceAnnotationActionTarget;
		menuItemGroup: BrMenuItemGroupConfiguration navigation;
		menuItemPreview: [ storedObject storedValue gtDisplayStringLimitedTo: 100 ];
		action: [ :aButton | aButton phlow spawnObject: storedObject storedValue ]
]

{ #category : #'context menu' }
GtLObjectReferenceAnnotationAdapter >> gtCopyAnnotationFor: anAction [
	<gtAction>
	^ anAction button
		id: #'gt-object--copy-annotation';
		label: 'Copy Lepiter annotation';
		icon: BrGlamorousVectorIcons clipboard;
		priority: 40;
		target: GtLObjectReferenceAnnotationActionTarget;
		menuItemGroup: BrMenuItemGroupConfiguration editing;
		menuItemPreview: [ '{{gtObject:...}}' ];
		action: [ :aButton | Clipboard clipboardText: self parent source ]
]

{ #category : #'context menu' }
GtLObjectReferenceAnnotationAdapter >> gtCopyNameFor: anAction [
	<gtAction>
	storedObject ifNil: [ ^ anAction noAction ].
	^ anAction button
		id: #'gt-object--copy-name';
		label: 'Copy name';
		icon: BrGlamorousVectorIcons clipboard;
		priority: 30;
		target: GtLObjectReferenceAnnotationActionTarget;
		menuItemGroup: BrMenuItemGroupConfiguration editing;
		menuItemPreview: [ storedObject storedValue gtDisplayStringLimitedTo: 100 ];
		action: [ :aButton | Clipboard clipboardText: storedObject storedValue gtDisplayString asString ]
]

{ #category : #'context menu' }
GtLObjectReferenceAnnotationAdapter >> gtCopyObjectIdFor: anAction [
	<gtAction>
	self objectIdString ifNil: [ ^ anAction noAction ].
	^ anAction button
		id: #'gt-object--copy-id';
		label: 'Copy object ID';
		icon: BrGlamorousVectorIcons clipboard;
		priority: 50;
		target: GtLObjectReferenceAnnotationActionTarget;
		menuItemGroup: BrMenuItemGroupConfiguration editing;
		menuItemPreview: [ self objectIdString ];
		action: [ :aButton | Clipboard clipboardText: self objectIdString ]
]

{ #category : #'context menu' }
GtLObjectReferenceAnnotationAdapter >> hasContextMenuModel [
	^ true
]

{ #category : #accessing }
GtLObjectReferenceAnnotationAdapter >> objectIdString [
	| uuid |
	storedObject ifNotNil: [ ^ storedObject idString36 ].
	uuid := annotation uuid.
	uuid ifNil: [ ^ nil ].
	^ (uuid includes: $-)
		ifTrue: [ (UUID fromString: uuid) asString36 ]
		ifFalse: [ uuid ]
]

{ #category : #accessing }
GtLObjectReferenceAnnotationAdapter >> storedObject [
	^ storedObject
]

{ #category : #accessing }
GtLObjectReferenceAnnotationAdapter >> storedObject: anObject [
	storedObject := anObject
]
