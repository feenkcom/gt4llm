Class {
	#name : #GtLTraitCompositionParserExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLTraitCompositionParserExamples >> noTraits [
	<gtExample>
	| compositions |
	compositions := #('' '  ' '{}' '{ }')
			collect: [ :aString | 
				GtLTraitCompositionParser new
					compositionFrom: aString
					ifError: [ :anError | self error: anError errorMessage ] ].
	self assert: (compositions allSatisfy: [ :each | each isEmpty ]).
	^ compositions
]

{ #category : #examples }
GtLTraitCompositionParserExamples >> refuseAnythingButTraitNames [
	"Code is refused without being run, and so are the exclusions, aliases and fluid definition form of Pharo"

	<gtExample>
	| globalName errors |
	globalName := #GtLTraitCompositionParserExamplesGlobal.
	errors := {'Smalltalk globals at: #GtLTraitCompositionParserExamplesGlobal put: 1. {}'.
			'TGtLExampleTrait + [ Smalltalk globals at: #GtLTraitCompositionParserExamplesGlobal put: 1 ] value'.
			'TGtLExampleTrait perform: #yourself'.
			'TGtLExampleTrait - {#traitMethod}'.
			'TGtLExampleTrait @ {#aliasedTraitMethod->#traitMethod}'.
			'{TGtLExampleTrait}'.
			'TGtLExampleTrait +'}
			collect: [ :aString | 
				GtLTraitCompositionParser new
					compositionFrom: aString
					ifError: [ :anError | anError ] ].
	[ self assert: (Smalltalk globals includesKey: globalName) not ]
		ensure: [ Smalltalk globals removeKey: globalName ifAbsent: [  ] ].
	self
		assert: (errors
				allSatisfy: [ :each | 
					each isGtLlmErrorDomainObject
						and: [ each errorMessage
								beginsWith: 'traitCompositionString takes only trait names joined with +' ] ]).
	^ errors
]

{ #category : #examples }
GtLTraitCompositionParserExamples >> refuseWhatIsNotATrait [
	<gtExample>
	| errors |
	errors := #('Object' 'TGtLTraitCompositionParserExamplesMissing' 'TGtLExampleTrait + TGtLExampleTrait')
			collect: [ :aString | 
				GtLTraitCompositionParser new
					compositionFrom: aString
					ifError: [ :anError | anError ] ].
	self
		assert: (errors collect: [ :each | each errorMessage asString ])
		equals: #('Object is not a trait' 'TGtLTraitCompositionParserExamplesMissing is not found' 'TGtLExampleTrait is given more than once').
	^ errors
]

{ #category : #examples }
GtLTraitCompositionParserExamples >> traitsJoinedWithPlus [
	<gtExample>
	| composition |
	composition := GtLTraitCompositionParser new
			compositionFrom: ' TGtLExampleTrait + TGtLDataViewAssertions '
			ifError: [ :anError | self error: anError errorMessage ].
	self
		assert: composition traitCompositionExpression
		equals: 'TGtLExampleTrait + TGtLDataViewAssertions'.
	^ composition
]
