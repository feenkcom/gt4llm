"
I am announced by a GtLMcpServer when its tools are changed through its API: #addTool:, #addTools:, #addToolsUnlessServed:, #removeTool:, #removeToolNamed:, #resetTools and #replaceToolsWith:, and by #announceToolsChanged. Each call announces once, also when it adds or replaces several tools; #addTools:, #addToolsUnlessServed: and #resetTools do not announce when they add or remove nothing, #replaceToolsWith: always announces.
"
Class {
	#name : #GtLMcpServerToolsChangedAnnouncement,
	#superclass : #GtLMcpServerAnnouncement,
	#category : #'Gt4LlmCore-Announcements'
}
