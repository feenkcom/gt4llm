"
I am announced by a {{gtClass:GtLMcpServer}} when its tools are changed through its API: {{gtMethod:GtLMcpServer>>#addTool:}}, {{gtMethod:GtLMcpServer>>#addTools:}}, {{gtMethod:GtLMcpServer>>#addToolsUnlessServed:}}, {{gtMethod:GtLMcpServer>>#removeTool:}}, {{gtMethod:GtLMcpServer>>#removeToolNamed:}}, {{gtMethod:GtLMcpServer>>#resetTools}} and {{gtMethod:GtLMcpServer>>#replaceToolsWith:}}, and by {{gtMethod:GtLMcpServer>>#announceToolsChanged}}. Each call announces once, also when it adds or replaces several tools; {{gtMethod:GtLMcpServer>>#addTools:}}, {{gtMethod:GtLMcpServer>>#addToolsUnlessServed:}} and {{gtMethod:GtLMcpServer>>#resetTools}} do not announce when they add or remove nothing, {{gtMethod:GtLMcpServer>>#replaceToolsWith:}} always announces.
"
Class {
	#name : #GtLMcpServerToolsChangedAnnouncement,
	#superclass : #GtLMcpServerAnnouncement,
	#category : #'Gt4LlmCore-Announcements'
}
