"
I am the filter of a tool as it was read from the filter argument of an agent: my operator and my conditions, each a {{gtClass:GtLAgentFilterCondition}} with the filter it made. A {{gtClass:GtLAgentFilterSpecification}}, what Magritte reads from JSON, makes me ({{gtMethod:GtLAgentFilterSpecification>>#filterIfProblem:}}); I do not change after that, so a stored iterator echoes and matches with me on every page as on the first.

I keep both what the agent asked for, in its terms (#echoString, #jsonObject), and the GtSearchFilter that does it ({{gtMethod:GtLAgentFilter>>#searchFilter}}): my conditions joined by & or |, so that it composes with other GtSearchFilters. My class side names the descriptors of the condition types of my tool ({{gtMethod:GtLAgentFilter class>>#searchFilterDescriptors}}).
"
Class {
	#name : #GtLAgentFilter,
	#superclass : #GtLResultFilter,
	#instVars : [
		'operator',
		'conditions'
	],
	#category : #'Gt4LlmCore-Filters'
}

{ #category : #testing }
GtLAgentFilter class >> isAbstract [
	^ self == GtLAgentFilter
]

{ #category : #'instance creation' }
GtLAgentFilter class >> operator: aString conditions: aCollection [
	"A filter of conditions read, each a GtLAgentFilterCondition, as a GtLAgentFilterSpecification makes it"

	^ self new
		operator: aString;
		conditions: aCollection asArray;
		yourself
]

{ #category : #accessing }
GtLAgentFilter class >> searchFilterDescriptors [
	"The descriptors of the condition types that my conditions can have, a GtLSearchFilterDescriptors"

	^ self subclassResponsibility
]

{ #category : #searching }
GtLAgentFilter >> appliedSearchFilter [
	"The GtSearchFilter that the tool applies: my search filter, and what my tool adds to it"

	^ self searchFilter
]

{ #category : #accessing }
GtLAgentFilter >> conditions [
	"My conditions as read, each a GtLAgentFilterCondition with its GtSearchFilter"

	^ conditions ifNil: [ #() ]
]

{ #category : #private }
GtLAgentFilter >> conditions: aCollection [
	conditions := aCollection
]

{ #category : #printing }
GtLAgentFilter >> echoString [
	"My conditions in words, joined by my operator, such as objectClassIs(className: ""Array"", includeSubclasses: false) AND reasonKindIs(kind: ""evaluation""); none without conditions"

	self hasConditions ifFalse: [ ^ 'none' ].
	^ ' ' , self operatorName asUppercase , ' '
		join: (self conditions collect: [ :each | each displayString ])
]

{ #category : #views }
GtLAgentFilter >> gtConditionsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Conditions';
		priority: 1;
		items: [ self conditions asArray ];
		column: 'Condition' text: [ :each | each displayString ]
]

{ #category : #views }
GtLAgentFilter >> gtSearchFilterFor: aView [
	<gtView>
	self appliedSearchFilter ifNil: [ ^ aView empty ].
	^ aView textEditor
		title: 'Search filter';
		priority: 2;
		text: [ String
				streamContents: [ :aStream | self appliedSearchFilter storeCreationCodeOn: aStream ] ]
]

{ #category : #testing }
GtLAgentFilter >> hasConditions [
	^ self conditions notEmpty
]

{ #category : #printing }
GtLAgentFilter >> jsonObject [
	"Me as normalized JSON: the operator and every condition with all its parameters, defaults included; nil without conditions"

	self hasConditions ifFalse: [ ^ nil ].
	^ OrderedDictionary new
		at: 'operator' put: self operatorName;
		at: 'conditions'
			put: (self conditions asArray collect: [ :each | each jsonObject ]);
		yourself
]

{ #category : #accessing }
GtLAgentFilter >> operator [
	^ operator
]

{ #category : #private }
GtLAgentFilter >> operator: aString [
	operator := aString
]

{ #category : #accessing }
GtLAgentFilter >> operatorName [
	"and, also when no operator was given"

	^ operator ifNil: [ 'and' ]
]

{ #category : #searching }
GtLAgentFilter >> searchFilter [
	"The GtSearchFilter of my conditions, joined by my operator with & or |; nil without conditions"

	| someFilters |
	self hasConditions ifFalse: [ ^ nil ].
	someFilters := self conditions collect: [ :each | each searchFilter ].
	^ someFilters allButFirst
		inject: someFilters first
		into: [ :aFilter :each | self operatorName = 'or' ifTrue: [ aFilter | each ] ifFalse: [ aFilter & each ] ]
]
