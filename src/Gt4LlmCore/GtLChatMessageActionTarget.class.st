"
I am a target for GtLChatMessage actions appearing in the hamburger menu of a message in the chat, see GtLChatMessage>>#gtMessageActionsDropdownFor:. I am modeled after GtLACPSessionActionTarget.

To add an action to that menu, define it on GtLChatMessage as a <gtAction> with me as a `target:`, or `addTarget:` me to keep it in its original place as well. See GtLChatMessage>>#gtSummarizeFromMessageFor:.
"
Class {
	#name : #GtLChatMessageActionTarget,
	#superclass : #GtPhlowActionUniqueTarget,
	#category : #'Gt4LlmCore-UI'
}
