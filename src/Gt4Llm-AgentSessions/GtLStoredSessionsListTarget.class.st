"
I am the target of the actions of a stored session that show in the context menu of a list of sessions.

Every list of sessions ({{gtMethod:GtLStoredSession class>>#sessionsView:items:}}: a store's Sessions, the lists of a query) shows, when a row is right-clicked, the actions of that row's session whose target I am. A consumer that acts on stored sessions adds its item there with an ordinary `<gtAction>` method of the session: with `target:` me the action shows only in the lists, with `addTarget:` me also among the session's actions in the inspector. The item shows only when the method answers an action (not `noAction`), and it acts on that session. {{gtMethod:GtLSessionStoreExamples>>#sessionsListsShowTheSessionsListActions}} shows it.

The action's block gets the menu item's element first and the row's element second. The menu item leaves the scene when the menu closes, so an action that acts later, from a process of its own, acts from the row's element.
"
Class {
	#name : #GtLStoredSessionsListTarget,
	#superclass : #GtPhlowActionUniqueTarget,
	#category : #'Gt4Llm-AgentSessions-Stored sessions'
}
