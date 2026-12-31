"
Shows a stored session of a coding agent (Claude Code, Codex) as a chat, for display only, independent of the chats of the agent clients.

A stored session with a conversation file opens in the inspector on a {{gtClass:GtLStoredSessionTool}}: the chat of its file read once ({{gtClass:GtLSessionChat}}, turn by turn), then its plain views of {{gtPackage:Gt4Llm-AgentSessions}}. Expanded in the navigation, the tool lists the sessions of the store and searches them ({{gtClass:GtLStoredSessionNavigation}}), reading only what listing a session reads. Answers are styled as Markdown with Gt4LlmCore's styler. The examples are in `Gt4Llm-AgentSessions-UI-Examples`.
"
Class {
	#name : #ManifestGt4LlmAgentSessionsUI,
	#superclass : #PackageManifest,
	#category : #'Gt4Llm-AgentSessions-UI-Manifest'
}
