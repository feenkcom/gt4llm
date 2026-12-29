"
Finds, lists and reads the sessions that coding agents (Claude Code, Codex) store on disk.

A store ({{gtClass:GtLClaudeCodeSessionStore}}, {{gtClass:GtLCodexSessionStore}}) lists the {{gtClass:GtLStoredSession}}s under its root folder; {{gtMethod:GtLSessionStore class>>#forUser}} gives the store of the user's own sessions. A stored session reads its file into {{gtClass:GtLSessionEntry}} objects, the same for every agent. The examples are in `Gt4Llm-AgentSessions-Examples`.
"
Class {
	#name : #ManifestGt4LlmAgentSessions,
	#superclass : #PackageManifest,
	#category : #'Gt4Llm-AgentSessions-Manifest'
}
