Class {
	#name : #BaselineOfGt4Llm2,
	#superclass : #BaselineOf,
	#category : #BaselineOfGt4Llm2
}

{ #category : #accessing }
BaselineOfGt4Llm2 >> baseline: spec [
	<baseline>
	^ spec
		for: #common
		do: 
			[ spec package: 'Gt4LlmCore'.
			spec package: 'Gt4Llm-AgentSessions'.
			spec package: 'Gt4Llm-AgentSessions-Examples' with: [ spec requires: #('Gt4Llm-AgentSessions') ].
			spec package: 'Gt4Llm-AgentSessions-UI' with: [ spec requires: #('Gt4LlmCore' 'Gt4Llm-AgentSessions') ].
			spec package: 'Gt4Llm-AgentSessions-UI-Examples' with: [ spec requires: #('Gt4Llm-AgentSessions-UI' 'Gt4Llm-AgentSessions-Examples') ].
			spec package: 'Gt4Llm-ACP' with: [ spec requires: #('Gt4LlmCore' 'Gt4Llm-AgentSessions' 'Gt4Llm-AgentSessions-Examples') ].
			spec package: 'Gt4LlmModel' with: [ spec requires: #('Gt4LlmCore') ].
			spec package: 'Gt4LlmCore-Examples' with: [ spec requires: #('Gt4LlmCore') ].
			spec package: 'Gt4Llm-Anthropic' with: [ spec requires: #('Gt4LlmCore') ].
			spec package: 'Gt4Llm-Gemini' with: [ spec requires: #('Gt4LlmCore') ].
			spec package: 'Gt4Llm-LmStudio' with: [ spec requires: #('Gt4LlmCore' 'Gt4LlmModel') ].
			spec package: 'Gt4Llm-Ollama' with: [ spec requires: #('Gt4LlmCore' 'Gt4LlmModel') ].
			spec package: 'Gt4Llm-OpenAI' with: [ spec requires: #('Gt4LlmCore') ].
			spec package: 'Gt4Llm-SmaCC' with: [ spec requires: #('Gt4LlmCore') ].
			spec package: 'Gt4Llm-WardleyMap' with: [ spec requires: #('Gt4LlmCore') ].
			spec package: 'Gt4Llm-VectorDb' with: [ spec requires: #('Gt4LlmCore' 'Gt4LlmModel') ].
			spec package: 'Gt4Llm-ChromaDb' with: [ spec requires: #('Gt4LlmCore' 'Gt4LlmModel') ].
			spec package: 'Gt4Llm-DataSource' with: [ spec requires: #('Gt4LlmCore' 'Gt4LlmModel') ].
			 ].
]
