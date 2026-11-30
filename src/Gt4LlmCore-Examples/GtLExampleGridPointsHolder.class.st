"
I am an examples-only Magritte object with one {{gtClass:GtLExampleGridPoint}} (origin, optional) and a list of them (corners, required), described with the string-encoded value descriptions. See {{gtClass:GtLStringEncodedValueExamples}}.
"
Class {
	#name : #GtLExampleGridPointsHolder,
	#superclass : #Object,
	#instVars : [
		'origin',
		'corners'
	],
	#category : #'Gt4LlmCore-Examples-Magritte'
}

{ #category : #accessing }
GtLExampleGridPointsHolder >> corners [
	^ corners
]

{ #category : #accessing }
GtLExampleGridPointsHolder >> corners: aCollection [
	corners := aCollection
]

{ #category : #magritte }
GtLExampleGridPointsHolder >> cornersDescription [
	<magritteDescription>
	^ GtLStringEncodedValuesDescription new
		valueClass: GtLExampleGridPoint;
		accessor: #corners;
		priority: 2;
		comment: 'The corners of the grid.';
		beRequired
]

{ #category : #accessing }
GtLExampleGridPointsHolder >> origin [
	^ origin
]

{ #category : #accessing }
GtLExampleGridPointsHolder >> origin: aGridPoint [
	origin := aGridPoint
]

{ #category : #magritte }
GtLExampleGridPointsHolder >> originDescription [
	<magritteDescription>
	^ GtLStringEncodedValueDescription new
		valueClass: GtLExampleGridPoint;
		accessor: #origin;
		priority: 1;
		comment: 'Where the grid starts, or null.'
]
