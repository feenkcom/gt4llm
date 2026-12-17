Class {
	#name : #GtLACPClaudeCodeBackgroundWork,
	#superclass : #GtLACPObject,
	#instVars : [
		'tasks',
		'followUpRuns',
		'foregroundState',
		'hasFollowUpOutput',
		'finishingFollowUp'
	],
	#category : #'Gt4Llm-ACP-Core'
}

{ #category : #views }
GtLACPClaudeCodeBackgroundWork >> gtTasksFor: aView [
	<gtView>
	tasks ifNil: [ ^ aView empty ].
	^ aView columnedList
		title: 'Tasks';
		items: [ tasks associations ];
		column: 'Key' text: [ :each | each key gtDisplayString ] width: 100;
		column: 'Value' text: [ :each | each value gtDisplayString ];
		send: [ :each | each value ]
]

{ #category : #testing }
GtLACPClaudeCodeBackgroundWork >> hasBackgroundWork [
	^ tasks notEmpty or: [ followUpRuns notEmpty ]
]

{ #category : #testing }
GtLACPClaudeCodeBackgroundWork >> hasRunningTasks [
	^ tasks notEmpty
]

{ #category : #initialization }
GtLACPClaudeCodeBackgroundWork >> initialize [
	super initialize.
	tasks := Dictionary new.
	followUpRuns := Set new.
	hasFollowUpOutput := false.
	finishingFollowUp := false
]

{ #category : #testing }
GtLACPClaudeCodeBackgroundWork >> isBusy [
	^ self hasBackgroundWork
		or: [ hasFollowUpOutput
				or: [ #('running' 'requires_action') includes: foregroundState ] ]
]

{ #category : #updating }
GtLACPClaudeCodeBackgroundWork >> noteFollowUpOutput [
	finishingFollowUp ifFalse: [ hasFollowUpOutput := true ]
]

{ #category : #updating }
GtLACPClaudeCodeBackgroundWork >> receiveResult: aDictionary [
	| origin run |
	origin := aDictionary at: 'origin' ifAbsent: [ ^ self ].
	(origin at: 'kind' ifAbsent: [ nil ]) = 'task-notification' ifFalse: [ ^ self ].
	run := origin at: 'runId' ifAbsent: [ nil ].
	(followUpRuns includes: run)
		ifTrue: [ followUpRuns remove: run ]
		ifFalse: [ (followUpRuns isEmpty and: [ hasFollowUpOutput ]) ifFalse: [ ^ self ] ].
	((aDictionary at: 'num_turns' ifAbsent: [ 0 ]) > 0
		or: [ (aDictionary at: 'is_error' ifAbsent: [ false ]) == true ])
		ifFalse: [ hasFollowUpOutput := true.
			^ self ].
	finishingFollowUp := true.
	hasFollowUpOutput := false.
	foregroundState := 'idle'
]

{ #category : #updating }
GtLACPClaudeCodeBackgroundWork >> receiveSDKMessage: aDictionary [
	| subtype |
	(aDictionary at: 'type' ifAbsent: [ nil ]) = 'result'
		ifTrue: [ ^ self receiveResult: aDictionary ].
	subtype := aDictionary at: 'subtype' ifAbsent: [ nil ].
	subtype = 'background_tasks_changed'
		ifTrue: [ ^ self updateTasks: (aDictionary at: 'tasks') ].
	subtype = 'task_notification'
		ifTrue: [ ^ self receiveTaskNotification: aDictionary ].
	subtype = 'session_state_changed'
		ifTrue: [ self updateForegroundState: (aDictionary at: 'state') ]
]

{ #category : #updating }
GtLACPClaudeCodeBackgroundWork >> receiveTaskNotification: aDictionary [
	| task run snapshotRun |
	(#('completed' 'failed') includes: (aDictionary at: 'status' ifAbsent: [ nil ]))
		ifFalse: [ ^ self ].
	(aDictionary at: 'reason' ifAbsent: [ nil ]) ifNotNil: [ ^ self ].
	task := tasks
			at: (aDictionary at: 'task_id' ifAbsent: [ nil ])
			ifAbsent: [ ^ self ].
	run := aDictionary at: 'run_id' ifAbsent: [ nil ].
	run ifNil: [ ^ self ].
	snapshotRun := task at: 'run_id' ifAbsent: [ nil ].
	(snapshotRun isNil or: [ snapshotRun = run ]) ifTrue: [ followUpRuns add: run ]
]

{ #category : #updating }
GtLACPClaudeCodeBackgroundWork >> updateForegroundState: aString [
	foregroundState := aString.
	aString = 'idle'
		ifTrue: [ hasFollowUpOutput := false.
			followUpRuns removeAll ]
		ifFalse: [ finishingFollowUp := false ]
]

{ #category : #updating }
GtLACPClaudeCodeBackgroundWork >> updateTasks: aCollection [
	tasks := Dictionary new.
	aCollection
		do: [ :task | 
			(task at: 'ambient' ifAbsent: [ false ]) == true
				ifFalse: [ task at: 'task_id' ifPresent: [ :taskId | tasks at: taskId put: task ] ] ]
]
