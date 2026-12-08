"
I describe a JSON object whose keys I do not list, such as the outputSettings argument of getResultPage: its keys depend on the tool that made the iterator.

The JSON schema of the value is {""type"": ""object""} with my comment, without properties and without additionalProperties: false ({{gtMethod:GtMagriteJSONSchemaCreationVisitor>>#visitJsonObjectDescription:}}). The arguments mapper has no type for me, so it reads the value as a plain JSON object (a Dictionary); the data writer writes the value as it is ({{gtMethod:GtMagriteJSONDataCreationVisitor>>#visitJsonObjectDescription:}}). The tool checks the keys itself.

Visitors that do not know me treat me as an element description.
"
Class {
	#name : #GtLJsonObjectDescription,
	#superclass : #MAElementDescription,
	#category : #'Gt4LlmCore-Core'
}

{ #category : #visiting }
GtLJsonObjectDescription >> acceptMagritte: aVisitor [
	aVisitor visitJsonObjectDescription: self
]
