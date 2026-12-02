Class {
	#name : #GtLClassDataExtractorExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #private }
GtLClassDataExtractorExamples >> changeExtractorFor: aClass [
	| extractor |
	extractor := GtLClassChangeDataExtractor new
			request: (GtLClassChangeRequest new
					targetClassName: aClass name;
					yourself);
			yourself.
	extractor extractAllIfError: [ :anError | self error: anError errorMessage ].
	^ extractor
]

{ #category : #examples }
GtLClassDataExtractorExamples >> changeKeepsWhatIsOmitted [
	"A change request with only its target keeps the superclass, the slots, as copies, the traits, even with an alias, the package and the tag. The classes are only read, not changed"

	<gtExample>
	| slotsExtractor traitsExtractor |
	slotsExtractor := self changeExtractorFor: GtLClassModificationResult.
	self assert: slotsExtractor superclass equals: GtLClassChangeResult.
	self
		assert: (slotsExtractor instanceSlots collect: [ :each | each name ])
		equals: #(#originalClass #updatedClass).
	self
		assert: (slotsExtractor instanceSlots
				noneSatisfy: [ :each | GtLClassModificationResult localSlots identityIncludes: each ]).
	self assert: slotsExtractor packageName equals: 'Gt4LlmCore'.
	self assert: slotsExtractor packageTagName equals: #'Magritte Objects'.
	traitsExtractor := self changeExtractorFor: GtLExampleTraitUser.
	self
		assert: traitsExtractor traitComposition traitCompositionExpression
		equals: GtLExampleTraitUser traitComposition traitCompositionExpression.
	self assert: traitsExtractor packageTagName equals: #Support.
	^ traitsExtractor
]

{ #category : #examples }
GtLClassDataExtractorExamples >> creationGivesNothingForWhatIsOmitted [
	"A creation request with only its required fields gets no variables, no traits and no tag"

	<gtExample>
	| extractor |
	extractor := GtLClassCreationDataExtractor new
			request: (GtLClassCreationRequest new
					targetClassName: 'GtLClassDataExtractorExamplesNotCreated';
					superclassName: 'Object';
					packageName: 'Gt4LlmCoreNewPackage';
					yourself);
			yourself.
	extractor extractAllIfError: [ :anError | self error: anError errorMessage ].
	self assert: extractor superclass equals: Object.
	self assert: extractor instanceSlots isEmpty.
	self assert: extractor classSlots isEmpty.
	self assert: extractor classVariables isEmpty.
	self assert: extractor traitComposition isEmpty.
	self assert: extractor packageName equals: 'Gt4LlmCoreNewPackage'.
	self assert: extractor packageTagName isNil.
	self
		assert: (Smalltalk globals includesKey: #GtLClassDataExtractorExamplesNotCreated) not.
	^ extractor
]
