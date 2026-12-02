"
I am the plan of a refactoring: what the previewRefactoring and previewRewrite tools compute without applying it. I hold a namespace with the RB changes of the refactoring and all their descriptions ({{gtClass:GtLRefactoringChange}}). These tools store me in the object storage and give my objectId in their response, so that the applyRefactoring tool can apply me.

I can be large, so the tools do not answer me: they answer a {{gtClass:GtLRefactoringPreviewReport}} of me ({{gtMethod:GtLRefactoringPreview>>#reportFor:}}), built for the display options of the call. When my refactoring names groups ({{gtMethod:GtLRefactoringPreview>>#changeGroupNames}}), as a class rename or a rewrite does, the reports list my changes in these groups, each limited and present also when empty; otherwise they list them one by one. My own views show all my changes; {{gtMethod:GtLRefactoringPreview>>#gtReportFor:}} shows a report with the default display options.

My RB changes hold the whole new source of each method, class and snippet they target, computed when I was previewed. So I keep a snapshot of these targets taken then ({{gtMethod:GtLRefactoringPreview>>#snapshotAtPreview}}): {{gtMethod:GtLRefactoringPreview>>#applyIfOutdated:}} compares it with the targets as they are right before applying, and applies nothing when they changed, as applying would overwrite these changes. Code added after the preview that my refactoring would also change is not one of my targets, so it is not checked.

{{gtMethod:GtLRefactoringPreview>>#apply}} applies the changes and answers a {{gtClass:GtLRefactoringResult}} describing what changed; I keep it as my `result`, and my views show its changes once I am applied (the RB changes no longer show a diff after being applied).
"
Class {
	#name : #GtLRefactoringPreview,
	#superclass : #Object,
	#instVars : [
		'namespace',
		'objectId',
		'changes',
		'applied',
		'result',
		'refactoringName',
		'refactoringDescription',
		'changeGroupNames',
		'snapshotAtPreview'
	],
	#category : #Gt4LlmCore
}

{ #category : #'instance creation' }
GtLRefactoringPreview class >> namespace: aNamespace [
	^self new initializeNamespace: aNamespace
]

{ #category : #'instance creation' }
GtLRefactoringPreview class >> namespace: aNamespace refactoringName: aNameString refactoringDescription: aDescriptionString [
	^ self new
		initializeNamespace: aNamespace
		refactoringName: aNameString
		refactoringDescription: aDescriptionString
]

{ #category : #'instance creation' }
GtLRefactoringPreview class >> namespace: aNamespace refactoringName: aNameString refactoringDescription: aDescriptionString changeGroupNames: anArray [
	"Return a preview that lists its changes in the groups named in anArray, or one by one when anArray is empty"

	^ (self
		namespace: aNamespace
		refactoringName: aNameString
		refactoringDescription: aDescriptionString)
		changeGroupNames: anArray;
		yourself
]

{ #category : #accessing }
GtLRefactoringPreview >> applicationStatus [
	"Return 'not applied', 'applied' or 'failed' (when applying raised an error after applying some of the changes, or failed before its result could be built)"

	applied ifFalse: [ ^ 'not applied' ].
	^ result ifNil: [ 'failed' ] ifNotNil: [ :aResult | aResult status ]
]

{ #category : #applying }
GtLRefactoringPreview >> apply [
	"Apply the previewed changes and answer a GtLRefactoringResult. Signal an error, without applying anything, when I am outdated (see #applyIfOutdated:)"

	^ self
		applyIfOutdated: [ :anOutdatedPreview | self error: anOutdatedPreview messageText ]
]

{ #category : #applying }
GtLRefactoringPreview >> applyIfOutdated: aBlock [
	"Apply the previewed changes and answer a GtLRefactoringResult, or answer the value of aBlock with a GtLPreviewIsOutdatedDomainObject when the methods, classes or snippets that my changes target changed since I was previewed. My changes hold the whole new source of each target, so applying them would overwrite these changes: nothing is applied and I stay not applied.
	The check uses the snapshot that applying takes anyway, right before performing the changes. Code added since the preview that my refactoring would also change, such as a new sender of a renamed method, is not one of my targets: it is not checked"

	| targets before outdatedChanges |
	targets := GtLRefactoringChangeTargets forChange: namespace changes.
	before := targets snapshotBeforeChanges.
	outdatedChanges := self changesSincePreviewIn: targets now: before.
	outdatedChanges
		ifNotEmpty: [ ^ aBlock
				value: (GtLPreviewIsOutdatedDomainObject
						previewObjectId: objectId
						changeResults: outdatedChanges) ].
	^ self applyTargets: targets before: before
]

{ #category : #private }
GtLRefactoringPreview >> applyTargets: aChangeTargets before: aSnapshot [
	"Apply the previewed changes; aSnapshot is the snapshot of aChangeTargets taken before.
	The methods, classes and Lepiter snippets affected by the changes are snapshotted after applying them too, so that the result describes what changed with GtLCodeChangeResult and GtLLepiterSnippetChangeResult objects. Each of my changes (GtLRefactoringChange) is then linked to the change result it led to, since the RB changes can no longer compute their diffs once the image contains them; a Le change is linked to the result of its own snippet, by identity.
	If applying the changes or describing them raises an error, the result is marked as failed and holds the first frozen exception. The code results, the Lepiter results and the links are built in separate steps, so that an error in one step does not lose what the others describe.
	I count as applied from the moment the changes start to be performed, also if something fails afterwards: applying me again would apply again the changes already made"

	| undo after exception builder results lepiterResults recordError |
	recordError := [ :anError | exception ifNil: [ exception := GtLExceptionDomainObject freeze: anError ] ].
	applied := true.
	[ undo := GtRefactoryChangeManager instance
			performChangeReturningUndo: namespace changes ]
		on: Error
		do: [ :anError | 
			recordError value: anError.
			anError return: nil ].
	[ after := aChangeTargets snapshotAfterChanges.
	builder := GtLRefactoringCodeChangesBuilder
			targets: aChangeTargets
			before: aSnapshot
			after: after.
	results := builder build ]
		on: Error
		do: [ :anError | 
			recordError value: anError.
			anError return: nil ].
	builder
		ifNotNil: [ [ lepiterResults := builder buildLepiterChangeResults ]
				on: Error
				do: [ :anError | 
					recordError value: anError.
					anError return: nil ] ].
	[ changes
		do: [ :each | 
			each
				markAppliedWithCodeChangeResults: (results ifNil: [ #() ])
				lepiterChangeResultsBySnippet: (builder
						ifNil: [ IdentityDictionary new ]
						ifNotNil: [ :aBuilder | aBuilder lepiterChangeResultsBySnippet ]) ] ]
		on: Error
		do: [ :anError | 
			recordError value: anError.
			anError return: nil ].
	^ result := GtLRefactoringResult
			preview: self
			undoChange: undo
			codeChangeResults: (results ifNil: [ #() ])
			lepiterChangeResults: (lepiterResults ifNil: [ #() ])
			exception: exception
]

{ #category : #accessing }
GtLRefactoringPreview >> changeEntries [
	"Return the entries that list my changes in the groups of a report"

	^ changes collect: [ :each | each asChangeEntry ]
]

{ #category : #accessing }
GtLRefactoringPreview >> changeGroupNames [
	"Return the names of the groups in which my report lists my changes, each also when it is empty: the kinds of changes my refactoring covers. Without names, my changes are listed one by one"

	^ changeGroupNames ifNil: [ #() ]
]

{ #category : #accessing }
GtLRefactoringPreview >> changeGroupNames: anArray [
	changeGroupNames := anArray
]

{ #category : #accessing }
GtLRefactoringPreview >> changes [
	^changes
]

{ #category : #accessing }
GtLRefactoringPreview >> changesCount [
	^changes size
]

{ #category : #applying }
GtLRefactoringPreview >> changesSincePreviewIn: aChangeTargets now: aSnapshot [
	"Return the code and Lepiter change results between my snapshot at preview time and aSnapshot of the same targets, empty when nothing changed.
	A preview made before I kept a snapshot has none: it is not checked"

	| builder |
	snapshotAtPreview ifNil: [ ^ #() ].
	builder := GtLRefactoringCodeChangesBuilder
			targets: aChangeTargets
			before: snapshotAtPreview
			after: aSnapshot.
	^ builder build , builder buildLepiterChangeResults
]

{ #category : #accessing }
GtLRefactoringPreview >> groupsChanges [
	"Return whether my changes are listed in groups, each limited, instead of one by one"

	^ self changeGroupNames notEmpty
]

{ #category : #views }
GtLRefactoringPreview >> gtChangesFor: aView [
	"Before applying, the RB changes of the namespace show their diffs against the image.
	Once applied, they would compute their diffs against the already changed image and show nothing,
	so the view is then replaced by #gtCodeChangesFor:"

	<gtView>
	<gtLlmView>
	result ifNotNil: [ ^ aView empty ].
	^ aView forward
		title: 'Diff';
		priority: 3;
		object: [ self namespace ];
		view: #gtApplyingChangesFor:;
		actionButtonIcon: BrGlamorousVectorIcons inspect
			tooltip: 'Inspect preview object'
			action: [ :aButton | aButton phlow spawnObject: self ]
]

{ #category : #views }
GtLRefactoringPreview >> gtCodeChangesFor: aView [
	"Once the preview is applied, the code changes (GtLCodeChangeResult) of its result describe what changed in the image"

	<gtView>
	<gtLlmView>
	result ifNil: [ ^ aView empty ].
	^ aView forward
		title: 'Code changes';
		priority: 1;
		object: [ result ];
		view: #gtChangesFor:;
		actionButtonIcon: BrGlamorousVectorIcons inspect
			tooltip: 'Inspect the result'
			action: [ :aButton | aButton phlow spawnObject: result ]
]

{ #category : #views }
GtLRefactoringPreview >> gtNewSourcesFor: aView [
	"The code or text that each change introduces, also when the response does not list it"

	<gtView>
	<gtLlmView>
	^ aView columnedList
		title: 'New sources';
		priority: 4;
		items: [ changes select: [ :each | each hasNewSource ] ];
		column: 'Kind'
			text: [ :each | each kind ifNil: [ '' ] ]
			width: 160;
		column: 'Target'
			text: [ :each | each gtViewChangeTarget ifNil: [ '' ] ]
			width: 300;
		column: 'New source' text: [ :each | each newSource ];
		send: [ :each | each ]
]

{ #category : #views }
GtLRefactoringPreview >> gtRefactoringChangesFor: aView [
	"The refactoring changes (GtLRefactoringChange), one per basic RB change of the namespace"

	<gtView>
	<gtLlmView>
	^ aView columnedList
		title: 'Refactoring changes';
		priority: 2;
		items: [ changes ];
		column: 'Kind'
			text: [ :each | each kind ifNil: [ '' ] ]
			width: 160;
		column: 'Target' text: [ :each | each gtViewChangeTarget ifNil: [ '' ] ];
		column: 'Description' text: [ :each | each changeDescription ifNil: [ '' ] ];
		send: [ :each | each ];
		actionButtonIcon: BrGlamorousVectorIcons inspect
			tooltip: 'Inspect preview object'
			action: [ :aButton | aButton phlow spawnObject: self ]
]

{ #category : #views }
GtLRefactoringPreview >> gtReportFor: aView [
	"What a report with the default display options lists of me"

	<gtView>
	^ aView forward
		title: 'Report';
		priority: 5;
		object: [ self report ];
		view: #gtJsonFor:;
		actionButtonIcon: BrGlamorousVectorIcons inspect
			tooltip: 'Inspect the report'
			action: [ :aButton | aButton phlow spawnObject: self report ]
]

{ #category : #initialization }
GtLRefactoringPreview >> initializeNamespace: aNamespace [
	"Describe each basic change, and the changes nested in a class rename.
	A class whose definition changes because it names a renamed class is left out when it is renamed itself: its own rename describes it.
	Snapshot the targets of the changes, so that applying me can tell whether they changed since"

	| allChanges renamedNames |
	namespace := aNamespace.
	applied := false.
	allChanges := aNamespace changes gtBasicChanges
			flatCollect: [ :each | each gtLlmPreviewChanges ].
	renamedNames := (aNamespace changes gtBasicChanges
			select: [ :each | each isKindOf: RBRenameClassChange ])
			collect: [ :each | each oldName asString ].
	changes := (allChanges
			reject: [ :each | 
				(each change isKindOf: GtLRefactoringDefinitionChange)
					and: [ renamedNames includes: each change gtLlmChangeTarget asString ] ])
			asArray.
	snapshotAtPreview := (GtLRefactoringChangeTargets forChange: aNamespace changes)
			snapshotBeforeChanges
]

{ #category : #initialization }
GtLRefactoringPreview >> initializeNamespace: aNamespace refactoringName: aNameString refactoringDescription: aDescriptionString [
	self initializeNamespace: aNamespace.
	refactoringName := aNameString.
	refactoringDescription := aDescriptionString
]

{ #category : #testing }
GtLRefactoringPreview >> isApplied [
	"Return whether I was applied, also when applying me failed"

	^ applied
]

{ #category : #accessing }
GtLRefactoringPreview >> namespace [
	^namespace
]

{ #category : #accessing }
GtLRefactoringPreview >> objectId [
	^objectId
]

{ #category : #accessing }
GtLRefactoringPreview >> objectId: aString [
	objectId := aString
]

{ #category : #printing }
GtLRefactoringPreview >> printOn: aStream [
	super printOn: aStream.
	aStream
		parenthesize: [ refactoringName
				ifNotNil: [ :aName | 
					aStream
						nextPutAll: aName;
						nextPutAll: ': ' ].
			aStream
				print: self changesCount;
				nextPutAll: (self changesCount = 1 ifTrue: [ ' change' ] ifFalse: [ ' changes' ]);
				nextPutAll: ', ';
				nextPutAll: self applicationStatus ]
]

{ #category : #accessing }
GtLRefactoringPreview >> refactoringDescription [
	"Return a description of the previewed refactoring with its parameters, such as 'Push up method foo from MySubclass to MySuperclass', or nil if unknown"

	^ refactoringDescription
]

{ #category : #accessing }
GtLRefactoringPreview >> refactoringName [
	"Return a short name of the previewed refactoring, such as 'Push up method' or 'Rewrite', or nil if unknown"

	^ refactoringName
]

{ #category : #accessing }
GtLRefactoringPreview >> report [
	"Return a report of my changes with the default display options, as my view shows it"

	^ self reportFor: GtLRefactoringDisplayOptions new
]

{ #category : #accessing }
GtLRefactoringPreview >> reportFor: aDisplayOptions [
	"Return a report of my changes built for the display options of a tool call"

	^ GtLRefactoringPreviewReport refactoring: self displayOptions: aDisplayOptions
]

{ #category : #accessing }
GtLRefactoringPreview >> result [
	"Return the GtLRefactoringResult of applying me, or nil while I am not applied"

	^ result
]

{ #category : #accessing }
GtLRefactoringPreview >> snapshotAtPreview [
	"Return the snapshot of the methods, classes and snippets that my changes target, taken when I was previewed"

	^ snapshotAtPreview
]
