"
I am one ACP content block, kept as the protocol's dictionary: a part of a prompt the client sends or of a message the agent streams back. {{gtMethod:GtLACPContentBlock>>#type}} names its kind (text, image, audio, resource or resource_link); {{gtMethod:GtLACPContentBlock>>#text}} answers the text of a text block and [type] for the others. {{gtMethod:GtLACPContentBlock class>>#text:}} makes a text block.
"
Class {
	#name : #GtLACPContentBlock,
	#superclass : #GtLACPObject,
	#instVars : [
		'data'
	],
	#category : #'Gt4Llm-ACP-Core'
}

{ #category : #'instance creation' }
GtLACPContentBlock class >> text: aString [
 ^ self new data: { 'type' -> 'text'. 'text' -> aString } asDictionary; yourself
]

{ #category : #serialization }
GtLACPContentBlock >> asDictionary [
 ^ data
]

{ #category : #accessing }
GtLACPContentBlock >> data [
 ^ data
]

{ #category : #accessing }
GtLACPContentBlock >> data: anObject [
 data := anObject
]

{ #category : #views }
GtLACPContentBlock >> gtContentFor: aView [
 <gtView>
 ^ aView textEditor title: 'Content'; priority: 20; text: [ STONJSON toStringPretty: data ]; actionUpdateButtonTooltip: 'Refresh content'
]

{ #category : #accessing }
GtLACPContentBlock >> text [
 ^ data at: 'text' ifAbsent: [ '[', self type, ']' ]
]

{ #category : #accessing }
GtLACPContentBlock >> type [
 ^ data at: 'type'
]
