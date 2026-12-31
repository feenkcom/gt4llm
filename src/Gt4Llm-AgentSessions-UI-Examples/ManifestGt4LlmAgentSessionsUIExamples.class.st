"
The examples of {{gtPackage:Gt4Llm-AgentSessions-UI}}: the chat of a stored session ({{gtClass:GtLSessionChatExamples}}), its elements ({{gtClass:GtLSessionChatElementExamples}}), the session tool ({{gtClass:GtLStoredSessionToolExamples}}) and its navigation through the store ({{gtClass:GtLStoredSessionNavigationExamples}}).

They run on sessions written in memory: the conversations of {{gtClass:GtLSessionFixtures}}, a large one made by a fixed pattern ({{gtMethod:GtLSessionChatFixtures>>#largeClaudeRecordsOfTurns:callsPerTurn:}}), and a store of three sessions in two folders ({{gtClass:GtLStoredSessionToolFixtures}}). A counting session ({{gtClass:GtLCountingClaudeCodeStoredSession}}) shows how often a conversation was read. The Example classes view lists the classes with what each tests.
"
Class {
	#name : #ManifestGt4LlmAgentSessionsUIExamples,
	#superclass : #ManifestGt4LlmAgentSessionsExamples,
	#category : #'Gt4Llm-AgentSessions-UI-Examples-Manifest'
}
