Class {
	#name : #GtLMethodChangeHistoryInspectorTool,
	#superclass : #GtInspectorTool,
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #accessing }
GtLMethodChangeHistoryInspectorTool >> contextWithNavigationContext: aNavigationContext [
	self objectHolder context navigationContext: aNavigationContext
]
