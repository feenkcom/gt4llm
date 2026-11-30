Class {
	#name : #GtLMagritteToolSerializationExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples'
}

{ #category : #examples }
GtLMagritteToolSerializationExamples >> toolCallWithJsonDeserializationError [
	<gtExample>
	| tool call result domainObject |
	tool := GtLMagritteToolForMethodsSource new.
	call := GtLFunctionToolCall new.
	call rawArguments: '{
	"methods" : [
		"Collection class>>#unknownSelector42",
		"Collection class>>#withAll:"
	
}'.

	result := tool performToolCall: call.
	self assert: call tool == tool.

	self assert: (result isKindOf: GtLWrappedObjectModel).
	domainObject := result targetObject.
	self assert: domainObject isGtLlmErrorDomainObject.

	^ call
]
