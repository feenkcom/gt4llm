"
I am the aptitude of a one-line label of the Chat view: the glamorous label, whose text ends with an ellipsis where it is cut ({{gtClass:GtLSessionChatEllipsisTextElement}}). {{gtMethod:GtLSessionChatElement class>>#newLabel:color:}} and {{gtMethod:GtLSessionChatElement class>>#newLineLabel:}} make such labels.
"
Class {
	#name : #GtLSessionChatEllipsisLabelAptitude,
	#superclass : #BrGlamorousLabelAptitude,
	#category : #'Gt4Llm-AgentSessions-UI-Chat'
}

{ #category : #initialization }
GtLSessionChatEllipsisLabelAptitude >> defaultLabelElement [
	^ GtLSessionChatEllipsisTextElement new
		text: 'Label' asRopedText;
		labelMeasurement;
		padding: (BlInsets all: 1);
		constraintsDo: [ :c | c horizontal fitContentLimited ];
		yourself
]
