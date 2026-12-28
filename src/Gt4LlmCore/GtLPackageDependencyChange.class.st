"
I link a package dependency comparison to the tool call that caused it.
"
Class {
	#name : #GtLPackageDependencyChange,
	#superclass : #Object,
	#instVars : [
		'packageName',
		'comparison',
		'toolCall'
	],
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #accessing }
GtLPackageDependencyChange >> comparison [
	^ comparison
]

{ #category : #accessing }
GtLPackageDependencyChange >> comparison: aComparison [
	comparison := aComparison
]

{ #category : #accessing }
GtLPackageDependencyChange >> differences [
	^ comparison differences
]

{ #category : #views }
GtLPackageDependencyChange >> gtChangesFor: aView [
	<gtView>
	^ aView forward
		title: 'Changes';
		priority: 1;
		object: [ comparison ];
		view: #gtChangesFor:
]

{ #category : #views }
GtLPackageDependencyChange >> gtFlowFor: aView [
	<gtView>
	^ aView forward
		title: 'Flow';
		priority: 2;
		question: 'Which dependencies moved between status groups?';
		object: [ comparison ];
		view: #gtFlowFor:
]

{ #category : #accessing }
GtLPackageDependencyChange >> packageName [
	^ packageName
]

{ #category : #accessing }
GtLPackageDependencyChange >> packageName: aName [
	packageName := aName
]

{ #category : #printing }
GtLPackageDependencyChange >> printOn: aStream [
	aStream
		nextPutAll: packageName;
		nextPutAll: ' dependency changes (';
		print: self differences size;
		nextPut: $)
]

{ #category : #accessing }
GtLPackageDependencyChange >> toolCall [
	^ toolCall
]

{ #category : #accessing }
GtLPackageDependencyChange >> toolCall: aToolCall [
	toolCall := aToolCall
]
