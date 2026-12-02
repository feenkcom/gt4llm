"
I am a fixture trait of {{gtClass:GtLExampleReferenceExamples}}: I define the example #traitExample, on my class side the example #traitClassSideExample, and #traitNotAnExample without the gtExample pragma. {{gtClass:GtLExampleReferenceTraitUserFixture}} uses me, so my examples run in it and in its subclass {{gtClass:GtLExampleReferenceTraitUserSubclassFixture}}.
"
Trait {
	#name : #TGtLExampleReferenceTraitFixture,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
TGtLExampleReferenceTraitFixture classSide >> traitClassSideExample [
	<gtExample>
	^ self name
]

{ #category : #examples }
TGtLExampleReferenceTraitFixture >> traitExample [
	<gtExample>
	^ self class name
]

{ #category : #accessing }
TGtLExampleReferenceTraitFixture >> traitNotAnExample [
	^ 42
]
