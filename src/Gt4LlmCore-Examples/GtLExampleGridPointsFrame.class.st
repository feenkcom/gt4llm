"
I am an examples-only Magritte object with a to-one relation (holder) and two plain lists (holders, otherHolders) of {{gtClass:GtLExampleGridPointsHolder}}: the nested readers of tool arguments put the relation name, and the 0-based index, in front of the locations of an invalid grid point. See {{gtClass:GtLStringEncodedValueExamples}}.
"
Class {
	#name : #GtLExampleGridPointsFrame,
	#superclass : #Object,
	#instVars : [
		'holder',
		'holders',
		'otherHolders'
	],
	#category : #'Gt4LlmCore-Examples-Magritte'
}

{ #category : #accessing }
GtLExampleGridPointsFrame >> holder [
	^ holder
]

{ #category : #accessing }
GtLExampleGridPointsFrame >> holder: aGridPointsHolder [
	holder := aGridPointsHolder
]

{ #category : #magritte }
GtLExampleGridPointsFrame >> holderDescription [
	<magritteDescription>
	^ MAToOneRelationDescription new
		accessor: #holder;
		classes: {GtLExampleGridPointsHolder};
		comment: 'One holder.';
		beOptional
]

{ #category : #accessing }
GtLExampleGridPointsFrame >> holders [
	^ holders
]

{ #category : #accessing }
GtLExampleGridPointsFrame >> holders: aCollection [
	holders := aCollection
]

{ #category : #magritte }
GtLExampleGridPointsFrame >> holdersDescription [
	<magritteDescription>
	^ MAToManyRelationDescription new
		accessor: #holders;
		classes: {GtLExampleGridPointsHolder};
		comment: 'A list of holders.';
		beOptional
]

{ #category : #accessing }
GtLExampleGridPointsFrame >> otherHolders [
	^ otherHolders
]

{ #category : #accessing }
GtLExampleGridPointsFrame >> otherHolders: aCollection [
	otherHolders := aCollection
]

{ #category : #magritte }
GtLExampleGridPointsFrame >> otherHoldersDescription [
	"A second list of the same class, so that each list reports its own name in the locations of an error"

	<magritteDescription>
	^ MAToManyRelationDescription new
		accessor: #otherHolders;
		classes: {GtLExampleGridPointsHolder};
		comment: 'Another list of holders.';
		beOptional
]
