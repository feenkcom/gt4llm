"
I am a condition of the filter of listObjectStorage as read from JSON.
"
Class {
	#name : #GtLObjectStorageConditionSpecification,
	#superclass : #GtLAgentFilterConditionSpecification,
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #accessing }
GtLObjectStorageConditionSpecification class >> searchFilterDescriptors [
	^ GtLObjectStorageAgentFilter searchFilterDescriptors
]
