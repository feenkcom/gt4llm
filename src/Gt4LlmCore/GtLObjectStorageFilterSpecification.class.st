"
I am the filter argument of listObjectStorage as the agent wrote it. I make a {{gtClass:GtLObjectStorageAgentFilter}} with the includeIterators argument of the tool ({{gtMethod:GtLObjectStorageFilterSpecification>>#filterIncludingIterators:ifProblem:}}); without it, a condition that selects the iterators is an error, as it can never match.
"
Class {
	#name : #GtLObjectStorageFilterSpecification,
	#superclass : #GtLAgentFilterSpecification,
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #accessing }
GtLObjectStorageFilterSpecification class >> conditionSpecificationClass [
	^ GtLObjectStorageConditionSpecification
]

{ #category : #accessing }
GtLObjectStorageFilterSpecification class >> filterClass [
	^ GtLObjectStorageAgentFilter
]

{ #category : #magritte }
GtLObjectStorageFilterSpecification >> descriptionContainer [
	^ super descriptionContainer
		comment: 'Which stored objects to list: {"operator": "and" | "or", "conditions": [conditions]}. Unknown keys are refused.';
		yourself
]

{ #category : #reading }
GtLObjectStorageFilterSpecification >> filterIfProblem: aBlock [
	^ self filterIncludingIterators: false ifProblem: aBlock
]

{ #category : #reading }
GtLObjectStorageFilterSpecification >> filterIncludingIterators: includeIterators ifProblem: aBlock [
	"A new filter as I describe it, that also lists the iterators of paged results when includeIterators is true: the includeIterators argument of the tool; or the value of aBlock with the first error message. Without it, a condition that selects the iterators is an error: it can never match. A negated one selects none"

	| someConditions |
	someConditions := self
			conditionsIfProblem: [ :aMessage | ^ aBlock value: aMessage ].
	includeIterators
		ifFalse: [ someConditions
				withIndexDo: [ :each :anIndex | 
					each searchFilter = GtLSearchStoredObjectReasonKindFilter iterators
						ifTrue: [ ^ aBlock
								value: (each descriptor labelAt: (self pathOfConditionAt: anIndex))
										, ': the iterators are left out unless includeIterators is true; give includeIterators: true to list them.' ] ] ].
	^ self class filterClass
		operator: operator
		conditions: someConditions
		includeIterators: includeIterators
]
