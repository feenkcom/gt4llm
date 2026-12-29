"
I am a target for {{gtClass:GtLACPPromptTurn}} actions appearing in the hamburger menu in the header of each message of the ACP chat, see {{gtMethod:GtLACPChatMessageElement>>#buildHeader}}. I am modeled after {{gtClass:GtLACPSessionActionTarget}}.

To add an action to that menu, define it on {{gtClass:GtLACPPromptTurn}} as a `<gtAction>` with me as a `target:`, or `addTarget:` me to keep it in its original place as well. See {{gtMethod:GtLACPPromptTurn>>#gtSummarizeFromTurnFor:}}.
"
Class {
	#name : #GtLACPChatMessageActionTarget,
	#superclass : #GtPhlowActionUniqueTarget,
	#category : #'Gt4Llm-ACP-UI'
}
