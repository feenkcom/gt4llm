"
I exercise how a Claude Code session waits for background tasks before a turn completes: tasks and follow-up runs reported through raw SDK messages keep the turn waiting, ambient tasks never start the wait, and idle reports, closing and a lost connection end it. The session runs on a memory transport that answers as claude-agent-acp.
"
Class {
	#name : #GtLACPBackgroundWorkExamples,
	#superclass : #Object,
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #examples }
GtLACPBackgroundWorkExamples >> ambientTaskDoesNotDelayForegroundReply [
	<gtExample>
	| session turn |
	session := self session.
	turn := session prompt: 'Answer immediately.'.
	self
		sendSDKMessage: {'type' -> 'system'.
				'subtype' -> 'background_tasks_changed'.
				'tasks'
					-> {{'task_id' -> 'ambient'.
								'task_type' -> 'local_bash'.
								'description' -> 'Ongoing monitoring'.
								'ambient' -> true} asDictionary}} asDictionary
		to: session.
	self
		sendReply: 'Done.'
		id: 'answer'
		to: session.
	self endPrompt: turn.
	self assert: session isReady.
	self assert: turn isCompleted.
	self assert: turn finalMessage text equals: 'Done.'.
	self assert: (self hasFinalReplyIn: turn).
	^ session
]

{ #category : #private }
GtLACPBackgroundWorkExamples >> assertWaiting: aTurn [
	| session |
	session := aTurn session.
	self assert: session isWaitingForBackgroundWork.
	self assert: session isReady not.
	self assert: session canPrompt not.
	self assert: aTurn isWaitingForBackgroundWork.
	self assert: aTurn isActive.
	self assert: aTurn finalMessage isNil.
	self assert: (self hasFinalReplyIn: aTurn) not
]

{ #category : #examples }
GtLACPBackgroundWorkExamples >> backgroundWorkDelaysReadyAndFinalReply [
	<gtExample>
	| session turn |
	session := self sessionWaitingForBackgroundWork.
	turn := session currentTurn.
	self sendState: 'idle' to: session.
	self sendTasks: #('second') to: session.
	self assertWaiting: turn.

	self sendTaskNotification: 'second' to: session.
	self sendTasks: #() to: session.
	self assertWaiting: turn.
	self sendState: 'running' to: session.
	self
		sendFollowUpResult: 0
		forTask: 'second'
		to: session.
	self assertWaiting: turn.

	self
		sendReply: 'Both commands '
		id: 'completion'
		to: session.
	self
		sendReply: 'have finished.'
		id: 'completion'
		to: session.
	self assertWaiting: turn.
	self
		sendFollowUpResult: 1
		forTask: 'second'
		to: session.
	self sendFollowUpUsageForTask: 'second' to: session.
	self sendState: 'idle' to: session.
	turn waitForSeconds: 3.

	self assert: session isReady.
	self assert: session canPrompt.
	self assert: turn isCompleted.
	self assert: turn finishedAt isNotNil.
	self assert: turn finalMessage text equals: 'Both commands have finished.'.
	self assert: turn workActivity last text equals: 'Both commands are running.'.
	self assert: (self hasFinalReplyIn: turn).
	^ session
]

{ #category : #examples }
GtLACPBackgroundWorkExamples >> backgroundWorkViewSaysWhyTheTurnWaits [
	"While a turn waits for two background tasks, the Busy view of its background work says that it is busy and why, in words: yes or no, and Claude Code's state without quotes."

	<gtExample>
	| session work result rows |
	session := self sessionWaitingForBackgroundWork.
	work := session currentTurn claudeBackgroundWork.
	result := GtPhlowViewTester new testView: (work gtBusyFor: GtPhlowView empty).
	self assert: result isOk.
	rows := (result phlowElement query // BrColumnedList) anyOne items asArray.
	self
		assert: rows
		equals: {'Busy' -> true.
				'Listed tasks (not ambient)' -> 2.
				'Follow-up runs pending' -> 0.
				'Follow-up output pending' -> false.
				'Claude Code state' -> 'running'}.
	self
		assert: ((result phlowElement query // BrLabel) all
				collect: [ :each | each text asString ]) asArray
		equals: #('Background work' 'Value' 'Busy' 'yes' 'Listed tasks (not ambient)' '2' 'Follow-up runs pending' '0' 'Follow-up output pending' 'no' 'Claude Code state' 'running').
	^ work
]

{ #category : #examples }
GtLACPBackgroundWorkExamples >> batchedTaskNotificationsWaitForTheSharedReply [
	<gtExample>
	| session turn |
	session := self session.
	turn := session prompt: 'Run two commands and send one completion message.'.
	self sendState: 'running' to: session.
	self sendTasks: #('first' 'second') to: session.
	self
		sendReply: 'Both commands are running.'
		id: 'launch'
		to: session.
	self endPrompt: turn.
	self sendState: 'idle' to: session.
	self sendTaskNotification: 'first' to: session.
	self sendTaskNotification: 'second' to: session.
	self sendTasks: #() to: session.
	self
		sendFollowUpResult: 0
		forTask: 'first'
		to: session.

	(Delay forMilliseconds: 950) wait.
	self assertWaiting: turn.
	self sendState: 'running' to: session.
	self
		sendReply: 'Both commands have finished.'
		id: 'completion'
		to: session.
	self assertWaiting: turn.
	self
		sendFollowUpResult: 1
		forTask: 'second'
		to: session.
	self sendFollowUpUsageForTask: 'second' to: session.
	self sendState: 'idle' to: session.
	turn waitForSeconds: 3.

	self assert: session isReady.
	self assert: turn finalMessage text equals: 'Both commands have finished.'.
	self assert: (self hasFinalReplyIn: turn).
	^ session
]

{ #category : #examples }
GtLACPBackgroundWorkExamples >> claudeSessionSubscribesToBackgroundUpdates [
	<gtExample>
	| session request filters |
	session := self session.
	request := session connection transport sentMessages
			detect: [ :frame | (frame at: 'method' ifAbsent: [ nil ]) = 'session/new' ].
	filters := (((request at: 'params') at: '_meta') at: 'claudeCode')
			at: 'emitRawSDKMessages'.
	#('background_tasks_changed' 'session_state_changed' 'task_notification')
		do: [ :subtype | 
			self
				assert: (filters
						includes: {'type' -> 'system'.
								'subtype' -> subtype} asDictionary) ].
	self
		assert: (filters
				includes: {'type' -> 'result'.
						'origin' -> 'task-notification'} asDictionary).
	^ session
]

{ #category : #examples }
GtLACPBackgroundWorkExamples >> closingDuringHandoffStaysClosed [
	<gtExample>
	| session turn |
	session := self session.
	turn := session prompt: 'Run a background command.'.
	self sendState: 'running' to: session.
	self sendTasks: #('task') to: session.
	self
		sendReply: 'The command is running.'
		id: 'launch'
		to: session.
	self endPrompt: turn.
	self sendState: 'idle' to: session.
	self sendTasks: #() to: session.
	self assertWaiting: turn.

	session close.
	(Delay forMilliseconds: 950) wait.
	self assert: session isClosed.
	self assert: session canPrompt not.
	self assert: turn isClosed.
	self assert: (self hasFinalReplyIn: turn) not.
	^ session
]

{ #category : #private }
GtLACPBackgroundWorkExamples >> endPrompt: aTurn [
	aTurn session connection transport
		replyTo: aTurn request asDictionary
		result: {'stopReason' -> 'end_turn'} asDictionary
]

{ #category : #examples }
GtLACPBackgroundWorkExamples >> foregroundReplyCompletesOnEndTurn [
	<gtExample>
	| session turn |
	session := self session.
	turn := session prompt: 'Answer immediately.'.
	self sendState: 'running' to: session.
	self
		sendReply: 'Done.'
		id: 'answer'
		to: session.
	self endPrompt: turn.
	self assert: session isReady.
	self assert: session canPrompt.
	self assert: turn isCompleted.
	self assert: turn finalMessage text equals: 'Done.'.
	self assert: (self hasFinalReplyIn: turn).
	^ session
]

{ #category : #private }
GtLACPBackgroundWorkExamples >> hasFinalReplyIn: aTurn [
	^ aTurn assistantMessage asElement children
		anySatisfy: [ :child | child isKindOf: GtLACPAssistantFinalMessageElement ]
]

{ #category : #private }
GtLACPBackgroundWorkExamples >> sendFollowUpResult: numberOfTurns forTask: taskId to: aSession [
	self
		sendSDKMessage: {'type' -> 'result'.
				'subtype' -> 'success'.
				'num_turns' -> numberOfTurns.
				'is_error' -> false.
				'origin'
					-> {'kind' -> 'task-notification'.
							'runId' -> ('run-' , taskId)} asDictionary} asDictionary
		to: aSession
]

{ #category : #private }
GtLACPBackgroundWorkExamples >> sendFollowUpUsageForTask: taskId to: aSession [
	GtLACPExamples new
		sendUpdate: {'sessionUpdate' -> 'usage_update'.
				'used' -> 10.
				'size' -> 1000.
				'_meta'
					-> {'_claude/origin'
								-> {'kind' -> 'task-notification'.
										'runId' -> ('run-' , taskId)} asDictionary} asDictionary} asDictionary
		to: aSession
]

{ #category : #private }
GtLACPBackgroundWorkExamples >> sendReply: aString id: anId to: aSession [
	GtLACPExamples new
		sendUpdate: {'sessionUpdate' -> 'agent_message_chunk'.
				'messageId' -> anId.
				'content'
					-> {'type' -> 'text'.
							'text' -> aString} asDictionary} asDictionary
		to: aSession
]

{ #category : #private }
GtLACPBackgroundWorkExamples >> sendSDKMessage: aDictionary to: aSession [
	aSession connection transport
		receive: {'jsonrpc' -> '2.0'.
				'method' -> '_claude/sdkMessage'.
				'params'
					-> {'sessionId' -> aSession remoteSessionId.
							'message' -> aDictionary} asDictionary} asDictionary
]

{ #category : #private }
GtLACPBackgroundWorkExamples >> sendState: aState to: aSession [
	self
		sendSDKMessage: {'type' -> 'system'.
				'subtype' -> 'session_state_changed'.
				'state' -> aState} asDictionary
		to: aSession
]

{ #category : #private }
GtLACPBackgroundWorkExamples >> sendTaskNotification: taskId to: aSession [
	self
		sendSDKMessage: {'type' -> 'system'.
				'subtype' -> 'task_notification'.
				'task_id' -> taskId.
				'run_id' -> ('run-' , taskId).
				'status' -> 'completed'.
				'summary' -> 'Command completed.'} asDictionary
		to: aSession
]

{ #category : #private }
GtLACPBackgroundWorkExamples >> sendTasks: taskIds to: aSession [
	| tasks |
	tasks := taskIds
			collect: [ :taskId | 
				{'task_id' -> taskId.
					'run_id' -> ('run-' , taskId).
					'task_type' -> 'local_bash'.
					'description' -> taskId} asDictionary ].
	self
		sendSDKMessage: {'type' -> 'system'.
				'subtype' -> 'background_tasks_changed'.
				'tasks' -> tasks} asDictionary
		to: aSession
]

{ #category : #initialization }
GtLACPBackgroundWorkExamples >> session [
	| client transport defaultResponder |
	transport := GtLACPExamples new transport.
	defaultResponder := transport responder.
	transport
		responder: [ :message :activeTransport | 
			(message at: 'method' ifAbsent: [ nil ]) = 'initialize'
				ifTrue: [ activeTransport
						replyTo: message
						result: {'protocolVersion' -> 1.
								'agentInfo'
									-> {'name' -> '@agentclientprotocol/claude-agent-acp'.
											'version' -> '0.115.1'} asDictionary} asDictionary ]
				ifFalse: [ defaultResponder value: message value: activeTransport ] ].
	client := GtLACPClaudeCodeClient new
			transportFactory: [ :configuration :directory | transport ];
			yourself.
	^ client startSessionIn: FileLocator temp
]

{ #category : #examples }
GtLACPBackgroundWorkExamples >> sessionPromptingWithBackgroundWork [
	<gtExample>
	| session turn |
	session := self session.
	turn := session prompt: 'Run two commands and tell me when they finish.'.
	self sendState: 'running' to: session.
	self sendTasks: #('first' 'second') to: session.
	self
		sendReply: 'Both commands are running.'
		id: 'launch'
		to: session.
	self assert: session isPrompting.
	self assert: turn isRunning.
	self assert: turn hasClaudeBackgroundWork.
	self assert: turn request state equals: #pending.
	self assert: (self hasFinalReplyIn: turn) not.
	^ session
]

{ #category : #examples }
GtLACPBackgroundWorkExamples >> sessionWaitingForBackgroundWork [
	<gtExample>
	| session turn |
	session := self sessionPromptingWithBackgroundWork.
	turn := session currentTurn.
	self endPrompt: turn.

	self assertWaiting: turn.
	self assert: turn request state equals: #completed.
	self assert: turn finishedAt isNil.
	self assert: turn workActivity last text equals: 'Both commands are running.'.
	^ session
]

{ #category : #examples }
GtLACPBackgroundWorkExamples >> silentTaskRemovalCompletesAfterHandoff [
	<gtExample>
	| session turn |
	session := self session.
	turn := session prompt: 'Run a background command.'.
	self sendState: 'running' to: session.
	self sendTasks: #('task') to: session.
	self
		sendReply: 'The command is running.'
		id: 'launch'
		to: session.
	self endPrompt: turn.
	self sendState: 'idle' to: session.
	self assertWaiting: turn.

	self sendTasks: #() to: session.
	self assertWaiting: turn.
	turn waitForSeconds: 3.

	self assert: session isReady.
	self assert: session canPrompt.
	self assert: turn isCompleted.
	self assert: turn workActivity last text equals: 'The command is running.'.
	self assert: turn finalMessage isNil.
	self assert: (self hasFinalReplyIn: turn) not.
	^ session
]

{ #category : #examples }
GtLACPBackgroundWorkExamples >> taskFinishedDuringAFollowUpRunCanGetItsOwnRun [
	<gtExample>
	| session turn |
	session := self taskFinishedDuringAFollowUpRunKeepsWaiting.
	turn := session currentTurn.
	self
		sendReply: 'The second command has finished.'
		id: 'second'
		to: session.
	self assertWaiting: turn.
	self
		sendFollowUpResult: 1
		forTask: 'second'
		to: session.
	self sendState: 'idle' to: session.
	turn waitForSeconds: 3.
	self assert: session isReady.
	self assert: turn isCompleted.
	self assert: turn finalMessage text equals: 'The second command has finished.'.
	self assert: (self hasFinalReplyIn: turn).
	^ session
]

{ #category : #examples }
GtLACPBackgroundWorkExamples >> taskFinishedDuringAFollowUpRunCompletesWhenIdle [
	<gtExample>
	| session turn |
	session := self taskFinishedDuringAFollowUpRunKeepsWaiting.
	turn := session currentTurn.
	self sendState: 'idle' to: session.
	turn waitForSeconds: 3.
	self assert: session isReady.
	self assert: turn isCompleted.
	self assert: turn finalMessage text equals: 'The first command has finished.'.
	self assert: (self hasFinalReplyIn: turn).
	^ session
]

{ #category : #examples }
GtLACPBackgroundWorkExamples >> taskFinishedDuringAFollowUpRunKeepsWaiting [
	<gtExample>
	| session turn |
	session := self sessionWaitingForBackgroundWork.
	turn := session currentTurn.
	self sendState: 'idle' to: session.
	self sendTaskNotification: 'first' to: session.
	self sendTasks: #('second') to: session.
	self sendState: 'running' to: session.
	self sendTaskNotification: 'second' to: session.
	self sendTasks: #() to: session.
	self
		sendReply: 'The first command has finished.'
		id: 'first'
		to: session.
	self
		sendFollowUpResult: 1
		forTask: 'first'
		to: session.
	(Delay forMilliseconds: 950) wait.
	self assertWaiting: turn.
	^ session
]

{ #category : #examples }
GtLACPBackgroundWorkExamples >> taskFinishedDuringTheTurnCompletesOnEndTurn [
	<gtExample>
	| session turn |
	session := self session.
	turn := session prompt: 'Run a command and wait for it.'.
	self sendState: 'running' to: session.
	self sendTasks: #('task') to: session.
	self sendTaskNotification: 'task' to: session.
	self sendTasks: #() to: session.
	self
		sendReply: 'The command has finished.'
		id: 'answer'
		to: session.
	self sendState: 'idle' to: session.
	self endPrompt: turn.
	self assert: session isReady.
	self assert: session canPrompt.
	self assert: turn isCompleted.
	self assert: turn finalMessage text equals: 'The command has finished.'.
	self assert: (self hasFinalReplyIn: turn).
	^ session
]

{ #category : #examples }
GtLACPBackgroundWorkExamples >> taskFinishedDuringTheTurnCompletesWhenIdleFollowsEndTurn [
	<gtExample>
	| session turn |
	session := self session.
	turn := session prompt: 'Run a command and wait for it.'.
	self sendState: 'running' to: session.
	self sendTasks: #('task') to: session.
	self sendTaskNotification: 'task' to: session.
	self sendTasks: #() to: session.
	self
		sendReply: 'The command has finished.'
		id: 'answer'
		to: session.
	self endPrompt: turn.
	self sendState: 'idle' to: session.
	turn waitForSeconds: 3.
	self assert: session isReady.
	self assert: session canPrompt.
	self assert: turn isCompleted.
	self assert: turn finalMessage text equals: 'The command has finished.'.
	self assert: (self hasFinalReplyIn: turn).
	^ session
]

{ #category : #examples }
GtLACPBackgroundWorkExamples >> waitingTurnFailsOnConnectionLoss [
	<gtExample>
	| session turn |
	session := self session.
	turn := session prompt: 'Wait for a background command.'.
	self sendTasks: #('task') to: session.
	self
		sendReply: 'The command is running.'
		id: 'launch'
		to: session.
	self endPrompt: turn.
	self assertWaiting: turn.

	session connection failed: 'Transport closed'.
	self assert: session isFailed.
	self assert: session isWaitingForBackgroundWork not.
	self assert: turn isFailed.
	self assert: turn finishedAt isNotNil.
	self assert: (self hasFinalReplyIn: turn) not.
	^ session
]
