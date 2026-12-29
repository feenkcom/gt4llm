"
I am the record time of the update a stored session is built from, in the building process only ({{gtMethod:GtLACPStoredSessionBuilder class>>#replay:times:into:}}): {{gtMethod:GtLACPClock class>>#now}} answers it there, so the session's updates and turns keep the agent's times, and every other process reads the clock as usual.
"
Class {
	#name : #GtLACPRecordedTime,
	#superclass : #DynamicVariable,
	#category : #'Gt4Llm-ACP-Building'
}
