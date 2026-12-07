"
I show paginated tool results: the {{gtClass:GtLPaginationIterator}} and its pages, listObjectStorage ({{gtClass:GtLToolForObjectStorageList}}) with its {{gtClass:GtLObjectStorageAgentFilter}} and the stored-object search filters ({{gtClass:GtLSearchStoredObjectsFilter}}), and getResultPage ({{gtClass:GtLToolForResultPage}}).

Each example uses its own GtLObjectStorage new, and checks both the objects and the JSON that an agent gets.
"
Class {
	#name : #GtLPaginationIteratorExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Pagination'
}

{ #category : #filters }
GtLPaginationIteratorExamples >> agentFilterBuildsItsSearchFilterFromDeclaredTypes [
	"Magritte reads the filter argument as a specification, which makes the filter with the descriptors of the stored-object search filters: it joins the GtSearchFilters of its conditions with its operator; the tool applies that and leaves the iterators out by composing a not, unless includeIterators. Making it again gives an equal filter: the specification does not change"

	<gtExample>
	| specification filter withIterators storage |
	specification := (GtLToolForObjectStorageList new parametersDescription
			readGenericDomainObjectsFrom: '{"filter": {"operator": "or", "conditions": [{"type": "reasonKindIs", "parameters": {"kind": "example"}, "negate": true}, {"type": "printStringContains", "parameters": {"substring": "item"}}]}}')
			at: 'filter'.
	self assert: specification class equals: GtLObjectStorageFilterSpecification.
	filter := specification filterIfProblem: [ :aMessage | self error: aMessage ].
	self
		assert: filter searchFilter
		equals: (GtLSearchStoredObjectReasonKindFilter kind: 'example') not
				| (GtLSearchStoredObjectPrintStringFilter substring: 'item').
	self
		assert: filter appliedSearchFilter
		equals: GtLSearchStoredObjectReasonKindFilter iterators not & filter searchFilter.
	storage := self storageWith: 3.
	self list: storage arguments: {'pageSize' -> 1} asDictionary.
	self
		assert: (filter matchingIdsIn: storage storedObjectsMostRecentFirst) size
		equals: 3.
	withIterators := specification
			filterIncludingIterators: true
			ifProblem: [ :aMessage | self error: aMessage ].
	self
		assert: withIterators appliedSearchFilter
		equals: withIterators searchFilter.
	self
		assert: (withIterators matchingIdsIn: storage storedObjectsMostRecentFirst) size
		equals: 4.
	self assert: filter includeIterators not.
	self
		assert: (specification filterIfProblem: [ :aMessage | self error: aMessage ])
				searchFilter
		equals: filter searchFilter.
	self
		assert: (specification conditions
				allSatisfy: [ :each | each class = GtLObjectStorageConditionSpecification ]).
	self
		assert: (specification filterIfProblem: [ :aMessage | self error: aMessage ]) ~~ filter.
	self assertObjectPhlowViewsFor: specification.
	self assertObjectPhlowViewsFor: filter.
	self assertObjectPhlowViewsFor: withIterators.
	^ filter
]

{ #category : #filters }
GtLPaginationIteratorExamples >> blankSubstringIsAnError [
	"A blank text would match every object with and, and so silently widen the listing"

	<gtExample>
	| storage |
	storage := self mixedStorage.
	self
		assert: (self
				errorOf: storage
				where: 'printStringContains'
				is: {'substring' -> '  '} asDictionary)
		equals: 'filter/conditions/0 (printStringContains): substring must not be blank.'.
	self
		assert: (self
				errorOf: storage
				where: 'reasonContains'
				is: {'substring' -> ''} asDictionary)
		equals: 'filter/conditions/0 (reasonContains): substring must not be blank.'.
	self
		assert: (self
				errorOf: storage
				where: 'objectClassIs'
				is: {'className' -> ' '} asDictionary)
		equals: 'filter/conditions/0 (objectClassIs): className must not be blank.'.
	^ storage
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> call: aTool arguments: aDictionary storage: aStorage [
	"Like executeTool:withArguments:inContext:, without its check of the arguments read, so that unknown keys can be passed"

	| call |
	call := GtLFunctionToolCall new.
	call rawArguments: aDictionary.
	aTool
		performToolCall: call
		inContext: (GtLToolExecutionContext new objectStorage: aStorage).
	self assert: call tool == aTool.
	^ call
]

{ #category : #examples }
GtLPaginationIteratorExamples >> changedCollectionWarnsOnEachPage [
	"A collection that changed size since the iterator was made gives a warning on every page; totalCount and the items are the current ones"

	<gtExample>
	| collection iterator first second |
	collection := (1 to: 25) asOrderedCollection.
	iterator := self iteratorOn: collection.
	first := iterator pageFromOffset: 0 size: 10.
	self assert: first warning isNil.
	collection removeFirst: 5.
	second := iterator pageFromOffset: 10 size: 10.
	self assert: second totalCount equals: 20.
	self assert: second items asArray equals: (16 to: 25) asArray.
	self assert: second nextOffset isNil.
	self
		assert: second warning
		equals: 'The collection changed since the iterator was made: it has 20 items, it had 25. Items may have moved or been skipped between pages.'.
	self
		assert: (iterator pageFromOffset: 0 size: 5) warning
		equals: second warning.
	^ second
]

{ #category : #storing }
GtLPaginationIteratorExamples >> clearingTheStorageExpiresItsIterators [
	"clearCache, also sent when a chat is compacted, keeps the ids of the iterators: a page call says that they expired, not that they are unknown"

	<gtExample>
	| storage id json |
	storage := self storageWith: 30.
	id := (self listJson: storage arguments: Dictionary new) at: 'iteratorId'.
	storage clearCache.
	self assert: storage size equals: 0.
	self assert: storage iteratorCount equals: 0.
	json := self
			pageJson: id
			offset: 20
			in: storage.
	self assert: (json at: 'errorMessage') equals: (self expiredMessageOf: id).
	^ json
]

{ #category : #'output settings' }
GtLPaginationIteratorExamples >> codeBuiltIteratorsHaveTheirOwnOutputSettings [
	"An iterator made by code over objects has GtLPaginationObjectsOutputSettings: itemStringLimit, which getResultPage can change for one page; it has no totalStringLimit. The JSON view of its page is what the agent got"

	<gtExample>
	| storage id call page json |
	storage := GtLObjectStorage new.
	id := self
			store: ((1 to: 30) collect: [ :each | String new: 50 withAll: $x ])
			pageBuilder: (GtLPaginationPageBuilder new
					toolName: 'texts';
					yourself)
			in: storage.
	call := self
			page: id
			offset: 0
			in: storage.
	page := self jsonOf: call.
	self
		assert: (page at: 'outputSettings')
		equals: {'itemStringLimit' -> 200} asDictionary.
	self assert: (page at: 'items') first size equals: 52.
	self
		assert: (self jsonRoundTripOf: call result targetObject llmJsonObject)
		equals: page.
	page := self
			page: id
			offset: 0
			outputSettings: {'itemStringLimit' -> 10} asDictionary
			in: storage.
	self assert: (page at: 'items') first equals: '''xxxxx[..]'.
	self
		assert: (page at: 'outputSettings')
		equals: {'itemStringLimit' -> 10} asDictionary.
	json := self
			page: id
			offset: 0
			outputSettings: {'totalStringLimit' -> 500} asDictionary
			in: storage.
	self
		assert: (json at: 'errorMessage')
		equals: 'Unknown keys in outputSettings of texts: totalStringLimit. The allowed keys are: itemStringLimit.'.
	^ page
]

{ #category : #snapshot }
GtLPaginationIteratorExamples >> collectionsConvertThemselvesToSnapshots [
	"asGtLPaginationSnapshot copies the items of a collection, in the order of its Items view; a snapshot answers itself"

	<gtExample>
	| set snapshot |
	set := #(3 1 2) asSet.
	snapshot := set asGtLPaginationSnapshot.
	self assert: snapshot class equals: GtLPaginationSnapshot.
	self assert: snapshot asArray equals: set asOrderedCollection asArray.
	set add: 4.
	self assert: snapshot size equals: 3.
	self assert: snapshot changeWarning isNil.
	self assert: snapshot asGtLPaginationSnapshot == snapshot.
	self assert: snapshot asGtLPaginationSource == snapshot.
	^ snapshot
]

{ #category : #examples }
GtLPaginationIteratorExamples >> collectionsConvertThemselvesToSources [
	"The iterator converts what it is given with asGtLPaginationSource: each kind of collection is read in its own way, without a copy"

	<gtExample>
	| collections sources |
	collections := {1 to: 5.
			OrderedCollection new.
			#(1 2) asSet.
			#(1 1 2) asBag.
			{#a -> 1} asDictionary.
			OrderedDictionary new}.
	sources := collections
			collect: [ :each | (self iteratorOn: each) paginationSource ].
	self
		assert: (sources collect: #class)
		equals: {GtLPaginationSequenceableSource.
				GtLPaginationSequenceableSource.
				GtLPaginationUnindexedSource.
				GtLPaginationUnindexedSource.
				GtLPaginationDictionarySource.
				GtLPaginationDictionarySource}.
	self
		assert: (sources
				with: collections
				collect: [ :aSource :aCollection | aSource collection == aCollection ])
				asSet
		equals: (Set with: true).
	sources do: [ :each | self assertObjectPhlowViewsFor: each ].
	self assert: sources first printString equals: '5 items'.
	^ sources
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> condition: aType parameters: aDictionary [
	"A condition of the filter of listObjectStorage, as JSON"

	^ {'type' -> aType.
		'parameters' -> aDictionary} asDictionary
]

{ #category : #filters }
GtLPaginationIteratorExamples >> descriptionExampleArgumentsAreAccepted [
	"Every Example JSON arguments block of the description lists without an error"

	<gtExample>
	| blocks storage |
	blocks := GtLToolDescriptionExamples new
			jsonBlocksIn: GtLToolForObjectStorageList new description
			after: 'Example JSON arguments'.
	self assert: blocks size equals: 2.
	storage := self mixedStorage.
	blocks
		do: [ :aJsonString | 
			| json |
			json := self
					listJson: storage
					arguments: (NeoJSONReader fromString: aJsonString).
			self assert: (json includesKey: 'errorMessage') not.
			self assert: (json at: 'filter') notNil ].
	^ blocks
]

{ #category : #examples }
GtLPaginationIteratorExamples >> dictionaryPagesWalkItsAssociations [
	"A Dictionary is paged as its own associations, walked with associationsDo: without a copy: the order of its Keys view. Values changed later are seen; a key added later changes the size, so the pages warn. GtLPaginationSortedDictionarySource gives the order of its Items view, sorted by key asString, from a copy of the keys. An OrderedDictionary keeps its own order"

	<gtExample>
	| dictionary iterator page sorted ordered |
	dictionary := Dictionary new.
	#(#b 10 #a 2 'c') do: [ :each | dictionary at: each put: each printString ].
	iterator := self iteratorOn: dictionary.
	page := iterator pageFromOffset: 0 size: 10.
	self assert: (page items collect: #key) asArray equals: dictionary keys.
	self
		assert: (page items allSatisfy: [ :each | (dictionary associationAt: each key) == each ]).
	dictionary at: page items first key put: 'new'.
	self
		assert: (iterator pageFromOffset: 0 size: 1) items first value
		equals: 'new'.
	dictionary at: #d put: 'later'.
	self assert: (iterator pageFromOffset: 0 size: 1) warning notNil.
	sorted := GtLPaginationIterator
			paginationSource: (GtLPaginationSortedDictionarySource on: dictionary)
			pageBuilder: GtLPaginationPageBuilder new.
	self
		assert: ((sorted pageFromOffset: 0 size: 10) items collect: #key) asArray
		equals: #(10 2 #a #b 'c' #d).
	self
		assert: ((sorted pageFromOffset: 0 size: 10) items collect: #key) asArray
		equals: ((dictionary associations sort: (#key collatedBy: #asString)) collect: #key)
				asArray.
	ordered := OrderedDictionary new.
	#(#z #y #x) do: [ :each | ordered at: each put: each size ].
	self
		assert: ((self iteratorOn: ordered) pageFromOffset: 1 size: 5) items asArray
		equals: {#y -> 1.
				#x -> 1}.
	^ page
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> errorOf: aStorage where: aType is: aDictionary [
	^ (self
		filtered: aStorage
		where: aType
		is: aDictionary) at: 'errorMessage'
]

{ #category : #robustness }
GtLPaginationIteratorExamples >> exampleWhoseResultIsAnIteratorIsAnExample [
	"The reason decides the reason kind, not the value"

	<gtExample>
	| storage json |
	storage := self storageWith: 1.
	storage
		addNewObject: (self iteratorOn: #(1 2 3))
		reason: (GtLStoredObjectExampleMethodReason
				toolCall: GtLFunctionToolCall new
				exampleReference: nil).
	json := self listJson: storage arguments: Dictionary new.
	self assert: (json at: 'totalCount') equals: 2.
	self assert: ((json at: 'items') first at: 'reasonKind') equals: 'example'.
	json := self
			listJson: storage
			arguments: {'includeIterators' -> true.
					'filter'
						-> {'operator' -> 'and'.
								'conditions'
									-> {self
												condition: 'reasonKindIs'
												parameters: {'kind' -> 'pagination'} asDictionary}} asDictionary}
					asDictionary.
	self assert: (json at: 'totalCount') equals: 0.
	^ json
]

{ #category : #storing }
GtLPaginationIteratorExamples >> expiredIdsAreBounded [
	"The storage remembers the last maximumExpiredIteratorIdCount removed iterators, to say that they expired"

	<gtExample>
	| storage reason ids |
	storage := GtLObjectStorage new.
	reason := GtLStoredObjectIteratorReason
			toolName: 'aTool'
			arguments: Dictionary new.
	ids := (1
			to: GtLObjectStorage maximumIteratorCount
					+ GtLObjectStorage maximumExpiredIteratorIdCount + 10)
			collect: [ :each | storage addIterator: (self iteratorOn: #()) reason: reason ].
	self assert: storage size equals: GtLObjectStorage maximumIteratorCount.
	self assert: (storage includesObjectWithId: (ids at: 11)) not.
	self
		assert: (storage knownIteratorToolNameAt: ids first ifAbsent: [ nil ]) isNil.
	self
		assert: (storage knownIteratorToolNameAt: (ids at: 11) ifAbsent: [ nil ])
		equals: 'aTool'.
	^ storage
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> expiredMessageOf: anIteratorId [
	^ 'iteratorId ' , anIteratorId , ' has expired: call listObjectStorage again.'
]

{ #category : #robustness }
GtLPaginationIteratorExamples >> failingPrintStringDoesNotBreakTheListing [
	<gtExample>
	| storage json |
	storage := self storageWith: 2.
	storage addNewObject: GtLPaginationFailingPrintFixture new.
	json := self listJson: storage arguments: Dictionary new.
	self assert: (json at: 'totalCount') equals: 3.
	self
		assert: ((json at: 'items') first at: 'objectValueString')
		equals: 'Error printing object'.
	self
		assert: ((json at: 'items') first at: 'objectClassName')
		equals: GtLPaginationFailingPrintFixture name.
	json := self
			filtered: storage
			where: 'printStringContains'
			is: {'substring' -> 'error'} asDictionary.
	self assert: (json at: 'totalCount') equals: 0.
	json := self
			filtered: storage
			where: 'objectClassIs'
			is: {'className' -> GtLPaginationFailingPrintFixture name} asDictionary.
	self assert: (json at: 'totalCount') equals: 1.
	^ json
]

{ #category : #filters }
GtLPaginationIteratorExamples >> filterByClassName [
	<gtExample>
	| storage json |
	storage := self mixedStorage.
	json := self
			filtered: storage
			where: 'objectClassIs'
			is: {'className' -> 'SmallInteger'} asDictionary.
	self assert: (self valuesOf: json) asArray equals: #('7' '42').
	json := self
			filtered: storage
			where: 'objectClassIs'
			is: {'className' -> ' SmallInteger '} asDictionary.
	self assert: (json at: 'totalCount') equals: 2.
	self
		assert: (((json at: 'filter') at: 'conditions') first at: 'parameters')
		equals: {'className' -> 'SmallInteger'.
				'includeSubclasses' -> false} asDictionary.
	json := self
			filtered: storage
			where: 'objectClassIs'
			is: {'className' -> 'Collection'} asDictionary.
	self assert: (json at: 'totalCount') equals: 0.
	json := self
			filtered: storage
			where: 'objectClassIs'
			is: {'className' -> 'SequenceableCollection'.
					'includeSubclasses' -> true} asDictionary.
	self
		assert: ((json at: 'items') collect: [ :each | each at: 'objectClassName' ]) asArray
		equals: #('ByteString' 'Array' 'OrderedCollection' 'ByteString').
	self
		assert: (((json at: 'filter') at: 'conditions') first at: 'parameters')
		equals: {'className' -> 'SequenceableCollection'.
				'includeSubclasses' -> true} asDictionary.
	^ json
]

{ #category : #filters }
GtLPaginationIteratorExamples >> filterByMetaclassName [
	"classNamed: knows the names of metaclasses"

	<gtExample>
	| storage json |
	storage := self storageWith: 2.
	storage addNewObject: Object.
	json := self
			filtered: storage
			where: 'objectClassIs'
			is: {'className' -> 'Object class'} asDictionary.
	self assert: (json at: 'totalCount') equals: 1.
	self
		assert: ((json at: 'items') first at: 'objectClassName')
		equals: 'Object class'.
	^ json
]

{ #category : #filters }
GtLPaginationIteratorExamples >> filterByPrintStringIgnoresCase [
	"The page shows the filter as normalized JSON"

	<gtExample>
	| storage json |
	storage := self mixedStorage.
	json := self
			filtered: storage
			where: 'printStringContains'
			is: {'substring' -> 'hello WORLD'} asDictionary.
	self assert: (self valuesOf: json) asArray equals: #('''Hello World''').
	self
		assert: (json at: 'filter')
		equals: {'operator' -> 'and'.
				'conditions'
					-> {(self
								condition: 'printStringContains'
								parameters: {'substring' -> 'hello WORLD'} asDictionary)
								at: 'negate' put: false;
								yourself}} asDictionary.
	self assert: (json at: 'includeIterators') equals: false.
	^ json
]

{ #category : #filters }
GtLPaginationIteratorExamples >> filterByPrintStringIgnoresTheCutMarker [
	"Only the first 1000 characters of a printString are searched, and the cut marker is not matched"

	<gtExample>
	| storage json |
	storage := GtLObjectStorage new.
	storage addNewObject: (String new: 2000 withAll: $a) , 'needle'.
	storage addNewObject: (String new: 10 withAll: $a) , 'needle'.
	json := self
			filtered: storage
			where: 'printStringContains'
			is: {'substring' -> 'needle'} asDictionary.
	self assert: (json at: 'totalCount') equals: 1.
	json := self
			filtered: storage
			where: 'printStringContains'
			is: {'substring' -> '[..]'} asDictionary.
	self assert: (json at: 'totalCount') equals: 0.
	^ json
]

{ #category : #filters }
GtLPaginationIteratorExamples >> filterByReasonContains [
	"The whole reason is searched, ignoring case"

	<gtExample>
	| storage json |
	storage := self mixedStorage.
	json := self
			filtered: storage
			where: 'reasonContains'
			is: {'substring' -> 'ORDERED'} asDictionary.
	self
		assert: (self valuesOf: json) asArray
		equals: #('an OrderedCollection(1 2)').
	^ json
]

{ #category : #filters }
GtLPaginationIteratorExamples >> filterByReasonKind [
	"Each reason answers its reason kind. The iterators of paged results are listed only with includeIterators"

	<gtExample>
	| storage kinds |
	storage := self mixedStorage.
	self
		list: (storage
				addNewObject: 'padding';
				yourself)
		arguments: {'pageSize' -> 1} asDictionary.
	kinds := Dictionary new.
	GtLSearchStoredObjectReasonKindFilter reasonKinds
		do: [ :aKind | 
			kinds
				at: aKind
				put: (self
						valuesOf: (self
								listJson: storage
								arguments: {'includeIterators' -> true.
										'filter'
											-> {'operator' -> 'and'.
													'conditions'
														-> {self condition: 'reasonKindIs' parameters: {'kind' -> aKind} asDictionary}}
													asDictionary} asDictionary)) asArray ].
	self assert: (kinds at: 'evaluation') equals: #('(3/4)').
	self assert: (kinds at: 'example') equals: #('7').
	self assert: (kinds at: 'refactoring') size equals: 1.
	self assert: (kinds at: 'pagination') size equals: 1.
	self
		assert: ((kinds at: 'pagination') first includesSubstring: GtLPaginationIterator name).
	self assert: ((kinds at: 'other') includes: '''read again''').
	self
		assert: ((self listJson: storage arguments: Dictionary new) at: 'totalCount')
		equals: 9.
	self
		assert: ((self listJson: storage arguments: {'includeIterators' -> true} asDictionary)
				at: 'totalCount')
		equals: 10.
	^ kinds
]

{ #category : #filters }
GtLPaginationIteratorExamples >> filterCombinesConditionsWithAndOrOr [
	"and: every condition matches; or: at least one"

	<gtExample>
	| storage json smallIntegers |
	storage := self mixedStorage.
	smallIntegers := self
			condition: 'objectClassIs'
			parameters: {'className' -> 'SmallInteger'} asDictionary.
	json := self
			filtered: storage
			operator: 'and'
			conditions: {smallIntegers.
					self
						condition: 'reasonContains'
						parameters: {'substring' -> 'answer'} asDictionary.
					self condition: 'reasonKindIs' parameters: {'kind' -> 'other'} asDictionary}.
	self assert: (self valuesOf: json) asArray equals: #('42').
	json := self
			filtered: storage
			operator: 'and'
			conditions: {smallIntegers.
					self
						condition: 'reasonKindIs'
						parameters: {'kind' -> 'evaluation'} asDictionary}.
	self assert: (json at: 'totalCount') equals: 0.
	json := self
			filtered: storage
			operator: 'or'
			conditions: {smallIntegers.
					self
						condition: 'printStringContains'
						parameters: {'substring' -> 'hello'} asDictionary}.
	self
		assert: (self valuesOf: json) asArray
		equals: #('7' '42' '''Hello World''').
	self assert: ((json at: 'filter') at: 'operator') equals: 'or'.
	^ json
]

{ #category : #filters }
GtLPaginationIteratorExamples >> filterIsCopyableAndOnEveryPage [
	"The filter of a page has every parameter, defaults included; sent back as the filter, it lists the same objects. getResultPage pages repeat the filter of the first call"

	<gtExample>
	| storage first again next |
	storage := self storageWith: 30.
	first := self
			listJson: storage
			arguments: {'pageSize' -> 10.
					'filter'
						-> {'operator' -> 'or'.
								'conditions'
									-> {self
												condition: 'objectClassIs'
												parameters: {'className' -> 'ByteString'} asDictionary.
											self
												condition: 'reasonContains'
												parameters: {'substring' -> 'reason 1'} asDictionary}} asDictionary}
					asDictionary.
	self
		assert: (((first at: 'filter') at: 'conditions') first at: 'parameters')
		equals: {'className' -> 'ByteString'.
				'includeSubclasses' -> false} asDictionary.
	again := self
			listJson: storage
			arguments: {'pageSize' -> 10.
					'filter' -> (first at: 'filter')} asDictionary.
	self assert: (again at: 'totalCount') equals: (first at: 'totalCount').
	self assert: (again at: 'filter') equals: (first at: 'filter').
	next := self
			jsonOf: (self
					call: GtLToolForResultPage new
					arguments: {'iteratorId' -> (first at: 'iteratorId').
							'offset' -> 10} asDictionary
					storage: storage).
	self assert: (next at: 'filter') equals: (first at: 'filter').
	self assert: (next at: 'includeIterators') equals: false.
	^ next
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> filtered: aStorage by: aFilterDictionary [
	^ self
		listJson: aStorage
		arguments: {'filter' -> aFilterDictionary} asDictionary
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> filtered: aStorage operator: anOperator conditions: someConditions [
	^ self
		filtered: aStorage
		by: {'operator' -> anOperator.
				'conditions' -> someConditions asArray} asDictionary
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> filtered: aStorage where: aType is: aDictionary [
	"The listing filtered by one condition"

	^ self
		filtered: aStorage
		operator: 'and'
		conditions: {self condition: aType parameters: aDictionary}
]

{ #category : #'output settings' }
GtLPaginationIteratorExamples >> firstItemLargerThanTheTotalStringLimitIsCut [
	"The first item of a page always has its strings, cut to fit, so that following nextOffset moves on. Each string gets half of the limit; a string that fits in half of it is kept whole, and the other one gets the rest"

	<gtExample>
	| storage json item firstItemWith |
	storage := GtLObjectStorage new.
	3
		timesRepeat: [ storage
				addNewObject: (String new: 300 withAll: $a)
				reason: (GtLStoredObjectStringReason text: (String new: 300 withAll: $r)) ].
	json := self
			list: storage
			pageSize: 3
			outputSettings: {'totalStringLimit' -> 100} asDictionary.
	item := (json at: 'items') first.
	self assert: (item at: 'objectValueString') size equals: 50.
	self
		assert: (item at: 'reasonString')
		equals: (String new: 46 withAll: $r) , '[..]'.
	self assert: (json at: 'nextOffset') equals: 1.
	self
		assert: (json at: 'totalStringLimitReport')
		equals: {'limit' -> 100.
				'neededCharacters' -> 1500.
				'returnedCharacters' -> 100.
				'omittedCount' -> 2} asDictionary.
	firstItemWith := [ :aValue :aReason :aDictionary | 
		storage := GtLObjectStorage new.
		storage
			addNewObject: aValue
			reason: (GtLStoredObjectStringReason text: aReason).
		((self
			list: storage
			pageSize: 3
			outputSettings: aDictionary) at: 'items') first ].
	item := firstItemWith
			value: (String new: 300 withAll: $a)
			value: 'short'
			value: {'totalStringLimit' -> 100} asDictionary.
	self assert: (item at: 'reasonString') equals: 'short'.
	self assert: (item at: 'objectValueString') size equals: 95.
	item := firstItemWith
			value: 'short'
			value: (String new: 300 withAll: $r)
			value: {'totalStringLimit' -> 100} asDictionary.
	self assert: (item at: 'objectValueString') equals: '''short'''.
	self assert: (item at: 'reasonString') size equals: 93.
	item := firstItemWith
			value: 'short'
			value: (String new: 300 withAll: $r)
			value: {'objectValueStringLimit' -> 0.
					'totalStringLimit' -> 100} asDictionary.
	self assert: (item includesKey: 'objectValueString') not.
	self assert: (item at: 'reasonString') size equals: 100.
	^ json
]

{ #category : #'output settings' }
GtLPaginationIteratorExamples >> followingNextOffsetGetsEveryString [
	"Pages from offsets 0, 3, 6 and 9: each object comes once with its strings"

	<gtExample>
	| storage page offsets idsWithStrings |
	storage := self storageWithTextItems: 10.
	page := self
			list: storage
			pageSize: 10
			outputSettings: {'totalStringLimit' -> 350} asDictionary.
	offsets := OrderedCollection new.
	idsWithStrings := OrderedCollection new.
	[ offsets add: (page at: 'offset').
	idsWithStrings
		addAll: ((self itemsWithStrings: page) collect: [ :each | each at: 'objectId' ]).
	(page at: 'nextOffset') notNil ]
		whileTrue: [ page := self
					pageJson: (page at: 'iteratorId')
					offset: (page at: 'nextOffset')
					in: storage ].
	self assert: offsets asArray equals: #(0 3 6 9).
	self assert: idsWithStrings size equals: 10.
	self assert: idsWithStrings asSet size equals: 10.
	self assert: (page includesKey: 'totalStringLimitReport') not.
	^ page
]

{ #category : #paging }
GtLPaginationIteratorExamples >> fractionalNumbersAndSpacesAreAccepted [
	"The schema validation accepts 3.0 as an integer, and agents copy ids with spaces: 3.0 crashed an earlier implementation"

	<gtExample>
	| storage first json |
	storage := self storageWith: 25.
	first := self listJson: storage arguments: {'pageSize' -> 3.0} asDictionary.
	self assert: (first at: 'pageSize') equals: 3.
	json := self
			jsonOf: (self
					call: GtLToolForResultPage new
					arguments: {'iteratorId' -> (' ' , (first at: 'iteratorId') , ' ').
							'offset' -> 3.0.
							'pageSize' -> 2.0} asDictionary
					storage: storage).
	self assert: (json at: 'offset') equals: 3.
	self assert: (json at: 'displayedCount') equals: 2.
	self assert: (json at: 'nextOffset') equals: 5.
	self
		assert: (self valuesOf: json) asArray
		equals: #('''item 22''' '''item 21''').
	^ json
]

{ #category : #errors }
GtLPaginationIteratorExamples >> idOfAnObjectThatIsNotAnIterator [
	"An object that is not an iterator gets no page: the error says how to read it"

	<gtExample>
	| storage advice id json |
	storage := GtLObjectStorage new.
	advice := '. Use getObjectStorageValue to read it.'.
	id := storage addNewObject: (OrderedCollection with: 1 with: 2).
	json := self
			pageJson: id
			offset: 0
			in: storage.
	self
		assert: (json at: 'errorMessage')
		equals: id , ' is not an iterator: it is a stored OrderedCollection' , advice.
	id := storage addNewObject: ProtoObject new.
	json := self
			pageJson: id
			offset: 0
			in: storage.
	self
		assert: (json at: 'errorMessage')
		equals: id , ' is not an iterator: it is a stored ProtoObject' , advice.
	^ json
]

{ #category : #errors }
GtLPaginationIteratorExamples >> idsIgnoreLetterCase [
	"An iteratorId is read as the storage reads ids, so other letters name the same iterator: it is used (and so kept by the cap), its pages answer the stored id, and once removed it has expired"

	<gtExample>
	| storage first id json |
	storage := self storageWith: 30.
	first := self listJson: storage arguments: Dictionary new.
	id := first at: 'iteratorId'.
	json := self
			pageJson: id asUppercase
			offset: 20
			in: storage.
	self assert: (json at: 'iteratorId') equals: id.
	self assert: (json at: 'displayedCount') equals: 10.
	GtLObjectStorage maximumIteratorCount - 1
		timesRepeat: [ self listJson: storage arguments: Dictionary new ].
	self
		pageJson: id asUppercase
		offset: 0
		in: storage.
	self listJson: storage arguments: Dictionary new.
	self assert: (storage includesObjectWithId: id).
	storage clearCache.
	self
		assert: ((self
				pageJson: id asUppercase
				offset: 0
				in: storage) at: 'errorMessage')
		equals: (self expiredMessageOf: id asUppercase).
	self
		assert: ((self
				pageJson: '0' , id
				offset: 0
				in: storage) at: 'errorMessage')
		equals: (self expiredMessageOf: '0' , id).
	^ json
]

{ #category : #filters }
GtLPaginationIteratorExamples >> includeIteratorsListsTheIterators [
	"Each listing of more than one page stores an iterator. They are left out unless includeIterators is true, whatever the filter; a reasonKindIs pagination condition without it is an error, not an empty listing"

	<gtExample>
	| storage json printsI |
	storage := self storageWith: 3.
	self list: storage arguments: {'pageSize' -> 1} asDictionary.
	printsI := self
			condition: 'printStringContains'
			parameters: {'substring' -> 'i'} asDictionary.
	json := self
			filtered: storage
			operator: 'or'
			conditions: {printsI}.
	self assert: (json at: 'totalCount') equals: 3.
	self assert: (json at: 'includeIterators') equals: false.
	json := self
			listJson: storage
			arguments: {'includeIterators' -> true.
					'filter'
						-> {'operator' -> 'or'.
								'conditions' -> {printsI}} asDictionary} asDictionary.
	self assert: (json at: 'totalCount') equals: 4.
	self assert: ((json at: 'items') first at: 'reasonKind') equals: 'pagination'.
	self assert: (json at: 'includeIterators') equals: true.
	self
		assert: (self
				errorOf: storage
				where: 'reasonKindIs'
				is: {'kind' -> 'pagination'} asDictionary)
		equals: 'filter/conditions/0 (reasonKindIs): the iterators are left out unless includeIterators is true; give includeIterators: true to list them.'.
	self
		assert: ((self listJson: storage arguments: {'includeIterators' -> 'yes'} asDictionary)
				at: 'errorMessage')
		equals: '@[includeIterators] boolean expected'.
	self
		assert: ((self
				filtered: storage
				operator: 'or'
				conditions: {printsI.
						self
							condition: 'reasonKindIs'
							parameters: {'kind' -> 'pagination'} asDictionary}) at: 'errorMessage')
		equals: 'filter/conditions/1 (reasonKindIs): the iterators are left out unless includeIterators is true; give includeIterators: true to list them.'.
	^ json
]

{ #category : #filters }
GtLPaginationIteratorExamples >> invalidFilterSpecificationMakesNoFilter [
	"A filter specification read from JSON whose condition cannot be read makes no filter: its views show the specification, and reading it again gives the same error. Every condition is read before the iterator rule is checked"

	<gtExample>
	| filterSpecification specification problem |
	filterSpecification := (GtLToolForObjectStorageList new parametersDescription
			readGenericDomainObjectsFrom: '{"filter": {"operator": "and", "conditions": [{"type": "objectClassIs", "parameters": {"className": "NoSuchClassXyz"}, "negate": true}]}}')
			at: 'filter'.
	specification := filterSpecification conditions first.
	self assert: specification class equals: GtLObjectStorageConditionSpecification.
	problem := 'filter/conditions/0 (objectClassIs): there is no class named NoSuchClassXyz.'.
	self
		assert: (filterSpecification filterIfProblem: [ :aMessage | aMessage ])
		equals: problem.
	self assertObjectPhlowViewsFor: filterSpecification.
	self
		assert: (specification
				conditionAt: 'filter/conditions/0'
				ifProblem: [ :aMessage | aMessage ])
		equals: problem.
	self assert: filterSpecification problem equals: problem.
	self
		assert: ((GtLObjectStorageFilterSpecification
				operator: 'and'
				conditions: {GtLObjectStorageConditionSpecification
							type: 'reasonKindIs'
							parameters: {'kind' -> 'pagination'} asDictionary.
						specification})
				filterIncludingIterators: false
				ifProblem: [ :aMessage | aMessage ])
		equals: 'filter/conditions/1 (objectClassIs): there is no class named NoSuchClassXyz.'.
	self
		assert: specification displayString
		equals: 'NOT objectClassIs {"className":"NoSuchClassXyz"}'.
	self
		assert: filterSpecification printString
		equals: 'Filter specification (NOT objectClassIs {"className":"NoSuchClassXyz"})'.
	^ filterSpecification
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> itemsWithStrings: aJson [
	^ (aJson at: 'items') select: [ :each | each includesKey: 'reasonString' ]
]

{ #category : #views }
GtLPaginationIteratorExamples >> iteratorLlmViewIsCompact [
	"getObjectStorageValue on an iteratorId shows what the iterator iterates and where it is, not every one of its paginated items: the answer does not grow with the storage"

	<gtExample>
	| storage first iterator json text |
	storage := self storageWith: 2000.
	first := self listJson: storage arguments: {'pageSize' -> 50} asDictionary.
	iterator := storage objectAt: (first at: 'iteratorId').
	self
		assert: iterator summary keys asArray
		equals: #('iteratorId' 'toolName' 'filter' 'outputSettings' 'totalCount' 'position' 'pagesServed' 'pageSize' 'maximumPageSize').
	self
		assert: (iterator summary at: 'outputSettings')
		equals: 'objectValueStringLimit 200, reasonStringLimit 600, totalStringLimit none'.
	json := self
			jsonOf: (self
					call: GtLMagritteToolForObjectStorageValue new
					arguments: {'objectId' -> (first at: 'iteratorId')} asDictionary
					storage: storage).
	text := NeoJSONWriter toString: json.
	self assert: text size < 5000.
	self assert: (text includesSubstring: '2000 items').
	self assert: ((json at: 'objectDetails') at: 'totalCount') equals: 2000.
	^ json
]

{ #category : #support }
GtLPaginationIteratorExamples >> iteratorOn: aCollection [
	^ GtLPaginationIterator on: aCollection
]

{ #category : #views }
GtLPaginationIteratorExamples >> iteratorPageBuilderAndPageViews [
	"The views render; the JSON view of a page is what the agent got"

	<gtExample>
	| storage first iterator |
	storage := self storageWith: 30.
	first := self
			list: storage
			arguments: {'pageSize' -> 10.
					'filter'
						-> {'operator' -> 'and'.
								'conditions'
									-> {self
												condition: 'printStringContains'
												parameters: {'substring' -> 'item'} asDictionary}} asDictionary}
					asDictionary.
	iterator := storage objectAt: first result targetObject iteratorId.
	self assertObjectPhlowViewsFor: iterator.
	self assertObjectPhlowViewsFor: iterator paginationSource.
	self assertObjectPhlowViewsFor: iterator pageBuilder.
	self assertObjectPhlowViewsFor: iterator pageBuilder filter.
	self assertObjectPhlowViewsFor: iterator pageBuilder filter conditions first.
	self assertObjectPhlowViewsFor: first result targetObject.
	self assertObjectPhlowViewsFor: first result targetObject items first.
	self
		assertObjectPhlowViewsFor: (GtLObjectStorageRemovedListItem objectId: 'abc').
	self
		assert: (self jsonRoundTripOf: first result targetObject llmJsonObject)
		equals: (self jsonOf: first).
	self assert: iterator position equals: 10.
	self
		assert: iterator printString
		equals: 'a GtLPaginationIterator (listObjectStorage 10/30, 1 page served)'.
	self
		assert: iterator pageBuilder filterString
		equals: 'printStringContains(substring: "item")'.
	^ iterator
]

{ #category : #storing }
GtLPaginationIteratorExamples >> iteratorRemovedByHandHasExpired [
	"The inspector of a storage can remove any object, an iterator too"

	<gtExample>
	| storage id json |
	storage := self storageWith: 30.
	id := (self listJson: storage arguments: Dictionary new) at: 'iteratorId'.
	storage privateRemoveObjectAt: (storage convertToInternalId: id) ifAbsent: [  ].
	json := self
			pageJson: id
			offset: 20
			in: storage.
	self assert: (json at: 'errorMessage') equals: (self expiredMessageOf: id).
	self listJson: storage arguments: Dictionary new.
	self assert: storage iteratorCount equals: 1.
	self
		assert: (storage knownIteratorToolNameAt: id ifAbsent: [ nil ])
		equals: 'listObjectStorage'.
	^ json
]

{ #category : #storing }
GtLPaginationIteratorExamples >> iteratorStoredAnotherWayAnswersItsId [
	"An evaluation can answer an iterator, which is then stored as its result. getResultPage serves it, and its pages say under which id"

	<gtExample>
	| storage id json |
	storage := GtLObjectStorage new.
	id := storage
			addNewObject: (self iteratorOn: (1 to: 45))
			reason: (GtLStoredObjectStringReason text: 'an evaluation').
	json := self
			pageJson: id
			offset: 20
			in: storage.
	self assert: (json at: 'iteratorId') equals: id.
	self assert: (json at: 'nextOffset') equals: 40.
	self assert: storage iteratorCount equals: 0.
	^ json
]

{ #category : #storing }
GtLPaginationIteratorExamples >> iteratorsAreCappedLeastRecentlyUsedFirst [
	"A storage keeps at most maximumIteratorCount iterators. Storing one more removes the least recently used one; a page call uses an iterator, so the first one, paged again, survives. A page call for a removed iterator says that it expired"

	<gtExample>
	| storage maximum ids json |
	storage := self storageWith: 2.
	maximum := GtLObjectStorage maximumIteratorCount.
	ids := (1 to: maximum)
			collect: [ :each | 
				(self listJson: storage arguments: {'pageSize' -> 1} asDictionary)
					at: 'iteratorId' ].
	self assert: storage iteratorCount equals: maximum.
	self
		assert: ((self
				pageJson: ids first
				offset: 1
				in: storage) at: 'displayedCount')
		equals: 1.
	2
		timesRepeat: [ self listJson: storage arguments: {'pageSize' -> 1} asDictionary ].
	self assert: storage iteratorCount equals: maximum.
	self assert: storage size equals: maximum + 2.
	self assert: (storage includesObjectWithId: ids first).
	self assert: (storage includesObjectWithId: ids second) not.
	self assert: (storage includesObjectWithId: ids third) not.
	json := self
			pageJson: ids second
			offset: 1
			in: storage.
	self
		assert: (json at: 'errorMessage')
		equals: (self expiredMessageOf: ids second).
	^ storage
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> jsonRoundTripOf: aJsonObject [
	"aJsonObject as the agent reads it: written and read again, with plain Dictionaries"

	^ NeoJSONReader fromString: (NeoJSONWriter toString: aJsonObject)
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> list: aStorage arguments: aDictionary [
	^ self
		call: GtLToolForObjectStorageList new
		arguments: aDictionary
		storage: aStorage
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> list: aStorage pageSize: aPageSize outputSettings: aDictionary [
	^ self
		listJson: aStorage
		arguments: {'pageSize' -> aPageSize.
				'outputSettings' -> aDictionary} asDictionary
]

{ #category : #paging }
GtLPaginationIteratorExamples >> listEmptyStorage [
	<gtExample>
	| storage json |
	storage := GtLObjectStorage new.
	json := self listJson: storage arguments: Dictionary new.
	self assert: (json at: 'toolName') equals: 'listObjectStorage'.
	self assert: (json at: 'totalCount') equals: 0.
	self assert: (json at: 'storageObjectCount') equals: 0.
	self assert: (json at: 'displayedCount') equals: 0.
	self assert: (json at: 'items') isEmpty.
	self assert: (json at: 'nextOffset') isNil.
	self assert: (json at: 'iteratorId') isNil.
	self assert: (json at: 'pageSize') equals: 20.
	self assert: (json includesKey: 'filter').
	self assert: (json at: 'filter') isNil.
	self assert: (json at: 'includeIterators') equals: false.
	self assert: storage size equals: 0.
	^ json
]

{ #category : #paging }
GtLPaginationIteratorExamples >> listExactlyOnePage [
	<gtExample>
	| storage json |
	storage := self storageWith: 20.
	json := self listJson: storage arguments: Dictionary new.
	self assert: (json at: 'displayedCount') equals: 20.
	self assert: (json at: 'nextOffset') isNil.
	self assert: (json at: 'iteratorId') isNil.
	self assert: storage size equals: 20.
	^ json
]

{ #category : #'output settings' }
GtLPaginationIteratorExamples >> listItemKeepsItsFullStrings [
	"What an item writes and what it shows differ: its Strings, Value string and Reason string views have the full strings, its JSON view what the agent got"

	<gtExample>
	| storage call page item |
	storage := self storageWithTextItems: 3.
	call := self
			list: storage
			arguments: {'outputSettings'
						-> {'objectValueStringLimit' -> 20.
								'reasonStringLimit' -> 20.
								'totalStringLimit' -> 100} asDictionary} asDictionary.
	page := call result targetObject.
	item := page items first.
	self assert: item objectValueString size equals: 20.
	self assert: item fullObjectValueString size equals: 42.
	self assert: item fullReasonString equals: (String new: 58 withAll: $r).
	self assert: page items last reasonString isNil.
	self assert: page items last fullReasonString size equals: 58.
	self
		assert: (self jsonRoundTripOf: item llmJsonObject)
		equals: ((self jsonOf: call) at: 'items') first.
	self assertObjectPhlowViewsFor: item.
	self assertObjectPhlowViewsFor: page outputSettings.
	self assertObjectPhlowViewsFor: page totalStringLimitReport.
	self
		assert: page outputSettings printString
		equals: 'a GtLObjectStorageOutputSettings (objectValueStringLimit 20, reasonStringLimit 20, totalStringLimit 100)'.
	self
		assert: page totalStringLimitReport printString
		equals: 'a GtLPaginationStringLimitReport (80 of 120 characters, limit 100, 1 omitted)'.
	^ item
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> listJson: aStorage arguments: aDictionary [
	^ self jsonOf: (self list: aStorage arguments: aDictionary)
]

{ #category : #paging }
GtLPaginationIteratorExamples >> listOnePage [
	"Fewer objects than a page: nothing is stored, and the most recent come first"

	<gtExample>
	| storage json |
	storage := self storageWith: 5.
	json := self listJson: storage arguments: Dictionary new.
	self assert: (json at: 'totalCount') equals: 5.
	self assert: (json at: 'displayedCount') equals: 5.
	self assert: (json at: 'nextOffset') isNil.
	self assert: (json at: 'iteratorId') isNil.
	self
		assert: (self valuesOf: json) asArray
		equals: #('''item 5''' '''item 4''' '''item 3''' '''item 2''' '''item 1''').
	self
		assert: ((json at: 'items') collect: [ :each | each keys asSortedCollection asArray ])
				asSet asArray
		equals: {#('objectClassName' 'objectId' 'objectValueString' 'reasonKind' 'reasonString')}.
	self
		assert: ((json at: 'items') collect: [ :each | each at: 'reasonKind' ]) asSet asArray
		equals: #('other').
	self assert: storage size equals: 5.
	^ json
]

{ #category : #paging }
GtLPaginationIteratorExamples >> listSeveralPages [
	"The first call stores one iterator; the page calls store nothing and continue from the offsets given"

	<gtExample>
	| storage first second third ids |
	storage := self storageWith: 45.
	first := self listJson: storage arguments: Dictionary new.
	self assert: storage size equals: 46.
	self assert: (first at: 'totalCount') equals: 45.
	self assert: (first at: 'storageObjectCount') equals: 45.
	self assert: (first at: 'displayedCount') equals: 20.
	self assert: (first at: 'nextOffset') equals: 20.
	self assert: (first at: 'iteratorId') notNil.
	second := self
			pageJson: (first at: 'iteratorId')
			offset: 20
			in: storage.
	third := self
			pageJson: (first at: 'iteratorId')
			offset: (second at: 'nextOffset')
			in: storage.
	self assert: storage size equals: 46.
	self assert: (second at: 'offset') equals: 20.
	self assert: (second at: 'displayedCount') equals: 20.
	self assert: (second at: 'nextOffset') equals: 40.
	self assert: (third at: 'displayedCount') equals: 5.
	self assert: (third at: 'nextOffset') isNil.
	self assert: (third at: 'iteratorId') equals: (first at: 'iteratorId').
	self assert: (third at: 'toolName') equals: 'listObjectStorage'.
	ids := ((Array
			with: first
			with: second
			with: third)
			flatCollect: [ :each | (each at: 'items') collect: [ :anItem | anItem at: 'objectId' ] ])
			asArray.
	self assert: ids size equals: 45.
	self assert: ids asSet size equals: 45.
	self assert: (self valuesOf: third) last equals: '''item 1'''.
	^ third
]

{ #category : #errors }
GtLPaginationIteratorExamples >> missingOffset [
	"offset is required: the agent passes the nextOffset it got"

	<gtExample>
	| storage first json |
	storage := self storageWith: 25.
	first := self listJson: storage arguments: Dictionary new.
	json := self
			jsonOf: (self
					call: GtLToolForResultPage new
					arguments: {'iteratorId' -> (first at: 'iteratorId')} asDictionary
					storage: storage).
	self assert: (json at: 'missingPropertyNames') asArray equals: #('offset').
	json := self
			jsonOf: (self
					call: GtLToolForResultPage new
					arguments: {'iteratorId' -> '  '.
							'offset' -> 0} asDictionary
					storage: storage).
	self assert: (json at: 'missingArgument') equals: 'iteratorId'.
	^ json
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> mixedStorage [
	"Values of several classes and reason kinds: strings, numbers, collections, an example result, an evaluation, a getObjectStorageSlotValue-like result and a refactoring preview"

	| storage |
	storage := GtLObjectStorage new.
	storage
		addNewObject: 'Hello World'
		reason: (GtLStoredObjectStringReason text: 'a greeting').
	storage
		addNewObject: 42
		reason: (GtLStoredObjectStringReason text: 'the answer').
	storage
		addNewObject: (OrderedCollection with: 1 with: 2)
		reason: (GtLStoredObjectStringReason text: 'an ordered collection').
	storage
		addNewObject: #(3 4)
		reason: (GtLStoredObjectStringReason text: 'an array').
	storage
		addNewObject: 7
		reason: (GtLStoredObjectExampleMethodReason
				toolCall: GtLFunctionToolCall new
				exampleReference: nil).
	storage
		addNewObject: 3 / 4
		reason: (GtLStoredObjectCodeExecutionReason
				toolCall: (GtLFunctionToolCall new
						arguments: {'code' -> '3 / 4'} asDictionary;
						yourself)).
	storage
		addNewObject: 'read again'
		reason: (GtLStoredObjectToolBasedReason
				toolCall: (GtLFunctionToolCall new
						arguments: {'objectId' -> 'abc'} asDictionary;
						yourself)).
	storage
		addNewObject: GtLRefactoringPreview basicNew
		reason: (GtLStoredObjectRefactoringReason text: 'Refactoring preview').
	^ storage
]

{ #category : #filters }
GtLPaginationIteratorExamples >> negateKeepsTheObjectsThatDoNotMatch [
	"negate: true inverts one condition, with and and with or. The page echoes it with negate in its filter, which sent back lists the same objects. negate must be a boolean"

	<gtExample>
	| storage json again smallIntegers notExample |
	storage := self mixedStorage.
	smallIntegers := self
			condition: 'objectClassIs'
			parameters: {'className' -> 'SmallInteger'} asDictionary.
	notExample := self
			negated: (self condition: 'reasonKindIs' parameters: {'kind' -> 'example'} asDictionary).
	json := self
			filtered: storage
			operator: 'and'
			conditions: {smallIntegers.
					notExample}.
	self assert: (self valuesOf: json) asArray equals: #('42').
	self
		assert: (((json at: 'filter') at: 'conditions') collect: [ :each | each at: 'negate' ])
				asArray
		equals: #(false true).
	again := self filtered: storage by: (json at: 'filter').
	self assert: (self valuesOf: again) equals: (self valuesOf: json).
	json := self
			filtered: storage
			operator: 'or'
			conditions: {self negated: smallIntegers.
					self
						condition: 'reasonContains'
						parameters: {'substring' -> 'answer'} asDictionary}.
	self assert: (json at: 'totalCount') equals: 7.
	self assert: ((self valuesOf: json) includes: '7') not.
	self
		assert: ((self
				filtered: storage
				operator: 'and'
				conditions: {smallIntegers copy
							at: 'negate' put: 'yes';
							yourself}) at: 'errorMessage')
		equals: '@[filter/conditions/0/negate] boolean expected'.
	^ json
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> negated: aCondition [
	"aCondition, a condition as JSON, with negate: true"

	^ aCondition copy
		at: 'negate' put: true;
		yourself
]

{ #category : #filters }
GtLPaginationIteratorExamples >> negatedConditionLeavesOutWhatItCannotTest [
	"printStringContains cannot test an object whose printString fails or a ProtoObject, reasonContains one whose reason fails: they match it neither way, so negate does not turn the failure into a match. The class of any object can be tested, so a negated objectClassIs keeps them"

	<gtExample>
	| storage json |
	storage := self storageWith: 2.
	storage addNewObject: GtLPaginationFailingPrintFixture new.
	storage addNewObject: ProtoObject new.
	storage
		addNewObject: 'bad reason'
		reason: (GtLStoredObjectStringReason text: GtLPaginationFailingPrintFixture new).
	json := self
			filtered: storage
			operator: 'and'
			conditions: {self
						negated: (self
								condition: 'printStringContains'
								parameters: {'substring' -> 'no such text'} asDictionary)}.
	self
		assert: (self valuesOf: json) asArray
		equals: #('''bad reason''' '''item 2''' '''item 1''').
	json := self
			filtered: storage
			operator: 'and'
			conditions: {self
						negated: (self
								condition: 'reasonContains'
								parameters: {'substring' -> 'no such text'} asDictionary)}.
	self assert: (json at: 'totalCount') equals: 4.
	self assert: ((self valuesOf: json) includes: '''bad reason''') not.
	self
		assert: ((self
				filtered: storage
				where: 'reasonContains'
				is: {'substring' -> 'error'} asDictionary) at: 'totalCount')
		equals: 0.
	json := self
			filtered: storage
			operator: 'and'
			conditions: {self
						negated: (self
								condition: 'objectClassIs'
								parameters: {'className' -> 'ByteString'} asDictionary)}.
	self
		assert: ((json at: 'items') collect: [ :each | each at: 'objectClassName' ]) asArray
		equals: {'ProtoObject'.
				GtLPaginationFailingPrintFixture name}.
	^ json
]

{ #category : #filters }
GtLPaginationIteratorExamples >> negatedPaginationKindSelectsNoIterator [
	"NOT reasonKindIs pagination is no error without includeIterators: it selects no iterator. With includeIterators it leaves the iterators out. No negated condition brings the iterators back without includeIterators"

	<gtExample>
	| storage notIterators json |
	storage := self storageWith: 3.
	self list: storage arguments: {'pageSize' -> 1} asDictionary.
	notIterators := self
			negated: (self
					condition: 'reasonKindIs'
					parameters: {'kind' -> 'pagination'} asDictionary).
	json := self
			filtered: storage
			operator: 'and'
			conditions: {notIterators}.
	self assert: (json at: 'totalCount') equals: 3.
	json := self
			filtered: storage
			operator: 'and'
			conditions: {self
						negated: (self
								condition: 'reasonKindIs'
								parameters: {'kind' -> 'evaluation'} asDictionary)}.
	self assert: (json at: 'totalCount') equals: 3.
	json := self
			listJson: storage
			arguments: {'includeIterators' -> true.
					'filter'
						-> {'operator' -> 'and'.
								'conditions' -> {notIterators}} asDictionary} asDictionary.
	self assert: (json at: 'totalCount') equals: 3.
	self assert: (json at: 'includeIterators') equals: true.
	self
		assert: ((self listJson: storage arguments: {'includeIterators' -> true} asDictionary)
				at: 'totalCount')
		equals: 4.
	^ json
]

{ #category : #'output settings' }
GtLPaginationIteratorExamples >> nilIsLeftOutOnlyByTheDescriptionsThatSaySo [
	"The strings of a list item are omitted when nil; its other fields are written as null"

	<gtExample>
	| item json |
	item := GtLObjectStorageListItem new
			objectId: 'abc';
			objectClassName: 'Array';
			yourself.
	json := item llmJsonObject.
	self
		assert: json keys asSortedCollection asArray
		equals: #('objectClassName' 'objectId' 'reasonKind').
	self assert: (json at: 'reasonKind') isNil.
	self assert: item objectValueStringDescription isOmittedWhenNil.
	self assert: item reasonKindDescription isOmittedWhenNil not.
	^ json
]

{ #category : #snapshot }
GtLPaginationIteratorExamples >> objectsAddedOrRemovedBetweenPages [
	"The listing is a snapshot of ids: objects stored later are not in it; an object removed later has only its id and removed: true"

	<gtExample>
	| storage first removedId second |
	storage := self storageWith: 30.
	first := self listJson: storage arguments: {'pageSize' -> 10} asDictionary.
	removedId := (storage storedObjectsMostRecentFirst
			detect: [ :each | each storedValue = 'item 19' ]) idString36.
	storage
		privateRemoveObjectAt: (storage convertToInternalId: removedId)
		ifAbsent: [  ].
	1 to: 5 do: [ :each | storage addNewObject: 'later ' , each printString ].
	second := self
			pageJson: (first at: 'iteratorId')
			offset: 10
			in: storage.
	self assert: (second at: 'totalCount') equals: 30.
	self assert: (second at: 'displayedCount') equals: 10.
	self
		assert: ((second at: 'items') at: 2)
		equals: (Dictionary new
				at: 'objectId' put: removedId;
				at: 'removed' put: true;
				yourself).
	self
		assert: ((self valuesOf: second)
				noneSatisfy: [ :each | each notNil and: [ each includesSubstring: 'later' ] ]).
	^ second
]

{ #category : #paging }
GtLPaginationIteratorExamples >> offsetPastTheEnd [
	<gtExample>
	| storage first json |
	storage := self storageWith: 25.
	first := self listJson: storage arguments: Dictionary new.
	json := self
			pageJson: (first at: 'iteratorId')
			offset: 1000
			in: storage.
	self assert: (json at: 'items') isEmpty.
	self assert: (json at: 'displayedCount') equals: 0.
	self assert: (json at: 'nextOffset') isNil.
	self assert: (json at: 'totalCount') equals: 25.
	^ json
]

{ #category : #snapshot }
GtLPaginationIteratorExamples >> oldEntriesWithoutSequenceNumberComeLast [
	"Objects stored before the storage numbered them"

	<gtExample>
	| storage json |
	storage := self storageWith: 3.
	(storage storedObjectsMostRecentFirst
		detect: [ :each | each storedValue = 'item 3' ]) sequenceNumber: nil.
	json := self listJson: storage arguments: Dictionary new.
	self
		assert: (self valuesOf: json) asArray
		equals: #('''item 2''' '''item 1''' '''item 3''').
	^ json
]

{ #category : #'output settings' }
GtLPaginationIteratorExamples >> outputSettingsCutEachString [
	"Each string has at most the characters of its limit, ending in [..] when cut. An integral float, as JSON may give it, is accepted. The page shows the settings it was made with, without the limits that are not set"

	<gtExample>
	| storage json item |
	storage := self storageWithTextItems: 3.
	json := self
			list: storage
			pageSize: 20
			outputSettings: {'objectValueStringLimit' -> 20.
					'reasonStringLimit' -> 30.0} asDictionary.
	item := (json at: 'items') first.
	self assert: (item at: 'objectValueString') size equals: 20.
	self assert: ((item at: 'objectValueString') endsWith: '[..]').
	self
		assert: (item at: 'reasonString')
		equals: (String new: 26 withAll: $r) , '[..]'.
	self
		assert: (json at: 'outputSettings')
		equals: {'objectValueStringLimit' -> 20.
				'reasonStringLimit' -> 30} asDictionary.
	self assert: (json includesKey: 'totalStringLimitReport') not.
	^ json
]

{ #category : #'output settings' }
GtLPaginationIteratorExamples >> outputSettingsDefaultsAreShownOnEveryPage [
	<gtExample>
	| storage first second |
	storage := self storageWithTextItems: 25.
	first := self listJson: storage arguments: Dictionary new.
	second := self
			pageJson: (first at: 'iteratorId')
			offset: (first at: 'nextOffset')
			in: storage.
	{first.
		second}
		do: [ :each | 
			self
				assert: (each at: 'outputSettings')
				equals: {'objectValueStringLimit' -> 200.
						'reasonStringLimit' -> 600} asDictionary.
			self
				assert: (self itemsWithStrings: each) size
				equals: (each at: 'displayedCount').
			self
				assert: ((each at: 'items') first at: 'reasonString')
				equals: (String new: 58 withAll: $r) ].
	^ second
]

{ #category : #'output settings' }
GtLPaginationIteratorExamples >> outputSettingsOutOfRangeAreClampedWithWarnings [
	"The warning is on the page whose call gave the values"

	<gtExample>
	| storage first second third |
	storage := self storageWithTextItems: 25.
	first := self
			list: storage
			pageSize: 20
			outputSettings: {'objectValueStringLimit' -> 3.
					'reasonStringLimit' -> 20000.
					'totalStringLimit' -> 200000} asDictionary.
	self
		assert: (first at: 'warning')
		equals: 'outputSettings objectValueStringLimit 3 is below the smallest limit 10: 10 was used. outputSettings reasonStringLimit 20000 is above the maximum 10000: 10000 was used. outputSettings totalStringLimit 200000 is above the maximum 100000: 100000 was used.'.
	self
		assert: (first at: 'outputSettings')
		equals: {'objectValueStringLimit' -> 10.
				'reasonStringLimit' -> 10000.
				'totalStringLimit' -> 100000} asDictionary.
	self
		assert: ((first at: 'items') first at: 'objectValueString') size
		equals: 10.
	second := self
			pageJson: (first at: 'iteratorId')
			offset: 20
			in: storage.
	self assert: (second at: 'warning') isNil.
	third := self
			page: (first at: 'iteratorId')
			offset: 20
			outputSettings: {'reasonStringLimit' -> 50000} asDictionary
			in: storage.
	self
		assert: (third at: 'warning')
		equals: 'outputSettings reasonStringLimit 50000 is above the maximum 10000: 10000 was used.'.
	^ first
]

{ #category : #'output settings' }
GtLPaginationIteratorExamples >> outputSettingsSchemas [
	"listObjectStorage describes its keys; getResultPage takes any JSON object, as its keys depend on the tool that made the iterator"

	<gtExample>
	| listSchema pageSchema |
	listSchema := (GtLToolForObjectStorageList new parametersDescription
			asJsonSchemaDictionary at: 'properties') at: 'outputSettings'.
	self
		assert: (listSchema at: 'properties') keys asSortedCollection asArray
		equals: #('objectValueStringLimit' 'reasonStringLimit' 'totalStringLimit').
	self assert: (listSchema at: 'additionalProperties') equals: false.
	self
		assert: (((listSchema at: 'properties') at: 'objectValueStringLimit') at: 'minimum')
		equals: 0.
	self
		assert: (((listSchema at: 'properties') at: 'totalStringLimit') at: 'minimum')
		equals: 100.
	pageSchema := (GtLToolForResultPage new parametersDescription
			asJsonSchemaDictionary at: 'properties') at: 'outputSettings'.
	self
		assert: pageSchema keys asSortedCollection asArray
		equals: #('description' 'type').
	self assert: (pageSchema at: 'type') equals: 'object'.
	^ pageSchema
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> page: anIteratorId offset: anOffset in: aStorage [
	^ self
		call: GtLToolForResultPage new
		arguments: {'iteratorId' -> anIteratorId.
				'offset' -> anOffset} asDictionary
		storage: aStorage
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> page: anIteratorId offset: anOffset outputSettings: aDictionary in: aStorage [
	^ self
		jsonOf: (self
				call: GtLToolForResultPage new
				arguments: {'iteratorId' -> anIteratorId.
						'offset' -> anOffset.
						'outputSettings' -> aDictionary} asDictionary
				storage: aStorage)
]

{ #category : #paging }
GtLPaginationIteratorExamples >> pageBuilderGuardsAPageSizeBelowOne [
	"A tool that forgets the schema minimum cannot make a client loop on empty pages"

	<gtExample>
	| iterator page |
	iterator := self iteratorOn: (1 to: 5).
	page := iterator pageFromOffset: 0 size: 0.
	self assert: page displayedCount equals: 1.
	self assert: page nextOffset equals: 1.
	page := iterator pageFromOffset: 1 size: -3.
	self assert: page items asArray equals: #(2).
	self assert: page nextOffset equals: 2.
	^ page
]

{ #category : #paging }
GtLPaginationIteratorExamples >> pageCallIsStatelessAndRetriable [
	"The same offset gives the same page: a retried call does not skip a page"

	<gtExample>
	| storage first again once |
	storage := self storageWith: 45.
	first := self listJson: storage arguments: Dictionary new.
	once := self
			pageJson: (first at: 'iteratorId')
			offset: 20
			in: storage.
	again := self
			pageJson: (first at: 'iteratorId')
			offset: 20
			in: storage.
	self assert: (self valuesOf: again) equals: (self valuesOf: once).
	self assert: (again at: 'nextOffset') equals: 40.
	^ again
]

{ #category : #storing }
GtLPaginationIteratorExamples >> pageCallsStoreNothing [
	<gtExample>
	| storage first id |
	storage := self storageWith: 50.
	first := self listJson: storage arguments: {'pageSize' -> 10} asDictionary.
	id := first at: 'iteratorId'.
	self assert: storage size equals: 51.
	#(10 20 30 40 10)
		do: [ :anOffset | 
			| call |
			call := self
					page: id
					offset: anOffset
					in: storage.
			self assert: (call result targetObject isKindOf: GtLPaginationPage).
			self
				assert: (call result targetObject isKindOf: GtLObjectStorageValueResult) not ].
	self assert: storage size equals: 51.
	self assert: (storage objectAt: id) pagesServed equals: 6.
	^ storage objectAt: id
]

{ #category : #examples }
GtLPaginationIteratorExamples >> pageItemsAreWrittenAsPrintStrings [
	"By default an agent gets the printString of each item, cut after the itemStringLimit of the outputSettings of the page builder: the string '1' and the number 1 differ. A page keeps the objects themselves; they are written only in the JSON"

	<gtExample>
	| storage pageBuilder id json |
	storage := GtLObjectStorage new.
	pageBuilder := GtLPaginationPageBuilder new
			outputSettings: (GtLPaginationObjectsOutputSettings new
					itemStringLimit: 10;
					yourself);
			yourself.
	id := self
			store: {1.
					'1'.
					#Abort.
					#(1 2 3).
					(1 to: 100) asArray.
					ProtoObject new.
					GtLPaginationFailingPrintFixture new}
			pageBuilder: pageBuilder
			in: storage.
	json := self
			pageJson: id
			offset: 0
			in: storage.
	self
		assert: (json at: 'items')
		equals: {'1'.
				'''1'''.
				'#Abort'.
				'#(1 2 3)'.
				(1 to: 100) asArray printStringLimitedTo: 10.
				'an instance of ProtoObject'.
				'Error printing object'}.
	self
		assert: ((self
				page: id
				offset: 0
				in: storage) result targetObject items first: 2) asArray
		equals: #(1 '1').
	self
		assertObjectPhlowViewsFor: ((self iteratorOn: #(1 '1')) pageFromOffset: 0 size: 5).
	^ json
]

{ #category : #examples }
GtLPaginationIteratorExamples >> pageItemsWithTheirClassNames [
	"A GtLPaginationSummariesPage keeps a GtLPaginationObjectSummary of each item, made when the page is built: the class name and the printString, cut after the itemStringLimit of the page builder. It keeps the object too, for GT; only the two strings are written"

	<gtExample>
	| storage pageBuilder items id json page |
	storage := GtLObjectStorage new.
	pageBuilder := GtLPaginationPageBuilder new
			paginationPageClass: GtLPaginationSummariesPage;
			outputSettings: (GtLPaginationObjectsOutputSettings new
					itemStringLimit: 10;
					yourself);
			yourself.
	items := {1.
			'1'.
			Object.
			ProtoObject new.
			(1 to: 100) asArray}.
	id := self
			store: items
			pageBuilder: pageBuilder
			in: storage.
	json := self
			pageJson: id
			offset: 0
			in: storage.
	self
		assert: (json at: 'items')
		equals: ({'SmallInteger' -> '1'.
				'ByteString' -> '''1'''.
				'Object class' -> 'Object'.
				'ProtoObject' -> 'an instance of ProtoObject'.
				'Array' -> ((1 to: 100) asArray printStringLimitedTo: 10)}
				collect: [ :each | 
					Dictionary new
						at: 'objectClassName' put: each key;
						at: 'objectValueString' put: each value;
						yourself ]).
	page := (self
			page: id
			offset: 0
			in: storage) result targetObject.
	self
		assert: (page items allSatisfy: [ :each | each class = GtLPaginationObjectSummary ]).
	self
		assert: (page items
				with: items
				collect: [ :aSummary :anItem | aSummary targetObject == anItem ]) asSet
		equals: (Set with: true).
	self assert: page items first printString equals: 'SmallInteger: 1'.
	self assertObjectPhlowViewsFor: page items first.
	self assertObjectPhlowViewsFor: page.
	self assertObjectPhlowViewsFor: pageBuilder.
	self
		assert: (pageBuilder summaryAttributes detect: [ :each | each key = 'page class' ])
				value
		equals: GtLPaginationSummariesPage.
	^ json
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> pageJson: anIteratorId offset: anOffset in: aStorage [
	^ self
		jsonOf: (self
				page: anIteratorId
				offset: anOffset
				in: aStorage)
]

{ #category : #paging }
GtLPaginationIteratorExamples >> pageSizeAboveTheMaximumIsClamped [
	"The warning is on the page where pageSize was given; the clamped size is kept"

	<gtExample>
	| storage first second |
	storage := self storageWith: 250.
	first := self listJson: storage arguments: {'pageSize' -> 300} asDictionary.
	self assert: (first at: 'pageSize') equals: 200.
	self assert: (first at: 'displayedCount') equals: 200.
	self
		assert: (first at: 'warning')
		equals: 'pageSize 300 is above the maximum 200: 200 was used.'.
	second := self
			pageJson: (first at: 'iteratorId')
			offset: 200
			in: storage.
	self assert: (second at: 'pageSize') equals: 200.
	self assert: (second at: 'displayedCount') equals: 50.
	self assert: (second at: 'warning') isNil.
	^ first
]

{ #category : #paging }
GtLPaginationIteratorExamples >> pageSizeBelowOneIsRefusedByTheSchema [
	<gtExample>
	| storage json |
	storage := self storageWith: 3.
	json := self listJson: storage arguments: {'pageSize' -> 0} asDictionary.
	self assert: (json at: 'path') asArray equals: #('pageSize').
	self assert: ((json at: 'errorMessage') includesSubstring: 'minimum').
	json := self listJson: storage arguments: {'pageSize' -> 2.5} asDictionary.
	self assert: (json at: 'path') asArray equals: #('pageSize').
	self assert: storage size equals: 3.
	^ json
]

{ #category : #paging }
GtLPaginationIteratorExamples >> pageSizeIsKeptAcrossPageCalls [
	<gtExample>
	| storage first second third |
	storage := self storageWith: 30.
	first := self listJson: storage arguments: {'pageSize' -> 7} asDictionary.
	second := self
			pageJson: (first at: 'iteratorId')
			offset: 7
			in: storage.
	self assert: (second at: 'pageSize') equals: 7.
	self assert: (second at: 'displayedCount') equals: 7.
	third := self
			jsonOf: (self
					call: GtLToolForResultPage new
					arguments: {'iteratorId' -> (first at: 'iteratorId').
							'offset' -> 14.
							'pageSize' -> 3} asDictionary
					storage: storage).
	self assert: (third at: 'pageSize') equals: 3.
	self assert: (third at: 'nextOffset') equals: 17.
	^ third
]

{ #category : #filters }
GtLPaginationIteratorExamples >> pagesWithoutFilterShowNull [
	"Without a filter, every page has filter null, also the pages of getResultPage"

	<gtExample>
	| storage first next |
	storage := self storageWith: 30.
	first := self listJson: storage arguments: {'pageSize' -> 10} asDictionary.
	next := self
			jsonOf: (self
					call: GtLToolForResultPage new
					arguments: {'iteratorId' -> (first at: 'iteratorId').
							'offset' -> 10} asDictionary
					storage: storage).
	{first.
		next}
		do: [ :each | 
			self assert: (each at: 'filter') isNil.
			self assert: (each at: 'includeIterators') equals: false ].
	^ next
]

{ #category : #concurrency }
GtLPaginationIteratorExamples >> parallelPagesAreBuiltOneAtATime [
	"Four processes ask for pages through getResultPage at the same time. The first page stops after its first item until the three others have asked for theirs, so they really ask while it is being built. Each page is still built in one piece, and each process gets its own page. Every forked block handles its errors: an unhandled error in a forked process quits a headless image. The gate is opened on every path, so no page stays blocked"

	<gtExample>
	| storage pageBuilder id results errors done starts log runs askPage deadline |
	storage := GtLObjectStorage new.
	pageBuilder := GtLPaginationYieldingPageBuilder new
			toolName: 'parallel';
			yourself.
	id := storage
			addIterator: (GtLPaginationIterator
					paginationSource: (GtLPaginationSnapshot withAll: (1 to: 40))
					pageBuilder: pageBuilder)
			reason: (GtLStoredObjectIteratorReason
					toolName: 'parallel'
					arguments: Dictionary new).
	results := Array new: 4.
	errors := OrderedCollection new.
	starts := OrderedCollection new.
	done := Semaphore new.
	askPage := [ :index | 
		[ [ starts add: index -> pageBuilder log size.
		results
			at: index
			put: (self
					call: GtLToolForResultPage new
					arguments: {'iteratorId' -> id.
							'offset' -> ((index - 1) * 10).
							'pageSize' -> 10} asDictionary
					storage: storage) result targetObject ]
			on: Error
			do: [ :anError | errors add: anError ].
		done signal ] forkNamed: 'page ' , index printString ].
	[ askPage value: 1.
	self assert: (pageBuilder building waitTimeoutSeconds: 10) not.
	2 to: 4 do: [ :index | askPage value: index ].
	deadline := DateAndTime now + 10 seconds.
	[ starts size < 4 and: [ DateAndTime now < deadline ] ]
		whileTrue: [ (Delay forMilliseconds: 1) wait ] ]
		ensure: [ pageBuilder gate signal ].
	4 timesRepeat: [ done waitTimeoutSeconds: 20 ].
	self assert: errors isEmpty.
	self
		assert: (results collect: [ :each | each items asArray ]) asArray
		equals: ((0 to: 3) collect: [ :each | (each * 10 + 1 to: each * 10 + 10) asArray ])
				asArray.
	self
		assert: (starts collect: [ :each | each value ]) asArray
		equals: #(0 1 1 1).
	log := pageBuilder log.
	self assert: log size equals: 40.
	runs := 1.
	2
		to: log size
		do: [ :index | (log at: index) key = (log at: index - 1) key ifFalse: [ runs := runs + 1 ] ].
	self assert: runs equals: 4.
	^ results
]

{ #category : #filters }
GtLPaginationIteratorExamples >> pluggableDescriptorDescribesAFilterWeDoNotOwn [
	"A filter whose class we do not describe with Magritte, such as a GT search filter, gets a pluggable descriptor: its own parameter descriptions, a block that makes the filter and one that says its problem. The accessors of the descriptions read the values back from the filter when the condition is read, so a description that the filter cannot answer fails then, not on a later page"

	<gtExample>
	| descriptor condition wrongDescriptor |
	descriptor := (GtLPluggableSearchFilterDescriptor
			type: 'implements'
			comment: 'The method implements selector.'
			parameters: {MAStringDescription new
						label: 'Selector';
						accessor: #selector;
						beRequired}
			creator: [ :values | GtSearchImplementorsFilter selector: (values at: 'selector') asSymbol ])
			problem: [ :aFilter | aFilter selector isEmpty ifTrue: [ 'selector must not be blank.' ] ];
			yourself.
	self assert: descriptor signature equals: 'implements(selector: string)'.
	condition := descriptor
			conditionFrom: ((GtLObjectStorageConditionSpecification
					type: 'implements'
					parameters: {'selector' -> 'printOn:'} asDictionary)
					negate: true;
					yourself)
			at: 'filter/conditions/0'
			ifProblem: [ :aMessage | self error: aMessage ].
	self
		assert: condition filter
		equals: (GtSearchImplementorsFilter selector: #printOn:).
	self assert: condition searchFilter originalFilter == condition filter.
	self
		assert: condition displayString
		equals: 'NOT implements(selector: "printOn:")'.
	self
		assert: (descriptor
				conditionFrom: (GtLObjectStorageConditionSpecification
						type: 'implements'
						parameters: {'selector' -> ''} asDictionary)
				at: 'filter/conditions/0'
				ifProblem: [ :aMessage | aMessage ])
		equals: 'filter/conditions/0 (implements): selector must not be blank.'.
	wrongDescriptor := GtLPluggableSearchFilterDescriptor
			type: 'implements'
			comment: 'A description that the filter cannot answer.'
			parameters: {MAStringDescription new
						label: 'Not an accessor';
						accessor: #notAnAccessorOfTheFilter}
			creator: [ :values | GtSearchImplementorsFilter selector: #printOn: ].
	self
		assert: ([ wrongDescriptor
				conditionFrom: (GtLObjectStorageConditionSpecification
						type: 'implements'
						parameters: Dictionary new)
				at: 'filter/conditions/0'
				ifProblem: [ :aMessage | aMessage ] ]
				on: MessageNotUnderstood
				do: [ :anError | anError message selector ])
		equals: #notAnAccessorOfTheFilter.
	self assertObjectPhlowViewsFor: descriptor.
	self assertObjectPhlowViewsFor: condition.
	^ descriptor
]

{ #category : #robustness }
GtLPaginationIteratorExamples >> protoObjectDoesNotBreakTheListing [
	"The listing sends no message to a stored value outside an error handler and gets its class with a mirror primitive"

	<gtExample>
	| storage json |
	storage := self storageWith: 2.
	storage addNewObject: ProtoObject new.
	json := self listJson: storage arguments: Dictionary new.
	self assert: (json at: 'totalCount') equals: 3.
	self
		assert: ((json at: 'items') first at: 'objectClassName')
		equals: 'ProtoObject'.
	self
		assert: ((json at: 'items') first at: 'objectValueString')
		equals: 'an instance of ProtoObject'.
	self assert: ((json at: 'items') first at: 'reasonKind') equals: 'other'.
	json := self
			filtered: storage
			where: 'objectClassIs'
			is: {'className' -> 'ProtoObject'.
					'includeSubclasses' -> true} asDictionary.
	self assert: (json at: 'totalCount') equals: 3.
	json := self
			filtered: storage
			operator: 'and'
			conditions: {self
						condition: 'printStringContains'
						parameters: {'substring' -> 'item'} asDictionary.
					self
						condition: 'reasonContains'
						parameters: {'substring' -> 'reason'} asDictionary}.
	self assert: (json at: 'totalCount') equals: 2.
	^ json
]

{ #category : #storing }
GtLPaginationIteratorExamples >> reasonHoldsNoToolCall [
	"A reason that holds the tool call keeps the first page alive"

	<gtExample>
	| storage first storedObject reason |
	storage := self storageWith: 30.
	first := self
			listJson: storage
			arguments: {'pageSize' -> 5.
					'filter'
						-> {'operator' -> 'and'.
								'conditions'
									-> {self
												condition: 'printStringContains'
												parameters: {'substring' -> 'item'} asDictionary}} asDictionary}
					asDictionary.
	storedObject := storage storedObjectAt: (first at: 'iteratorId').
	reason := storedObject reason.
	self assert: reason class equals: GtLStoredObjectIteratorReason.
	self assert: (reason class allInstVarNames includes: #toolCall) not.
	self assert: reason provenanceToolCall isNil.
	self assert: reason toolName equals: 'listObjectStorage'.
	self
		assert: (NeoJSONReader fromString: (NeoJSONWriter toString: reason arguments))
		equals: reason arguments.
	self assert: (reason asReasonString beginsWith: 'listObjectStorage filter={').
	self assert: (reason asReasonString includesSubstring: '"substring":"item"').
	self assert: (reason asReasonString endsWith: ' pageSize=5').
	^ reason
]

{ #category : #'output settings' }
GtLPaginationIteratorExamples >> resultPageNullStandsForTheDefault [
	"A null value in getResultPage gives the default back for that page, such as no totalStringLimit"

	<gtExample>
	| storage first second |
	storage := self storageWithTextItems: 12.
	first := self
			list: storage
			pageSize: 4
			outputSettings: {'objectValueStringLimit' -> 20.
					'totalStringLimit' -> 150} asDictionary.
	self assert: (first at: 'nextOffset') equals: 1.
	second := self
			page: (first at: 'iteratorId')
			offset: 1
			outputSettings: {'objectValueStringLimit' -> nil.
					'totalStringLimit' -> nil} asDictionary
			in: storage.
	self
		assert: (second at: 'outputSettings')
		equals: {'objectValueStringLimit' -> 200.
				'reasonStringLimit' -> 600} asDictionary.
	self assert: (second includesKey: 'totalStringLimitReport') not.
	self assert: (second at: 'nextOffset') equals: 5.
	^ second
]

{ #category : #'output settings' }
GtLPaginationIteratorExamples >> resultPageOutputSettingsApplyToThatPageOnly [
	"The keys given replace those of the first call for that page, also as an integral float; the other keys keep the values of the first call, and the next page without outputSettings has those of the first call again"

	<gtExample>
	| storage first second third |
	storage := self storageWithTextItems: 12.
	first := self
			list: storage
			pageSize: 4
			outputSettings: {'objectValueStringLimit' -> 20} asDictionary.
	second := self
			page: (first at: 'iteratorId')
			offset: 4
			outputSettings: {'reasonStringLimit' -> 10.0} asDictionary
			in: storage.
	self
		assert: (second at: 'outputSettings')
		equals: {'objectValueStringLimit' -> 20.
				'reasonStringLimit' -> 10} asDictionary.
	self
		assert: ((second at: 'items') first at: 'reasonString')
		equals: 'rrrrrr[..]'.
	third := self
			pageJson: (first at: 'iteratorId')
			offset: 8
			in: storage.
	self
		assert: (third at: 'outputSettings')
		equals: {'objectValueStringLimit' -> 20.
				'reasonStringLimit' -> 600} asDictionary.
	self
		assert: ((third at: 'items') first at: 'reasonString')
		equals: (String new: 58 withAll: $r).
	self
		assert: (storage objectAt: (first at: 'iteratorId')) pageBuilder outputSettings
				reasonStringLimit
		equals: 600.
	^ second
]

{ #category : #filters }
GtLPaginationIteratorExamples >> searchFilterDescriptorsAreDeclaredByTheirFilters [
	"Each stored-object search filter declares its descriptor in a class-side method with <gtLlmSearchFilterDescriptor>, and its parameters as Magritte descriptions of its instances, as the tools do: the schema enum, the description and the reading follow. Two descriptors with one type are an error"

	<gtExample>
	| descriptors classDescriptor schema conditionSchema description |
	descriptors := GtLObjectStorageAgentFilter searchFilterDescriptors.
	self
		assert: descriptors typeNames
		equals: #('objectClassIs' 'printStringContains' 'reasonContains' 'reasonKindIs').
	self
		assert: (descriptors descriptors collect: [ :each | each searchFilterClass ])
		equals: {GtLSearchStoredObjectClassFilter.
				GtLSearchStoredObjectPrintStringFilter.
				GtLSearchStoredObjectReasonFilter.
				GtLSearchStoredObjectReasonKindFilter}.
	classDescriptor := descriptors
			descriptorOfType: 'objectClassIs'
			ifAbsent: [ nil ].
	self
		assert: (classDescriptor parameterDescriptions
				collect: [ :each | each accessor selector ])
		equals: #(#className #includeSubclasses).
	self
		assert: classDescriptor signature
		equals: 'objectClassIs(className: string, includeSubclasses?: boolean = false)'.
	self
		assert: ([ GtLSearchFilterDescriptors new
				descriptors: {descriptors descriptors first.
						descriptors descriptors first}.
			nil ] on: Error do: [ :anError | anError messageText ])
		equals: 'Duplicate condition types: objectClassIs'.
	schema := (GtLToolForObjectStorageList new parametersDescription
			asJsonSchemaDictionary at: 'properties') at: 'filter'.
	self
		assert: (schema at: 'required') asSortedCollection asArray
		equals: #('conditions' 'operator').
	self
		assert: (((schema at: 'properties') at: 'operator') at: 'enum') asArray
		equals: #('and' 'or').
	conditionSchema := ((schema at: 'properties') at: 'conditions') at: 'items'.
	self
		assert: (((conditionSchema at: 'properties') at: 'type') at: 'enum') asArray
		equals: descriptors typeNames.
	self
		assert: (((conditionSchema at: 'properties') at: 'parameters') at: 'type')
		equals: 'object'.
	description := GtLToolForObjectStorageList new description.
	descriptors descriptors
		do: [ :each | 
			self assert: (description includesSubstring: each signature).
			self assert: (description includesSubstring: each comment) ].
	self assertObjectPhlowViewsFor: descriptors.
	self assertObjectPhlowViewsFor: classDescriptor.
	^ descriptors
]

{ #category : #filters }
GtLPaginationIteratorExamples >> searchFiltersComposeLikeOtherGtSearchFilters [
	"&, | and not of stored-object search filters answer stored-object filters that keep the rule: an object that a filter cannot test, here a printString that fails, still matches through another branch of an or, and matches neither way under not, also over a composite. not not is the filter again; a value that is not a stored object matches nothing; a class that no longer exists has no instances. A plain GtSearchFilter on the right is tested as it is; on the left, & and | are GT's own. The print string is creation code that gives the filter back. In a stream of stored objects they answer a stored-object group"

	<gtExample>
	| storage fixture strings hello fixtureClass composite group |
	storage := self storageWith: 2.
	storage addNewObject: GtLPaginationFailingPrintFixture new.
	fixture := storage storedObjectsMostRecentFirst first.
	strings := GtLSearchStoredObjectClassFilter
			className: 'String'
			includeSubclasses: true.
	hello := GtLSearchStoredObjectPrintStringFilter substring: 'hello'.
	fixtureClass := GtLSearchStoredObjectClassFilter
			className: GtLPaginationFailingPrintFixture name.
	self
		assert: (self valuesMatching: hello not in: storage)
		equals: #('''item 2''' '''item 1''').
	self assert: (fixtureClass | hello matches: fixture).
	self assert: ((hello | strings) not matches: fixture) not.
	self assert: (hello not & strings not matches: fixture) not.
	self assert: ((hello & fixtureClass) not matches: fixture) not.
	self assert: ((hello & strings) not matches: fixture).
	self assert: ((hello & fixtureClass not) not matches: fixture).
	self assert: (strings not matches: fixture).
	self assert: ((strings & hello) not matches: 3) not.
	self assert: (strings matches: ProtoObject new) not.
	self assert: ((hello | GtSearchNullFilter new) not matches: fixture) not.
	self assert: (GtSearchNullFilter new | hello) class equals: GtSearchUnionFilter.
	self assert: hello not not equals: hello.
	self
		assert: ((GtLSearchStoredObjectClassFilter className: 'NoSuchClassXyz') matches: fixture)
				not.
	self
		assert: ((GtLSearchStoredObjectClassFilter className: 'NoSuchClassXyz') not
				matches: fixture).
	composite := strings & (hello | fixtureClass not).
	self
		assert: (Smalltalk compiler evaluate: composite printString)
		equals: composite.
	self
		assert: (Smalltalk compiler evaluate: composite printString) hash
		equals: composite hash.
	self assert: (composite = (strings & (hello | strings not))) not.
	group := strings & hello not
			applyInScope: storage storedObjectsMostRecentFirst asAsyncStream.
	self assert: group class equals: GtLAsyncSearchStoredObjectGroupStream.
	self assert: group toArray wait size equals: 2.
	self assertObjectPhlowViewsFor: group.
	^ group
]

{ #category : #examples }
GtLPaginationIteratorExamples >> setPagesFollowItsItemsView [
	"A Set has no at:: its pages walk it with do:, the order of its Items view (Collection>>#gtItemsFor: lists asOrderedCollection). Growing a Set rehashes it, so the order can change: the size changed too, and the pages warn"

	<gtExample>
	| set iterator pages |
	set := ((1 to: 30) collect: [ :each | 'item' , each printString ]) asSet.
	iterator := self iteratorOn: set.
	pages := (0 to: 29 by: 7)
			collect: [ :anOffset | iterator pageFromOffset: anOffset size: 7 ].
	self
		assert: (pages flatCollect: [ :each | each items ]) asArray
		equals: set asOrderedCollection asArray.
	self
		assert: (pages collect: [ :each | each nextOffset ]) asArray
		equals: #(7 14 21 28 nil).
	self assert: (pages allSatisfy: [ :each | each warning isNil ]).
	set addAll: (31 to: 200).
	self assert: (iterator pageFromOffset: 0 size: 7) warning notNil.
	^ pages
]

{ #category : #paging }
GtLPaginationIteratorExamples >> snapshotIsACopy [
	"Array>>#asArray answers the receiver: the snapshot is made with Array withAll:"

	<gtExample>
	| array iterator |
	array := #(1 2 3) copy.
	iterator := self iteratorOn: array asGtLPaginationSnapshot.
	array at: 1 put: 100.
	self assert: iterator paginationSource items ~~ array.
	self
		assert: (iterator pageFromOffset: 0 size: nil) items asArray
		equals: #(1 2 3).
	^ iterator
]

{ #category : #snapshot }
GtLPaginationIteratorExamples >> sourceChoosesHowItKeepsItsItems [
	"The page builder gets the items through GtLPaginationSource>>#itemsFromOffset:count:do:, so a source can keep them in its own form: this one keeps only their count"

	<gtExample>
	| iterator page |
	iterator := GtLPaginationIterator
			paginationSource: (GtLPaginationRangeSourceFixture new
					count: 1000000;
					yourself)
			pageBuilder: GtLPaginationPageBuilder new.
	page := iterator pageFromOffset: 999990 size: 20.
	self assert: page items asArray equals: (999991 to: 1000000) asArray.
	self assert: page nextOffset isNil.
	self assert: page totalCount equals: 1000000.
	self
		assert: iterator paginationSource class
		equals: GtLPaginationRangeSourceFixture.
	self assert: iterator position equals: 1000000.
	^ page
]

{ #category : #examples }
GtLPaginationIteratorExamples >> sourceReadsTheCollectionDirectly [
	"Without a snapshot, each page reads the collection as it is now. An item replaced in place keeps the size, so no page warns"

	<gtExample>
	| array iterator page |
	array := #(1 2 3) copy.
	iterator := self iteratorOn: array.
	self assert: iterator paginationSource collection == array.
	array at: 1 put: 100.
	page := iterator pageFromOffset: 0 size: nil.
	self assert: page items asArray equals: #(100 2 3).
	self assert: page warning isNil.
	^ page
]

{ #category : #snapshot }
GtLPaginationIteratorExamples >> sourcesHandOutItemsWithTheirOffsets [
	"A block that takes two arguments also gets the 0-based offset of each item, whatever form the source keeps its items in"

	<gtExample>
	| pairsOf set |
	pairsOf := [ :aSource :anOffset :aCount | 
		| pairs |
		pairs := OrderedCollection new.
		aSource asGtLPaginationSource
			itemsFromOffset: anOffset
			count: aCount
			do: [ :each :anItemOffset | pairs add: anItemOffset -> each ].
		pairs asArray ].
	self
		assert: (pairsOf
				value: #(#a #b #c #d #e) asGtLPaginationSnapshot
				value: 2
				value: 10)
		equals: {2 -> #c.
				3 -> #d.
				4 -> #e}.
	self
		assert: (pairsOf
				value: (GtLPaginationRangeSourceFixture new
						count: 100;
						yourself)
				value: 97
				value: 5)
		equals: {97 -> 98.
				98 -> 99.
				99 -> 100}.
	self
		assert: (pairsOf
				value: {#k -> 1} asDictionary
				value: 0
				value: 5)
		equals: {0 -> (#k -> 1)}.
	set := (1 to: 20) asSet.
	self
		assert: (pairsOf
				value: set
				value: 15
				value: 10)
		equals: ((16 to: 20)
				collect: [ :each | each - 1 -> (set asOrderedCollection at: each) ]) asArray.
	self
		assert: (pairsOf
				value: set
				value: 3
				value: 0) isEmpty.
	^ pairsOf
		value: set
		value: 0
		value: 20
]

{ #category : #filters }
GtLPaginationIteratorExamples >> specificationMadeInCodeMakesTheFilterOrTheFirstError [
	"Code writes a filter specification with conditions as the agents write them; it makes the filter or answers the first error, as for JSON, and its problem is that error, the iterator rule included. The unknown type and the parameters that are not a JSON object, which the schema refuses for agents, are errors too. The search filter of the filter is the GtSearchFilter of the conditions, and each condition keeps the specification it was read from"

	<gtExample>
	| spec specification filter |
	spec := [ :aType :someParameters | 
		GtLObjectStorageConditionSpecification
			type: aType
			parameters: someParameters asDictionary ].
	specification := GtLObjectStorageFilterSpecification
			operator: 'and'
			conditions: {spec
						value: 'objectClassIs'
						value: {'className' -> 'Collection'.
								'includeSubclasses' -> true}.
					(spec value: 'printStringContains' value: {'substring' -> 'x'})
						negate: true;
						yourself}.
	self assert: specification problem isNil.
	filter := specification filterIfProblem: [ :aMessage | self error: aMessage ].
	filter conditions
		with: specification conditions
		do: [ :aCondition :aSpecification | self assert: aCondition specification == aSpecification ].
	self
		assert: filter printString
		equals: 'Filter (objectClassIs(className: "Collection", includeSubclasses: true) AND NOT printStringContains(substring: "x"))'.
	self
		assert: filter searchFilter
		equals: (GtLSearchStoredObjectClassFilter
				className: 'Collection'
				includeSubclasses: true)
				& (GtLSearchStoredObjectPrintStringFilter substring: 'x') not.
	self
		assert: (filter jsonObject at: 'conditions') first
		equals: (OrderedDictionary new
				at: 'type' put: 'objectClassIs';
				at: 'parameters'
					put: (OrderedDictionary new
							at: 'className' put: 'Collection';
							at: 'includeSubclasses' put: true;
							yourself);
				at: 'negate' put: false;
				yourself).
	self assert: ((filter jsonObject at: 'conditions') second at: 'negate').
	self assertObjectPhlowViewsFor: filter.
	filter conditions do: [ :each | self assertObjectPhlowViewsFor: each ].
	self
		assert: (GtLObjectStorageFilterSpecification new
				conditions: {spec value: 'printStringContains' value: {'substring' -> ''}};
				filterIfProblem: [ :aMessage | aMessage ])
		equals: 'filter/conditions/0 (printStringContains): substring must not be blank.'.
	self
		assert: (GtLObjectStorageFilterSpecification new
				conditions: {spec value: 'reasonContains' value: {'substring' -> 5}};
				problem)
		equals: 'filter/conditions/0 (reasonContains): substring must be a string, not 5.'.
	self
		assert: (GtLObjectStorageFilterSpecification new
				conditions: {(spec value: 'reasonKindIs' value: {'kind' -> 'example'})
							negate: 'yes';
							yourself};
				problem)
		equals: 'filter/conditions/0/negate must be a boolean.'.
	self
		assert: (GtLObjectStorageFilterSpecification new
				conditions: {spec value: 'noSuchType' value: #()};
				problem)
		equals: 'filter/conditions/0/type: unknown condition type "noSuchType". The types are: objectClassIs, printStringContains, reasonContains, reasonKindIs.'.
	self
		assert: (GtLObjectStorageFilterSpecification new
				conditions: {GtLObjectStorageConditionSpecification type: 'reasonKindIs' parameters: #()};
				problem)
		equals: 'filter/conditions/0/parameters must be a JSON object.'.
	self
		assert: (GtLObjectStorageFilterSpecification new
				operator: 'xor';
				conditions: {spec value: 'reasonKindIs' value: {'kind' -> 'example'}};
				problem)
		equals: 'filter/operator must be one of and, or, not "xor".'.
	self
		assert: (GtLObjectStorageFilterSpecification new
				conditions: {spec value: 'reasonKindIs' value: {'kind' -> 'pagination'}};
				problem)
		equals: 'filter/conditions/0 (reasonKindIs): the iterators are left out unless includeIterators is true; give includeIterators: true to list them.'.
	^ filter
]

{ #category : #filters }
GtLPaginationIteratorExamples >> specificationShowsTheFilterArgumentAsWritten [
	"A filter specification read by the tool answers the filter argument as the agent wrote it, also when it describes no filter: a key left out stays out, such as negate. Its JSON view and those of its conditions show that argument"

	<gtExample>
	| argument specification |
	argument := '{"operator": "or", "conditions": [{"type": "objectClassIs", "parameters": {"className": "NoSuchClassXyz"}}, {"type": "printStringContains", "parameters": {"substring": "abc"}, "negate": true}]}'.
	specification := (GtLToolForObjectStorageList new parametersDescription
			readGenericDomainObjectsFrom: '{"filter": ' , argument , '}') at: 'filter'.
	self assert: specification problem notNil.
	self
		assert: (NeoJSONReader
				fromString: (NeoJSONWriter toString: specification argumentJsonObject))
		equals: (NeoJSONReader fromString: argument).
	self
		assert: (specification argumentJsonObject at: 'conditions') first keys asArray
		equals: #('type' 'parameters').
	self
		assert: GtLObjectStorageFilterSpecification new argumentJsonObject
		equals: OrderedDictionary new.
	self assertObjectPhlowViewsFor: specification.
	specification conditions do: [ :each | self assertObjectPhlowViewsFor: each ].
	^ specification
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> storageWith: aNumber [
	"A new storage with the strings 'item 1' to 'item <aNumber>', stored in this order"

	| storage |
	storage := GtLObjectStorage new.
	1
		to: aNumber
		do: [ :index | 
			storage
				addNewObject: 'item ' , index printString
				reason: (GtLStoredObjectStringReason text: 'reason ' , index printString) ].
	^ storage
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> storageWithTextItems: aCount [
	"aCount objects of 100 characters of strings each: an objectValueString of 42 (40 a's, quoted) and a reasonString of 58 (r's)"

	| storage |
	storage := GtLObjectStorage new.
	1
		to: aCount
		do: [ :index | 
			storage
				addNewObject: (String new: 40 withAll: $a)
				reason: (GtLStoredObjectStringReason text: (String new: 58 withAll: $r)) ].
	^ storage
]

{ #category : #accessing }
GtLPaginationIteratorExamples >> store: aCollection pageBuilder: aPageBuilder in: anObjectStorage [
	"Store an iterator on aCollection, as a tool does, and return its id"

	^ anObjectStorage
		addIterator: (GtLPaginationIterator paginationSource: aCollection pageBuilder: aPageBuilder)
		reason: (GtLStoredObjectIteratorReason toolName: 'test' arguments: Dictionary new)
]

{ #category : #filters }
GtLPaginationIteratorExamples >> storedIteratorKeepsTheConditionsAsRead [
	"The tool reads the conditions once: the stored iterator keeps them, each with the search filter it made, and getResultPage echoes them without reading the specifications again"

	<gtExample>
	| storage first filter next |
	storage := self storageWith: 30.
	first := self
			list: storage
			arguments: {'pageSize' -> 10.
					'filter'
						-> {'operator' -> 'and'.
								'conditions'
									-> {self
												condition: 'objectClassIs'
												parameters: {'className' -> ' ByteString '} asDictionary}}
								asDictionary} asDictionary.
	filter := (storage objectAt: first result targetObject iteratorId) pageBuilder
			filter.
	self
		assert: (filter conditions collect: [ :each | each class ]) asArray
		equals: {GtLAgentFilterCondition}.
	self
		assert: filter conditions first searchFilter
		equals: (GtLSearchStoredObjectClassFilter className: 'ByteString').
	next := self
			jsonOf: (self
					call: GtLToolForResultPage new
					arguments: {'iteratorId' -> first result targetObject iteratorId.
							'offset' -> 10} asDictionary
					storage: storage).
	self
		assert: (((next at: 'filter') at: 'conditions') first at: 'parameters')
		equals: {'className' -> 'ByteString'.
				'includeSubclasses' -> false} asDictionary.
	self assert: (next at: 'displayedCount') equals: 10.
	^ filter
]

{ #category : #tools }
GtLPaginationIteratorExamples >> toolSetsWithListObjectStorageHoldGetResultPage [
	<gtExample>
	| names |
	names := (GtLTools gt collect: [ :each | each name ]) asArray.
	self assert: (names includes: 'listObjectStorage').
	self assert: (names includes: 'getResultPage').
	self assert: names asSet size equals: names size.
	names := (GtLTools gtObjectsExecution collect: [ :each | each name ]) asArray.
	self assert: (names includes: 'getResultPage').
	^ names
]

{ #category : #'output settings' }
GtLPaginationIteratorExamples >> totalStringLimitLeavesOutTheStringsOfTheLastItems [
	"Items of 100 characters with a limit of 350: three fit; the fourth would not, so it and the items after it keep only their id, class and kind. All the items are in the page, and nextOffset points to the first without strings"

	<gtExample>
	| storage json items |
	storage := self storageWithTextItems: 10.
	json := self
			list: storage
			pageSize: 10
			outputSettings: {'totalStringLimit' -> 350} asDictionary.
	items := json at: 'items'.
	self assert: (json at: 'displayedCount') equals: 10.
	self assert: (json at: 'nextOffset') equals: 3.
	self assert: (json at: 'iteratorId') notNil.
	self assert: ((items first: 3) allSatisfy: [ :each | each size = 5 ]).
	self
		assert: ((items allButFirst: 3)
				allSatisfy: [ :each | 
					each keys asSortedCollection asArray
						= #('objectClassName' 'objectId' 'reasonKind') ]).
	self
		assert: (json at: 'totalStringLimitReport')
		equals: {'limit' -> 350.
				'neededCharacters' -> 1000.
				'returnedCharacters' -> 300.
				'omittedCount' -> 7} asDictionary.
	^ json
]

{ #category : #'output settings' }
GtLPaginationIteratorExamples >> totalStringLimitNeedsItemsWithStrings [
	"A page builder whose items have no strings, such as one made by code over numbers, says so when it is given a totalStringLimit"

	<gtExample>
	| builder message |
	builder := GtLPaginationPageBuilder new
			outputSettings: ((GtLObjectStorageOutputSettings new
					totalStringLimit: 100;
					yourself) resolvedWithWarningsDo: [ :aWarning |  ]);
			yourself.
	message := [ (GtLPaginationIterator
			paginationSource: (1 to: 30) asArray
			pageBuilder: builder) pageFromOffset: 0 size: 10.
		nil ] on: Error do: [ :anError | anError messageText ].
	self
		assert: (message beginsWith: 'A totalStringLimit needs page items with strings').
	^ message
]

{ #category : #errors }
GtLPaginationIteratorExamples >> unknownArgumentsAreRefused [
	"The argument validation refuses unknown arguments, so that a misplaced offset does not read as the first page; the error names the allowed keys and, for a key of the other tool, where it belongs"

	<gtExample>
	| storage json |
	storage := self storageWith: 25.
	json := self
			listJson: storage
			arguments: {'offset' -> 20.
					'iteratorId' -> 'abc'} asDictionary.
	self
		assert: (json at: 'errorMessage')
		equals: 'Unknown keys in the arguments of listObjectStorage: iteratorId, offset. The allowed keys are: filter, includeIterators, outputSettings, pageSize. For the next page, call getResultPage with the iteratorId of the first page and offset = its nextOffset.'.
	self assert: (json at: 'path') asArray equals: {nil}.
	self assert: storage size equals: 25.
	json := self
			jsonOf: (self
					call: GtLToolForResultPage new
					arguments: {'iteratorId' -> 'abc'.
							'offset' -> 0.
							'limit' -> 5} asDictionary
					storage: storage).
	self
		assert: (json at: 'errorMessage')
		equals: 'Unknown keys in the arguments of getResultPage: limit. The allowed keys are: iteratorId, offset, outputSettings, pageSize.'.
	json := self
			jsonOf: (self
					call: GtLToolForResultPage new
					arguments: {'objectId' -> 'abc'.
							'offset' -> 0} asDictionary
					storage: storage).
	self
		assert: (json at: 'errorMessage')
		equals: 'Unknown keys in the arguments of getResultPage: objectId. The allowed keys are: iteratorId, offset, outputSettings, pageSize. Pass the iteratorId of the first page as iteratorId.'.
	^ json
]

{ #category : #filters }
GtLPaginationIteratorExamples >> unknownClassIsAnError [
	"A typo must not read as: there is no such object. A trait has no instances, and includeSubclasses alone says nothing"

	<gtExample>
	| storage |
	storage := self mixedStorage.
	self
		assert: (self
				errorOf: storage
				where: 'objectClassIs'
				is: {'className' -> 'OrderedColection'} asDictionary)
		equals: 'filter/conditions/0 (objectClassIs): there is no class named OrderedColection.'.
	self
		assert: (self
				errorOf: storage
				where: 'objectClassIs'
				is: {'className' -> 'TComparable'.
						'includeSubclasses' -> true} asDictionary)
		equals: 'filter/conditions/0 (objectClassIs): TComparable is a trait; values are instances of classes. Give a class name.'.
	self
		assert: (self
				errorOf: storage
				where: 'objectClassIs'
				is: {'includeSubclasses' -> true} asDictionary)
		equals: 'filter/conditions/0 (objectClassIs): className is missing.'.
	^ storage
]

{ #category : #filters }
GtLPaginationIteratorExamples >> unknownFilterKeysAreRefused [
	"The argument validation refuses unknown keys, also in the conditions, with their path; the parameters are a JSON object of any keys for the schema, so the condition type refuses unknown ones. The old flat form gets its unknown key first, though it also misses the required keys"

	<gtExample>
	| storage json item |
	storage := self mixedStorage.
	item := self
			condition: 'printStringContains'
			parameters: {'substring' -> 'x'} asDictionary.
	json := self
			filtered: storage
			by: {'operator' -> 'and'.
					'conditions' -> {item}.
					'colour' -> 'red'} asDictionary.
	self
		assert: (json at: 'errorMessage')
		equals: 'Unknown keys in filter: colour. The allowed keys are: conditions, operator.'.
	json := self
			filtered: storage
			operator: 'or'
			conditions: {item.
					item copy
						at: 'not' put: true;
						yourself}.
	self
		assert: (json at: 'errorMessage')
		equals: 'Unknown keys in filter/conditions/1: not. The allowed keys are: negate, parameters, type.'.
	self assert: (json at: 'path') asArray equals: #('filter' 'conditions' 1).
	self
		assert: (self
				errorOf: storage
				where: 'printStringContains'
				is: {'value' -> 'x'} asDictionary)
		equals: 'Unknown keys in filter/conditions/0/parameters (printStringContains): value. The allowed keys are: substring.'.
	json := self filtered: storage by: {'className' -> 'Array'} asDictionary.
	self
		assert: (json at: 'errorMessage')
		equals: 'Unknown keys in filter: className. The allowed keys are: conditions, operator.'.
	self assert: storage size equals: 8.
	^ json
]

{ #category : #errors }
GtLPaginationIteratorExamples >> unknownIteratorId [
	"An id that the storage does not know is not found; the error says what to pass instead"

	<gtExample>
	| json |
	json := self
			pageJson: 'noSuchId'
			offset: 0
			in: GtLObjectStorage new.
	self
		assert: (json at: 'errorMessage')
		equals: 'noSuchId is not found: pass the iteratorId of the first page of a listing. An iterator that expired long ago is forgotten: call its tool again.'.
	self assert: (json at: 'missingObjectName') equals: 'noSuchId'.
	^ json
]

{ #category : #filters }
GtLPaginationIteratorExamples >> unknownReasonKindIsRefused [
	"There is no kind any: includeIterators: true lists the iterators with the other objects"

	<gtExample>
	| storage |
	storage := self mixedStorage.
	#('evaluations' 'any')
		do: [ :aKind | 
			self
				assert: (self
						errorOf: storage
						where: 'reasonKindIs'
						is: {'kind' -> aKind} asDictionary)
				equals: 'filter/conditions/0 (reasonKindIs): kind must be one of evaluation, example, refactoring, pagination, other, not "'
						, aKind , '".' ].
	^ storage
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> valuesMatching: aSearchFilter in: aStorage [
	"The printStrings of the stored objects that aSearchFilter matches, most recent first"

	^ ((aStorage storedObjectsMostRecentFirst
		select: [ :each | aSearchFilter matches: each ])
		collect: [ :each | each storedValuePrintStringLimitedTo: 100 ]) asArray
]

{ #category : #fixtures }
GtLPaginationIteratorExamples >> valuesOf: aJson [
	"The objectValueString of each item; nil for an object removed since the listing was made"

	^ (aJson at: 'items')
		collect: [ :each | each at: 'objectValueString' ifAbsent: [ nil ] ]
]

{ #category : #filters }
GtLPaginationIteratorExamples >> wrongFilterValuesAreRefused [
	"The schema checks the operator, the condition types and that parameters is an object; the tool checks the parameters and that there is a condition"

	<gtExample>
	| storage reasonKindExample |
	storage := self mixedStorage.
	reasonKindExample := self
			condition: 'reasonKindIs'
			parameters: {'kind' -> 'example'} asDictionary.
	self
		assert: ((self
				filtered: storage
				operator: 'xor'
				conditions: {reasonKindExample}) at: 'errorMessage')
		equals: '@[filter/operator] "xor" not part of enum ["and","or"]'.
	self
		assert: ((self
				filtered: storage
				where: 'printStringContain'
				is: {'substring' -> 'x'} asDictionary) at: 'errorMessage')
		equals: '@[filter/conditions/0/type] "printStringContain" not part of enum ["objectClassIs","printStringContains","reasonContains","reasonKindIs"]'.
	self
		assert: ((self
				filtered: storage
				operator: 'and'
				conditions: {self condition: 'printStringContains' parameters: 'x'})
				at: 'errorMessage')
		equals: '@[filter/conditions/0/parameters] object expected'.
	self
		assert: (self
				errorOf: storage
				where: 'objectClassIs'
				is: {'className' -> 'Array'.
						'includeSubclasses' -> 'yes'} asDictionary)
		equals: 'filter/conditions/0 (objectClassIs): includeSubclasses must be a boolean, not "yes".'.
	self
		assert: ((self
				filtered: storage
				operator: 'and'
				conditions: #()) at: 'errorMessage')
		equals: 'filter/conditions must have at least one condition.'.
	self assert: storage size equals: 8.
	^ storage
]

{ #category : #'output settings' }
GtLPaginationIteratorExamples >> wrongOutputSettingsAreRefused [
	"The schema checks the outputSettings of the first call, also refusing null; getResultPage, whose outputSettings can have the keys of any tool, checks them against those of the iterator. A refused call stores and changes nothing"

	<gtExample>
	| storage first json |
	storage := self storageWithTextItems: 25.
	json := self
			list: storage
			pageSize: 20
			outputSettings: {'maxReasonChars' -> 2000} asDictionary.
	self
		assert: (json at: 'errorMessage')
		equals: 'Unknown keys in outputSettings: maxReasonChars. The allowed keys are: objectValueStringLimit, reasonStringLimit, totalStringLimit.'.
	json := self
			list: storage
			pageSize: 20
			outputSettings: {'reasonStringLimit' -> 'long'} asDictionary.
	self
		assert: (json at: 'path') asArray
		equals: #('outputSettings' 'reasonStringLimit').
	json := self
			list: storage
			pageSize: 20
			outputSettings: {'totalStringLimit' -> nil} asDictionary.
	self
		assert: (json at: 'path') asArray
		equals: #('outputSettings' 'totalStringLimit').
	json := self
			list: storage
			pageSize: 20
			outputSettings: {'totalStringLimit' -> 50} asDictionary.
	self assert: ((json at: 'errorMessage') includesSubstring: 'minimum').
	self assert: storage size equals: 25.
	first := self
			list: storage
			pageSize: 20
			outputSettings: Dictionary new.
	json := self
			page: (first at: 'iteratorId')
			offset: 20
			outputSettings: {'maxReasonChars' -> 2000} asDictionary
			in: storage.
	self
		assert: (json at: 'errorMessage')
		equals: 'Unknown keys in outputSettings of listObjectStorage: maxReasonChars. The allowed keys are: objectValueStringLimit, reasonStringLimit, totalStringLimit.'.
	json := self
			page: (first at: 'iteratorId')
			offset: 20
			outputSettings: {'reasonStringLimit' -> 'long'} asDictionary
			in: storage.
	self
		assert: (json at: 'errorMessage')
		equals: 'outputSettings reasonStringLimit must be an integer, not ''long''.'.
	json := self
			page: (first at: 'iteratorId')
			offset: 20
			outputSettings: {'totalStringLimit' -> 50} asDictionary
			in: storage.
	self
		assert: (json at: 'errorMessage')
		equals: 'outputSettings totalStringLimit must be at least 100, not 50.'.
	json := self
			jsonOf: (self
					call: GtLToolForResultPage new
					arguments: {'iteratorId' -> (first at: 'iteratorId').
							'offset' -> 20.
							'outputSettings' -> 'long'} asDictionary
					storage: storage).
	self assert: (json at: 'path') asArray equals: #('outputSettings').
	self assert: storage size equals: 26.
	self assert: (storage objectAt: (first at: 'iteratorId')) pagesServed equals: 1.
	^ json
]

{ #category : #'output settings' }
GtLPaginationIteratorExamples >> zeroLimitLeavesAStringOut [
	<gtExample>
	| storage json |
	storage := self storageWithTextItems: 3.
	json := self
			list: storage
			pageSize: 20
			outputSettings: {'objectValueStringLimit' -> 0} asDictionary.
	self
		assert: ((json at: 'items')
				noneSatisfy: [ :each | each includesKey: 'objectValueString' ]).
	self assert: (self itemsWithStrings: json) size equals: 3.
	self
		assert: ((json at: 'outputSettings') at: 'objectValueStringLimit')
		equals: 0.
	self assert: (json includesKey: 'totalStringLimitReport') not.
	^ json
]
