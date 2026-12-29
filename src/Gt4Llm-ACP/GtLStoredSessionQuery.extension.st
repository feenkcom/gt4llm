Extension { #name : #GtLStoredSessionQuery }

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSessionQuery >> gtSessionsFor: aView [
	<gtView>

	^ (GtLStoredSession sessionsView: aView items: [ self sessions ])
		title: 'Matches';
		question: 'Which sessions of the store worked in this project folder, newest first, with their agent, title, id and last update?'

]
