"
I am a target for GtLACPPromptTurn actions appearing in the hamburger menu in the header of each message of the ACP chat, see GtLACPChatMessageElement>>#buildHeader. I am modeled after GtLACPSessionActionTarget.

To add an action to that menu, define it on GtLACPPromptTurn as a `<gtAction>` with me as a `target:`, or `addTarget:` me to keep it in its original place as well. See GtLACPPromptTurn>>#gtSummarizeFromTurnFor:.
"
Class {
	#name : #GtLACPChatMessageActionTarget,
	#superclass : #GtPhlowActionUniqueTarget,
	#category : #'Gt4Llm-ACP-UI'
}
