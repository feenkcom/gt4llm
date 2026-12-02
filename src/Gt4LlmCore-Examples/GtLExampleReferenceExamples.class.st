"
I show {{gtClass:GtLExampleReference}}: how it parses and prints, how it resolves an inherited example in the class that runs it, and what exampleMethodRun and examplesInClassesRun answer for it, with the fixtures {{gtClass:GtLExampleReferenceAbstractFixture}} (example methods on both sides that its subclasses inherit), {{gtClass:GtLExampleReferenceFirstFixture}}, {{gtClass:GtLExampleReferenceSecondFixture}} and {{gtClass:GtLExampleReferenceOverridingFixture}} (overrides an inherited example method without the pragma), and for examples from a trait {{gtClass:TGtLExampleReferenceTraitFixture}}, {{gtClass:GtLExampleReferenceTraitUserFixture}} (uses it) and {{gtClass:GtLExampleReferenceTraitUserSubclassFixture}}, and for the class that the refusal of a trait example names {{gtClass:TGtLExampleReferenceUsersTraitFixture}} and its users. Tool inputs are literal strings.
"
Class {
	#name : #GtLExampleReferenceExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #'examples - signature' }
GtLExampleReferenceExamples >> classTraitIsRejected [
	"An example reference names the class that runs the example, not a trait; a method reference accepts classTrait"

	<gtExample>
	| anError |
	anError := [ GtLExampleReference
			fromString: 'TGtLExampleTrait classTrait>>#foo'.
		nil ] on: GtLStringEncodedValueParseError do: [ :anException | anException ].
	self assert: anError notNil.
	self assert: anError valueClass equals: GtLExampleReference.
	self
		assert: anError reason
		equals: 'write class, not classTrait, for a class-side example'.
	self
		assert: anError problemDescription
		equals: '"TGtLExampleTrait classTrait>>#foo" is not an example reference: write class, not classTrait, for a class-side example'.
	self
		assert: (GtLMethodReference fromString: 'TGtLExampleTrait classTrait>>#foo') isClassSide.
	^ anError
]

{ #category : #'examples - traits' }
GtLExampleReferenceExamples >> definingMethodOfTraitExampleHasTheSource [
	"getCodeOfMethods answers the source of the definingMethodReference that examplesInClassesRun answers for an example from a trait"

	<gtExample>
	| details aReferences call methods |
	details := (self
			jsonOf: (self
					executeTool: GtLToolForExampleClassesRun new
					withArguments: {'classNames' -> {'GtLExampleReferenceTraitUserSubclassFixture'}} asDictionary))
			at: 'details'.
	aReferences := (details collect: [ :each | each at: 'definingMethodReference' ]) asArray sorted.
	self
		assert: aReferences
		equals: #('TGtLExampleReferenceTraitFixture class>>#traitClassSideExample' 'TGtLExampleReferenceTraitFixture>>#traitExample').
	call := self
			executeTool: GtLMagritteToolForMethodsSource new
			withArguments: {'methodReferences' -> aReferences} asDictionary.
	methods := (self jsonOf: call) at: 'methods'.
	self
		assert: (methods collect: [ :each | each at: 'methodReference' ]) asArray
		equals: aReferences.
	self
		assert: (methods collect: [ :each | each at: 'sourceCode' ]) asArray
		equals: {(TGtLExampleReferenceTraitFixture classSide >> #traitClassSideExample) sourceCode.
				(TGtLExampleReferenceTraitFixture >> #traitExample) sourceCode}.
	^ call
]

{ #category : #'examples - signature' }
GtLExampleReferenceExamples >> inheritedExampleResolvesInItsClass [
	"The example runs in the named class, which inherits its method: GtExample>>#receiverClass is the subclass, #methodClass the superclass"

	<gtExample>
	| anExample aReference |
	anExample := (GtLExampleReference
			fromString: 'GtLExampleReferenceFirstFixture>>#hookedExample')
			exampleIfPresent: [ :each | each ]
			ifMissing: [ :anError | self error: anError errorMessage ].
	self assert: anExample receiverClass equals: GtLExampleReferenceFirstFixture.
	self assert: anExample methodClass equals: GtLExampleReferenceAbstractFixture.
	aReference := GtLExampleReference fromExample: anExample.
	self
		assert: aReference signatureString
		equals: 'GtLExampleReferenceFirstFixture>>#hookedExample'.
	self
		assert: (aReference definingMethodReferenceOf: anExample method) signatureString
		equals: 'GtLExampleReferenceAbstractFixture>>#hookedExample'.
	self assert: anExample asExampleWithResult run returnValue equals: 1.
	^ anExample
]

{ #category : #private }
GtLExampleReferenceExamples >> jsonWithoutResultOf: aToolCall [
	"The keys that name the example and its status; the result describes the returned object"

	| aJson |
	aJson := self jsonOf: aToolCall.
	^ (aJson keys reject: [ :each | each = 'result' ])
		inject: Dictionary new
		into: [ :aDictionary :each | 
			aDictionary at: each put: (aJson at: each).
			aDictionary ]
]

{ #category : #'examples - signature' }
GtLExampleReferenceExamples >> llmViewOfAnExampleReference [
	"An example reference is answered under the key example, as a method reference is under method"

	<gtExample>
	| aJson |
	aJson := ((GtLExampleReference
			fromString: 'GtLExampleReferenceFirstFixture class>>#classSideExample')
			llmDataViewsFor: GtLDataView new) serializeToLlmPrimiteData compositeJsonData.
	self
		assert: aJson
		equals: (Dictionary new
				at: 'exampleReference' put: 'GtLExampleReferenceFirstFixture class>>#classSideExample';
				yourself).
	^ aJson
]

{ #category : #examples }
GtLExampleReferenceExamples >> magritteExportNamesTheDefiningMethod [
	"The Magritte export of a result has the definingMethodReference of an inherited example method, as the LLM view has; for a local one it writes the key with null, as for every other absent value, where the LLM view has no key"

	<gtExample>
	| aCall aData |
	aCall := self runExample: 'GtLExampleReferenceSecondFixture>>#hookedExample'.
	aData := NeoJSONReader
			fromString: (GtMagritteJSONDataExporter forObject: aCall result targetObject)
					exportObjectAsJsonString.
	self
		assert: (aData at: 'exampleReference')
		equals: 'GtLExampleReferenceSecondFixture>>#hookedExample'.
	self
		assert: (aData at: 'definingMethodReference')
		equals: 'GtLExampleReferenceAbstractFixture>>#hookedExample'.
	aData := NeoJSONReader
			fromString: (GtMagritteJSONDataExporter
					forObject: (self runExample: 'GtLExampleReferenceFirstFixture>>#localExample') result targetObject)
					exportObjectAsJsonString.
	self assert: (aData includesKey: 'definingMethodReference').
	self assert: (aData at: 'definingMethodReference') isNil.
	^ aCall
]

{ #category : #'examples - signature' }
GtLExampleReferenceExamples >> printedAndParsedSignatures [
	<gtExample>
	| aReferences |
	aReferences := {'GtLExampleReferenceFirstFixture>>#localExample'.
			'GtLExampleReferenceFirstFixture class>>#classSideExample'.
			'  GtLExampleReferenceFirstFixture   class >> classSideExample '}
			collect: [ :each | GtLExampleReference fromString: each ].
	self
		assert: (aReferences collect: [ :each | each signatureString ])
		equals: {'GtLExampleReferenceFirstFixture>>#localExample'.
				'GtLExampleReferenceFirstFixture class>>#classSideExample'.
				'GtLExampleReferenceFirstFixture class>>#classSideExample'}.
	self assert: aReferences second equals: aReferences third.
	self assert: aReferences second isClassSide.
	self
		assert: aReferences first
		equals: (GtLExampleReference
				className: 'GtLExampleReferenceFirstFixture'
				selector: 'localExample'
				classSide: false).
	self
		assert: (GtLExampleReference fromString: 'Foo>>#bar')
				~= (GtLMethodReference fromString: 'Foo>>#bar').
	^ aReferences
]

{ #category : #'examples - tools' }
GtLExampleReferenceExamples >> runBinarySelectorThatIsNotAnExample [
	"The refusal prints a binary selector unquoted, as a method reference does"

	<gtExample>
	| call |
	call := self runExample: 'Boolean>>#==>'.
	self
		assert: ((self jsonOf: call) at: 'errorMessage')
		equals: 'Boolean>>#==> is not an example'.
	^ call
]

{ #category : #'examples - tools' }
GtLExampleReferenceExamples >> runClassSideExample [
	<gtExample>
	| call |
	call := self
			runExample: 'GtLExampleReferenceFirstFixture class>>#classSideExample'.
	self
		assert: (self jsonWithoutResultOf: call)
		equals: (Dictionary new
				at: 'exampleReference'
					put: 'GtLExampleReferenceFirstFixture class>>#classSideExample';
				at: 'exampleStatus' put: 'success';
				yourself).
	^ call
]

{ #category : #'examples - traits' }
GtLExampleReferenceExamples >> runClassSideTraitExampleInSubclassOfUser [
	"A class-side example from a trait names the class side of the trait method"

	<gtExample>
	| call |
	call := self
			runExample: 'GtLExampleReferenceTraitUserSubclassFixture class>>#traitClassSideExample'.
	self
		assert: (self jsonWithoutResultOf: call)
		equals: (Dictionary new
				at: 'exampleReference'
					put: 'GtLExampleReferenceTraitUserSubclassFixture class>>#traitClassSideExample';
				at: 'definingMethodReference'
					put: 'TGtLExampleReferenceTraitFixture class>>#traitClassSideExample';
				at: 'exampleStatus' put: 'success';
				yourself).
	self
		assert: call result targetObject exampleWithResult returnValue
		equals: #GtLExampleReferenceTraitUserSubclassFixture.
	^ call
]

{ #category : #private }
GtLExampleReferenceExamples >> runExample: anExampleReferenceString [
	^ self
		executeTool: GtLToolForExampleMethodRun new
		withArguments: {'exampleReference' -> anExampleReferenceString} asDictionary
]

{ #category : #examples }
GtLExampleReferenceExamples >> runExampleOfAbstractClassNamesASubclassThatRunsIt [
	"An abstract class does not run its examples, as GT runs the examples of a package: the refusal names the same example in a concrete subclass, which runs it"

	<gtExample>
	| call |
	call := self runExample: 'GtLExampleReferenceAbstractFixture>>#hookedExample'.
	self
		assert: (self jsonOf: call)
		equals: (Dictionary new
				at: 'errorMessage'
					put: 'GtLExampleReferenceAbstractFixture>>#hookedExample is an example of an abstract class: it runs in the concrete subclasses, such as GtLExampleReferenceFirstFixture>>#hookedExample';
				at: 'exampleReference'
					put: 'GtLExampleReferenceAbstractFixture>>#hookedExample';
				yourself).
	self
		assert: ((self
				jsonWithoutResultOf: (self runExample: 'GtLExampleReferenceFirstFixture>>#hookedExample'))
				at: 'exampleStatus')
		equals: 'success'.
	^ call
]

{ #category : #examples }
GtLExampleReferenceExamples >> runExampleOfAbstractClassThatNoSubclassHas [
	"Without a concrete subclass that runs the example, the refusal says so. The abstract class gets this example from a trait: the definingMethodReference names the trait method"

	<gtExample>
	| call |
	call := self
			runExample: 'GtLExampleReferenceUsersCAbstractFixture>>#usedExample'.
	self
		assert: (self jsonOf: call)
		equals: (Dictionary new
				at: 'errorMessage'
					put: 'GtLExampleReferenceUsersCAbstractFixture>>#usedExample is an example of an abstract class: it runs in the concrete subclasses, and no concrete subclass of GtLExampleReferenceUsersCAbstractFixture has this example';
				at: 'exampleReference'
					put: 'GtLExampleReferenceUsersCAbstractFixture>>#usedExample';
				at: 'definingMethodReference'
					put: 'TGtLExampleReferenceUsersTraitFixture>>#usedExample';
				yourself).
	^ call
]

{ #category : #'examples - tools' }
GtLExampleReferenceExamples >> runExampleOfTraitClassSide [
	<gtExample>
	| call |
	call := self runExample: 'TGtLExampleTrait classTrait>>#classTraitMethod'.
	self
		assertArgumentsError: call result targetObject
		errorMessage: '@[exampleReference] "TGtLExampleTrait classTrait>>#classTraitMethod" is not an example reference: write class, not classTrait, for a class-side example. Expected: '
				, (GtLStringEncodedValueParseError expectedFormDescriptionOf: GtLExampleReference).
	^ call
]

{ #category : #'examples - traits' }
GtLExampleReferenceExamples >> runExampleOfTraitFromAnotherTrait [
	"A trait that gets the example from another trait: both run tools answer its definingMethodReference"

	<gtExample>
	| call expected detail |
	call := self
			runExample: 'TGtLExampleReferenceUsersComposedTraitFixture>>#usedExample'.
	expected := Dictionary new
			at: 'errorMessage'
				put: 'TGtLExampleReferenceUsersComposedTraitFixture>>#usedExample is an example of a trait: it runs in a class that uses the trait, such as GtLExampleReferenceUsersZFixture>>#usedExample';
			at: 'exampleReference'
				put: 'TGtLExampleReferenceUsersComposedTraitFixture>>#usedExample';
			at: 'definingMethodReference'
				put: 'TGtLExampleReferenceUsersTraitFixture>>#usedExample';
			yourself.
	self assert: (self jsonOf: call) equals: expected.
	detail := ((self
			jsonOf: (self
					executeTool: GtLToolForExampleClassesRun new
					withArguments: {'classNames' -> {'TGtLExampleReferenceUsersComposedTraitFixture'}} asDictionary))
			at: 'details') first.
	self
		assert: (detail at: 'exampleReference')
		equals: (expected at: 'exampleReference').
	self
		assert: (detail at: 'definingMethodReference')
		equals: (expected at: 'definingMethodReference').
	self assert: (detail at: 'reason') equals: (expected at: 'errorMessage').
	^ call
]

{ #category : #'examples - traits' }
GtLExampleReferenceExamples >> runExampleOfTraitNamedDirectly [
	"The examples of a trait run in a class that uses it, which the error names"

	<gtExample>
	| call |
	call := self runExample: 'TGtLExampleReferenceTraitFixture>>#traitExample'.
	self assert: (call result targetObject isKindOf: GtLExampleCannotRunInTraitDomainObject).
	self
		assert: (self jsonOf: call)
		equals: (Dictionary new
				at: 'errorMessage'
					put: 'TGtLExampleReferenceTraitFixture>>#traitExample is an example of a trait: it runs in a class that uses the trait, such as GtLExampleReferenceTraitUserFixture>>#traitExample';
				at: 'exampleReference' put: 'TGtLExampleReferenceTraitFixture>>#traitExample';
				yourself).
	self
		assert: ((self jsonOf: (self runExample: 'TGtLExampleReferenceTraitFixture class>>#traitClassSideExample'))
				at: 'errorMessage')
		equals: 'TGtLExampleReferenceTraitFixture class>>#traitClassSideExample is an example of a trait: it runs in a class that uses the trait, such as GtLExampleReferenceTraitUserFixture class>>#traitClassSideExample'.
	^ call
]

{ #category : #'examples - traits' }
GtLExampleReferenceExamples >> runExampleOfTraitNamesAClassThatRunsIt [
	"The classes that exclude the example, override it without the pragma or are abstract sort first; the class named runs the example"

	<gtExample>
	| call |
	call := self runExample: 'TGtLExampleReferenceUsersTraitFixture>>#usedExample'.
	self
		assert: (self jsonOf: call)
		equals: (Dictionary new
				at: 'errorMessage'
					put: 'TGtLExampleReferenceUsersTraitFixture>>#usedExample is an example of a trait: it runs in a class that uses the trait, such as GtLExampleReferenceUsersZFixture>>#usedExample';
				at: 'exampleReference' put: 'TGtLExampleReferenceUsersTraitFixture>>#usedExample';
				yourself).
	self
		assert: ((self jsonOf: (self runExample: 'GtLExampleReferenceUsersAExcludingFixture>>#usedExample'))
				at: 'errorMessage')
		equals: 'GtLExampleReferenceUsersAExcludingFixture>>#usedExample is not found'.
	self
		assert: ((self jsonOf: (self runExample: 'GtLExampleReferenceUsersBOverridingFixture>>#usedExample'))
				at: 'errorMessage')
		equals: 'GtLExampleReferenceUsersBOverridingFixture>>#usedExample is not an example'.
	self assert: GtLExampleReferenceUsersCAbstractFixture isAbstract.
	self
		assert: ((self jsonOf: (self runExample: 'GtLExampleReferenceUsersZFixture>>#usedExample'))
				at: 'exampleStatus')
		equals: 'success'.
	^ call
]

{ #category : #'examples - traits' }
GtLExampleReferenceExamples >> runExampleOfTraitThatNoClassHas [
	"Every class that uses the trait excludes the example, overrides it without the pragma or is abstract"

	<gtExample>
	| call |
	call := self runExample: 'TGtLExampleReferenceUsersTraitFixture>>#unrunExample'.
	self
		assert: (self jsonOf: call)
		equals: (Dictionary new
				at: 'errorMessage'
					put: 'TGtLExampleReferenceUsersTraitFixture>>#unrunExample is an example of a trait: it runs in a class that uses the trait, and no class that uses TGtLExampleReferenceUsersTraitFixture has this example';
				at: 'exampleReference' put: 'TGtLExampleReferenceUsersTraitFixture>>#unrunExample';
				yourself).
	^ call
]

{ #category : #'examples - tools' }
GtLExampleReferenceExamples >> runExampleOfUnknownClass [
	<gtExample>
	| call |
	call := self runExample: 'GtLNoSuchExampleClass42>>#localExample'.
	self
		assert: ((self jsonOf: call) at: 'missingObjectName')
		equals: 'GtLNoSuchExampleClass42'.
	^ call
]

{ #category : #examples }
GtLExampleReferenceExamples >> runExampleOverriddenWithoutPragma [
	"As in GT, an inherited example method stays an example of a subclass that overrides its selector without the pragma: the override runs, and definingMethodReference names the example method"

	<gtExample>
	| call |
	call := self runExample: 'GtLExampleReferenceOverridingFixture>>#hookedExample'.
	self
		assert: (self jsonWithoutResultOf: call)
		equals: (Dictionary new
				at: 'exampleReference' put: 'GtLExampleReferenceOverridingFixture>>#hookedExample';
				at: 'definingMethodReference'
					put: 'GtLExampleReferenceAbstractFixture>>#hookedExample';
				at: 'exampleStatus' put: 'success';
				yourself).
	self
		assert: call result targetObject exampleWithResult returnValue
		equals: 'overridden without the pragma'.
	^ call
]

{ #category : #'examples - tools' }
GtLExampleReferenceExamples >> runExamplesOfAClassListedTwice [
	"A class listed twice runs each of its examples once"

	<gtExample>
	| call examples |
	call := self
			executeTool: GtLToolForExampleClassesRun new
			withArguments: {'classNames'
						-> {'GtLExampleReferenceFirstFixture'.
								'GtLExampleReferenceFirstFixture'}} asDictionary.
	examples := ((self jsonOf: call) at: 'details') collect: [ :each | each at: 'exampleReference' ].
	self
		assert: examples asArray sorted
		equals: #('GtLExampleReferenceFirstFixture class>>#classSideExample' 'GtLExampleReferenceFirstFixture class>>#inheritedClassSideExample' 'GtLExampleReferenceFirstFixture>>#hookedExample' 'GtLExampleReferenceFirstFixture>>#localExample').
	^ call
]

{ #category : #examples }
GtLExampleReferenceExamples >> runExamplesOfAbstractClassNamedDirectly [
	"An abstract class in classNames is not run: each of its examples is notRunnable, with the reason in the words of exampleMethodRun. Its concrete subclass runs the same examples, inherited, with its own ones"

	<gtExample>
	| call json abstractDetails subclassDetails |
	call := self
			executeTool: GtLToolForExampleClassesRun new
			withArguments: {'classNames'
						-> {'GtLExampleReferenceAbstractFixture'.
								'GtLExampleReferenceFirstFixture'}} asDictionary.
	json := self jsonOf: call.
	self assert: (json at: 'notRunnable') equals: 2.
	self assert: (json at: 'errors') equals: 0.
	abstractDetails := (json at: 'details')
			select: [ :each | (each at: 'exampleReference') beginsWith: 'GtLExampleReferenceAbstractFixture' ].
	subclassDetails := (json at: 'details')
			select: [ :each | (each at: 'exampleReference') beginsWith: 'GtLExampleReferenceFirstFixture' ].
	self
		assert: (abstractDetails collect: [ :each | each at: 'exampleReference' ]) asArray
				sorted
		equals: #('GtLExampleReferenceAbstractFixture class>>#inheritedClassSideExample' 'GtLExampleReferenceAbstractFixture>>#hookedExample').
	abstractDetails
		do: [ :each | 
			self
				assert: each keys asSet
				equals: #('exampleReference' 'status' 'reason') asSet.
			self assert: (each at: 'status') equals: 'notRunnable'.
			self
				assert: (each at: 'reason')
				equals: ((self jsonOf: (self runExample: (each at: 'exampleReference')))
						at: 'errorMessage') ].
	self
		assert: (subclassDetails collect: [ :each | each at: 'exampleReference' ]) asArray
				sorted
		equals: #('GtLExampleReferenceFirstFixture class>>#classSideExample' 'GtLExampleReferenceFirstFixture class>>#inheritedClassSideExample' 'GtLExampleReferenceFirstFixture>>#hookedExample' 'GtLExampleReferenceFirstFixture>>#localExample').
	self
		assert: (subclassDetails allSatisfy: [ :each | (each at: 'status') = 'success' ]).
	^ call
]

{ #category : #examples }
GtLExampleReferenceExamples >> runExamplesOfOneClassListsLocalExamplesWithoutDefiningMethod [
	"examplesInClassesRun writes definingMethodReference only for an inherited example method: the key is absent for a local one"

	<gtExample>
	| call details |
	call := self
			executeTool: GtLToolForExampleClassesRun new
			withArguments: {'classNames' -> {'GtLExampleReferenceFirstFixture'}} asDictionary.
	details := (self jsonOf: call) at: 'details'.
	self
		assert: (details collect: [ :each | each at: 'exampleReference' ]) asSet
		equals: #('GtLExampleReferenceFirstFixture>>#localExample' 'GtLExampleReferenceFirstFixture class>>#classSideExample' 'GtLExampleReferenceFirstFixture>>#hookedExample' 'GtLExampleReferenceFirstFixture class>>#inheritedClassSideExample')
				asSet.
	details
		do: [ :each | 
			self
				assert: (each includesKey: 'definingMethodReference')
				equals: (((each at: 'exampleReference') endsWith: '>>#hookedExample')
						or: [ (each at: 'exampleReference') endsWith: '>>#inheritedClassSideExample' ]) ].
	^ call
]

{ #category : #'examples - traits' }
GtLExampleReferenceExamples >> runExamplesOfTraitNamedDirectly [
	"A trait in classNames is not run: each of its examples is notRunnable, with the reason in the words of exampleMethodRun"

	<gtExample>
	| call json |
	call := self
			executeTool: GtLToolForExampleClassesRun new
			withArguments: {'classNames' -> {'TGtLExampleReferenceTraitFixture'}} asDictionary.
	json := self jsonOf: call.
	self assert: (json at: 'total') equals: 2.
	self assert: (json at: 'notRunnable') equals: 2.
	self assert: (json at: 'errors') equals: 0.
	self assert: (json at: 'successes') equals: 0.
	self assert: (json at: 'notFound') isEmpty.
	(json at: 'details')
		do: [ :each | 
			self
				assert: each keys asSet
				equals: #('exampleReference' 'status' 'reason') asSet.
			self assert: (each at: 'status') equals: 'notRunnable'.
			self
				assert: (each at: 'reason')
				equals: ((self jsonOf: (self runExample: (each at: 'exampleReference')))
						at: 'errorMessage') ].
	self
		assert: ((json at: 'details') collect: [ :each | each at: 'exampleReference' ]) asArray
				sorted
		equals: #('TGtLExampleReferenceTraitFixture class>>#traitClassSideExample' 'TGtLExampleReferenceTraitFixture>>#traitExample').
	^ call
]

{ #category : #'examples - traits' }
GtLExampleReferenceExamples >> runExamplesOfTraitUserAndItsSubclass [
	"examplesInClassesRun runs the examples from a trait in the class that uses it and in its subclass, each with the trait method that holds the source"

	<gtExample>
	| call details |
	call := self
			executeTool: GtLToolForExampleClassesRun new
			withArguments: {'classNames'
						-> {'GtLExampleReferenceTraitUserFixture'.
								'GtLExampleReferenceTraitUserSubclassFixture'}} asDictionary.
	details := (self jsonOf: call) at: 'details'.
	self
		assert: ((details
				collect: [ :each |
					{each at: 'exampleReference'.
						each at: 'definingMethodReference'.
						each at: 'status'} ]) asArray
				sorted: [ :a :b | a first <= b first ])
		equals: {{'GtLExampleReferenceTraitUserFixture class>>#traitClassSideExample'.
						'TGtLExampleReferenceTraitFixture class>>#traitClassSideExample'.
						'success'}.
				{'GtLExampleReferenceTraitUserFixture>>#traitExample'.
						'TGtLExampleReferenceTraitFixture>>#traitExample'.
						'success'}.
				{'GtLExampleReferenceTraitUserSubclassFixture class>>#traitClassSideExample'.
						'TGtLExampleReferenceTraitFixture class>>#traitClassSideExample'.
						'success'}.
				{'GtLExampleReferenceTraitUserSubclassFixture>>#traitExample'.
						'TGtLExampleReferenceTraitFixture>>#traitExample'.
						'success'}}.
	^ call
]

{ #category : #'examples - tools' }
GtLExampleReferenceExamples >> runExamplesOfTwoSubclasses [
	"The inherited example is listed once per class that runs it, with the method that defines it"

	<gtExample>
	| call details |
	call := self
			executeTool: GtLToolForExampleClassesRun new
			withArguments: {'classNames'
						-> {'GtLExampleReferenceFirstFixture'.
								'GtLExampleReferenceSecondFixture'}} asDictionary.
	details := ((self jsonOf: call) at: 'details')
			select: [ :each | (each at: 'exampleReference') endsWith: '>>#hookedExample' ].
	self
		assert: (details collect: [ :each | each at: 'exampleReference' ]) asSet
		equals: #('GtLExampleReferenceFirstFixture>>#hookedExample' 'GtLExampleReferenceSecondFixture>>#hookedExample')
				asSet.
	self
		assert: (details collect: [ :each | each at: 'definingMethodReference' ]) asSet
		equals: #('GtLExampleReferenceAbstractFixture>>#hookedExample') asSet.
	self assert: (details allSatisfy: [ :each | (each at: 'status') = 'success' ]).
	^ call
]

{ #category : #'examples - tools' }
GtLExampleReferenceExamples >> runInheritedClassSideExample [
	"A class-side example method of the abstract fixture runs in the class side of the first fixture, in both run tools, with the method that defines it"

	<gtExample>
	| call details |
	call := self
			runExample: 'GtLExampleReferenceFirstFixture class>>#inheritedClassSideExample'.
	self
		assert: (self jsonWithoutResultOf: call)
		equals: (Dictionary new
				at: 'exampleReference'
					put: 'GtLExampleReferenceFirstFixture class>>#inheritedClassSideExample';
				at: 'definingMethodReference'
					put: 'GtLExampleReferenceAbstractFixture class>>#inheritedClassSideExample';
				at: 'exampleStatus' put: 'success';
				yourself).
	self
		assert: call result targetObject exampleWithResult returnValue
		equals: #GtLExampleReferenceFirstFixture.
	details := ((self
			jsonOf: (self
					executeTool: GtLToolForExampleClassesRun new
					withArguments: {'classNames' -> {'GtLExampleReferenceFirstFixture'}} asDictionary))
			at: 'details')
			select: [ :each | (each at: 'exampleReference') endsWith: '>>#inheritedClassSideExample' ].
	self assert: details size equals: 1.
	self
		assert: (details first at: 'exampleReference')
		equals: 'GtLExampleReferenceFirstFixture class>>#inheritedClassSideExample'.
	self
		assert: (details first at: 'definingMethodReference')
		equals: 'GtLExampleReferenceAbstractFixture class>>#inheritedClassSideExample'.
	^ call
]

{ #category : #'examples - tools' }
GtLExampleReferenceExamples >> runInheritedExample [
	"exampleMethodRun answers the example as its class runs it and the method that defines it"

	<gtExample>
	| call |
	call := self runExample: 'GtLExampleReferenceSecondFixture>>#hookedExample'.
	self
		assert: (self jsonWithoutResultOf: call)
		equals: (Dictionary new
				at: 'exampleReference' put: 'GtLExampleReferenceSecondFixture>>#hookedExample';
				at: 'definingMethodReference'
					put: 'GtLExampleReferenceAbstractFixture>>#hookedExample';
				at: 'exampleStatus' put: 'success';
				yourself).
	^ call
]

{ #category : #'examples - tools' }
GtLExampleReferenceExamples >> runLocalExample [
	"A local example has no definingMethodReference key, not even null"

	<gtExample>
	| call |
	call := self runExample: 'GtLExampleReferenceFirstFixture>>#localExample'.
	self
		assert: (self jsonWithoutResultOf: call)
		equals: (Dictionary new
				at: 'exampleReference' put: 'GtLExampleReferenceFirstFixture>>#localExample';
				at: 'exampleStatus' put: 'success';
				yourself).
	^ call
]

{ #category : #'examples - tools' }
GtLExampleReferenceExamples >> runNonExampleMethod [
	"The refusal names the example and, for an inherited method, the method found; the LLM view is the Magritte export"

	<gtExample>
	| call anExpected |
	call := self runExample: 'GtLExampleReferenceFirstFixture>>#notAnExample'.
	anExpected := Dictionary new
			at: 'errorMessage'
				put: 'GtLExampleReferenceFirstFixture>>#notAnExample is not an example';
			at: 'exampleReference' put: 'GtLExampleReferenceFirstFixture>>#notAnExample';
			at: 'definingMethodReference'
				put: 'GtLExampleReferenceAbstractFixture>>#notAnExample';
			yourself.
	self assert: (self jsonOf: call) equals: anExpected.
	self
		assert: (NeoJSONReader
				fromString: (GtMagritteJSONDataExporter forObject: call result targetObject)
						exportObjectAsJsonString)
		equals: anExpected.
	^ call
]

{ #category : #'examples - traits' }
GtLExampleReferenceExamples >> runTraitExampleInSubclassOfUser [
	"The subclass inherits the trait's copy from the class that uses the trait; definingMethodReference names the trait method"

	<gtExample>
	| call |
	call := self
			runExample: 'GtLExampleReferenceTraitUserSubclassFixture>>#traitExample'.
	self
		assert: (self jsonWithoutResultOf: call)
		equals: (Dictionary new
				at: 'exampleReference'
					put: 'GtLExampleReferenceTraitUserSubclassFixture>>#traitExample';
				at: 'definingMethodReference'
					put: 'TGtLExampleReferenceTraitFixture>>#traitExample';
				at: 'exampleStatus' put: 'success';
				yourself).
	self
		assert: call result targetObject exampleWithResult returnValue
		equals: #GtLExampleReferenceTraitUserSubclassFixture.
	^ call
]

{ #category : #'examples - traits' }
GtLExampleReferenceExamples >> runTraitExampleInUser [
	"The class that uses the trait runs the example; definingMethodReference names the trait method, not the trait's copy in the class"

	<gtExample>
	| call |
	call := self runExample: 'GtLExampleReferenceTraitUserFixture>>#traitExample'.
	self
		assert: (self jsonWithoutResultOf: call)
		equals: (Dictionary new
				at: 'exampleReference' put: 'GtLExampleReferenceTraitUserFixture>>#traitExample';
				at: 'definingMethodReference'
					put: 'TGtLExampleReferenceTraitFixture>>#traitExample';
				at: 'exampleStatus' put: 'success';
				yourself).
	self
		assert: call result targetObject exampleWithResult returnValue
		equals: #GtLExampleReferenceTraitUserFixture.
	^ call
]

{ #category : #'examples - traits' }
GtLExampleReferenceExamples >> runTraitMethodThatIsNotAnExample [
	"The refusal of a method from a trait names the trait method, in the class that uses the trait and in its subclass"

	<gtExample>
	| calls |
	calls := #('GtLExampleReferenceTraitUserFixture' 'GtLExampleReferenceTraitUserSubclassFixture')
			collect: [ :aClassName | self runExample: aClassName , '>>#traitNotAnExample' ].
	calls
		with: #('GtLExampleReferenceTraitUserFixture' 'GtLExampleReferenceTraitUserSubclassFixture')
		do: [ :aCall :aClassName |
			self
				assert: (self jsonOf: aCall)
				equals: (Dictionary new
						at: 'errorMessage' put: aClassName , '>>#traitNotAnExample is not an example';
						at: 'exampleReference' put: aClassName , '>>#traitNotAnExample';
						at: 'definingMethodReference'
							put: 'TGtLExampleReferenceTraitFixture>>#traitNotAnExample';
						yourself) ].
	^ calls
]
