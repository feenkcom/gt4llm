"
Examples of {{gtPackage:Gt4Llm-AgentSessions}}, the layer that finds, lists and reads the sessions that coding agents (Claude Code, Codex) store on disk.

The examples build small agent folders and session files in a memory file system and read them as the layer reads real ones, so they need no installed agent and never read a real agent folder. One example needs a real disk and uses a temporary folder that it deletes ({{gtMethod:GtLSessionRuleExamples>>#pastedIdIsComparedExactlyOnACaseInsensitiveDisk}}).

Example classes:
- {{gtClass:GtLSessionStoreExamples}}: a store finds the sessions of an agent's folder and a query those of one project; lookups by id, the issues of a folder, reading again
- {{gtClass:GtLClaudeCodeStoredSessionExamples}}: a Claude Code session's title, project folder and times from a few lines of its file, which record each comes from, and the conversation decoded only when asked
- {{gtClass:GtLCodexStoredSessionExamples}}: a Codex thread's title, project folder and kind of agent, from the index and the rollout
- {{gtClass:GtLSessionReadingExamples}}: a session file read into entries (prompts, answers, tool calls, usage, sub-agents, compactions), also while the agent still writes it; branches; a bad line is a problem of that line only, never a failed read
- {{gtClass:GtLByteLinesExamples}}: the lines of a file or of bytes read in chunks: line ends, a line or a character split between chunks, only the last bytes, a stop, a file that cannot be read
- {{gtClass:GtLSessionRealShapeExamples}}: files in the shapes seen in real Claude Code files, sub-agents in their own files
- {{gtClass:GtLSessionRuleExamples}}: the rules that cut across features: the title order, ids compared exactly, a store reads only the root it is given, the layer names none of its consumers, every view shows its object and says its question, every link in the class comments names existing code

Fixtures, without examples of their own:
- {{gtClass:GtLStoredSessionFixtures}}: a small Claude Code folder and a small Codex folder with their stores ({{gtMethod:GtLStoredSessionFixtures>>#claudeStore}}, {{gtMethod:GtLStoredSessionFixtures>>#codexStore}}), and the check that a view renders, says its question and gives an object for a click ({{gtMethod:GtLStoredSessionFixtures>>#assertViewsFor:}})
- {{gtClass:GtLSessionFixtures}}: records in the shapes of real Claude Code and Codex files ({{gtMethod:GtLSessionFixtures>>#claudeRecords}}, {{gtMethod:GtLSessionFixtures>>#codexRecords}}), written as files, and a store with nested sub-agents
- {{gtClass:GtLClaudeCodeSessionStoreForExamples}}: a Claude Code store whose default folder is one the example gives, in place of the user's own
- {{gtClass:GtLPausingSessionEntryReader}}: an entry reader that stops once in the middle of a read, so that an example can act while a read is under way

The examples of consumers build on these fixtures, so a change to a fixture can change their results too. In {{gtPackage:Gt4Llm-ACP}}, {{gtClass:GtLACPStoredSessionExamples}} and {{gtClass:GtLACPStoredSessionSearchExamples}} subclass GtLStoredSessionFixtures, {{gtClass:GtLACPStoredSessionBuilderExamples}} subclasses GtLSessionFixtures, and {{gtClass:GtLACPClaudeCodeClientForExamples}} uses GtLClaudeCodeSessionStoreForExamples. Examples outside gt4llm use GtLSessionFixtures and GtLPausingSessionEntryReader too.
"
Class {
	#name : #ManifestGt4LlmAgentSessionsExamples,
	#superclass : #PackageManifest,
	#category : #'Gt4Llm-AgentSessions-Examples-Manifest'
}
