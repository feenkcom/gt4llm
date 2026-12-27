Class {
	#name : #ManifestGt4LlmAgentSessionsExamples,
	#superclass : #PackageManifest,
	#category : #'Gt4Llm-AgentSessions-Examples-Manifest'
}

{ #category : #private }
ManifestGt4LlmAgentSessionsExamples class >> classesWithExamples [
	"The classes of my package that hold examples, by name"

	^ ((self package definedClasses
		select: [ :aClass | aClass gtExamples notEmpty ])
		asSortedCollection: [ :a :b | a name < b name ]) asArray
]

{ #category : #private }
ManifestGt4LlmAgentSessionsExamples class >> firstSentenceOfCommentOf: aClass [
	"The first sentence of aClass's comment, each annotation shown as the name it links to"

	| aLine anEnd |
	aLine := aClass comment lines
			detect: [ :each | each trimBoth notEmpty ]
			ifNone: [ ^ '' ].
	aLine := aLine
			copyWithRegex: '\{\{gt[A-Za-z]+\:[^}]*\}\}'
			matchesTranslatedUsing: [ :anAnnotation | 
				((anAnnotation copyFrom: 3 to: anAnnotation size - 2) copyAfter: $:)
					copyUpTo: $| ].
	anEnd := aLine indexOfSubCollection: '. '.
	^ anEnd = 0 ifTrue: [ aLine trimBoth ] ifFalse: [ aLine first: anEnd ]
]

{ #category : #'gt - views' }
ManifestGt4LlmAgentSessionsExamples class >> gtExampleClassesFor: aView [
	<gtView>
	<gtClassView>
	^ aView columnedList
		title: 'Example classes';
		priority: 5;
		question: 'Which classes of this package hold examples, how many does each hold, and what does each test, by the first sentence of its comment?';
		items: [ self classesWithExamples ];
		column: 'Class'
			text: [ :aClass | aClass name ]
			width: 280;
		column: 'Examples'
			text: [ :aClass | aClass gtExamples size printString ]
			width: 70;
		column: 'Purpose' text: [ :aClass | self firstSentenceOfCommentOf: aClass ]
]
