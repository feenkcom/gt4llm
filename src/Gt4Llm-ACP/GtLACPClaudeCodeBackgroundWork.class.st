"
I follow Claude Code's background tasks during one prompt turn, from the raw SDK messages that claude-agent-acp forwards (background_tasks_changed, task_notification, session_state_changed and the results of task notifications).

When the agent ends the turn with end_turn while I have tasks or follow-up runs, the turn waits instead of completing ({{gtClass:GtLACPSessionWaitingForBackgroundWorkState}}). It completes once I am no longer busy: Claude Code's last list of background tasks has no task that is not ambient, no follow-up run of a finished task or its output is pending, and Claude Code's own state is neither running nor requires_action.
"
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
GtLACPClaudeCodeBackgroundWork >> gtBusyFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Busy';
		priority: 1;
		question: 'Does this background work keep the turn waiting, and what keeps it busy?';
		items: [ {'Busy' -> self isBusy.
				'Listed tasks (not ambient)' -> tasks size.
				'Follow-up runs pending' -> followUpRuns size.
				'Follow-up output pending' -> hasFollowUpOutput.
				'Claude Code state' -> foregroundState} ];
		column: 'Background work' text: #key;
		column: 'Value' text: [ :entry | self viewTextOf: entry value ]
]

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
