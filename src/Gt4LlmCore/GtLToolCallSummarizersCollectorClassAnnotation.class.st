"
I declare a {{gtClass:GtLToolCallSummarizersCollector}} (or another collector class) as a candidate for the default summarizers of the image.

The collector with the lowest priority value wins; on equal priorities, the one whose class name sorts first. A declaration without `priority:` has priority 0. Without any registered collector, {{gtClass:GtLToolCallSummarizersCollector}} is used.

Pharo evaluates a declaration for its class and for every subclass. I forbid the inherited ones ({{gtMethod:GtLToolCallSummarizersCollectorClassAnnotation>>#isInheritedDeclaration}}): a collector competes only through a declaration method of its own class side, a new one or an override of the inherited one, which can call super and change the priority. `disableAnnotation` keeps a declaration out of the registry.
"
Class {
	#name : #GtLToolCallSummarizersCollectorClassAnnotation,
	#superclass : #ClassAnnotation,
	#instVars : [
		'shouldDisableAnnotation'
	],
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #accessing }
GtLToolCallSummarizersCollectorClassAnnotation class >> collectorClassAmong: aCollectionOfAnnotations [
	"Equal priorities are a configuration mistake; the name order only keeps the choice stable"

	aCollectionOfAnnotations ifEmpty: [ ^ GtLToolCallSummarizersCollector ].
	^ (aCollectionOfAnnotations
		sorted: #priority ascending , [ :each | each annotatedClass name ] ascending)
		first annotatedClass
]

{ #category : #accessing }
GtLToolCallSummarizersCollectorClassAnnotation class >> currentCollectorClass [
	^ self collectorClassAmong: self registeredInstances
]

{ #category : #accessing }
GtLToolCallSummarizersCollectorClassAnnotation >> disableAnnotation [
	shouldDisableAnnotation := true
]

{ #category : #testing }
GtLToolCallSummarizersCollectorClassAnnotation >> isForbidden [
	<classAnnotationDependency>
	^ (shouldDisableAnnotation ifNil: [ false ])
		or: [ self isInheritedDeclaration ]
]

{ #category : #testing }
GtLToolCallSummarizersCollectorClassAnnotation >> isInheritedDeclaration [
	<classAnnotationDependency>
	^ (annotatedClass classSide includesSelector: declarationSelector) not
]

{ #category : #printing }
GtLToolCallSummarizersCollectorClassAnnotation >> printOn: aStream [
	super printOn: aStream.
	aStream nextPut: $(.
	annotatedClass printOn: aStream.
	aStream nextPutAll: '; '.
	declarationSelector printOn: aStream.
	aStream nextPutAll: '; priority '.
	priority printOn: aStream.
	aStream nextPut: $)
]
