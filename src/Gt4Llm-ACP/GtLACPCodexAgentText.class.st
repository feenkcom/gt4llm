"
I render an answer's text as codex-acp 2.14.1 does before it replays it (renderAgentMessageText, src/agent-message-text): a heartbeat block at the end (`<heartbeat><automation_id>..</automation_id><decision>NOTIFY|DONT_NOTIFY</decision>[<message>..</message>]</heartbeat>`, then only white space) is left out, and a file citation (::codex-file-citation{path=..}) outside code becomes a Markdown link to the file under the session's folder. I work on the whole text (a replay has it whole); positions are 0-based, as in the adapter's code, so the port reads line by line against it.
"
Class {
	#name : #GtLACPCodexAgentText,
	#superclass : #Object,
	#instVars : [
		'text',
		'cwd'
	],
	#category : #'Gt4Llm-ACP-Building'
}

{ #category : #'instance creation' }
GtLACPCodexAgentText class >> render: aString cwd: aPathString [
	^ self new setText: aString cwd: aPathString; rendered
]

{ #category : #accessing }
GtLACPCodexAgentText >> at: anIndex in: aString [
	"0-based, nil past the end (JavaScript's text[i])."
	^ (anIndex >= 0 and: [ anIndex < aString size ]) ifTrue: [ aString at: anIndex + 1 ] ifFalse: [ nil ]
]

{ #category : #heartbeat }
GtLACPCodexAgentText >> cutOffOpenTagIn: aString from: aFrom [
	((aFrom max: aString size - '<heartbeat>' size + 1) to: aString size - 1) do: [ :aStart |
		('<heartbeat>' beginsWith: (aString copyFrom: aStart + 1 to: aString size)) ifTrue: [ ^ aStart ] ].
	^ aString size
]

{ #category : #citations }
GtLACPCodexAgentText >> escapeMarkdown: aString special: theSpecial [
	| aStream |
	aStream := WriteStream on: String new.
	1 to: aString size do: [ :anIndex | | aChar aNext |
		aChar := aString at: anIndex.
		aNext := anIndex < aString size ifTrue: [ aString at: anIndex + 1 ] ifFalse: [ nil ].
		((theSpecial includes: aChar) or: [ aChar = $\ and: [ aNext notNil and: [ '!"#$%&''()*+,-./:;<=>?@[\]^_`{|}~' includes: aNext ] ] ])
			ifTrue: [ aStream nextPut: $\ ].
		aStream nextPut: aChar ].
	^ aStream contents
]

{ #category : #heartbeat }
GtLACPCodexAgentText >> heldStartIn: aString [
	| aFrom |
	aFrom := 0.
	[ | aStart anEnd |
	aStart := (aString indexOfSubCollection: '<heartbeat>' startingAt: aFrom + 1) - 1.
	aStart < 0 ifTrue: [ ^ self cutOffOpenTagIn: aString from: aFrom ].
	anEnd := self parseBlock: aString at: aStart.
	(anEnd = self partial or: [ anEnd ~= self mismatch and: [ (aString copyFrom: anEnd + 1 to: aString size) trimBoth isEmpty ] ]) ifTrue: [ ^ aStart ].
	aFrom := aStart + 1 ] repeat
]

{ #category : #citations }
GtLACPCodexAgentText >> isAbsoluteOrUrl: aPath [
	"path.isAbsolute (POSIX), a drive letter, or a scheme://."
	| aSchemeEnd |
	(aPath beginsWith: '/') ifTrue: [ ^ true ].
	(aPath size >= 3 and: [ (aPath at: 1) isLetter and: [ (aPath at: 2) = $: and: [ '\/' includes: (aPath at: 3) ] ] ]) ifTrue: [ ^ true ].
	(aPath notEmpty and: [ (aPath at: 1) isLetter ]) ifFalse: [ ^ false ].
	aSchemeEnd := aPath indexOfSubCollection: '://'.
	aSchemeEnd < 2 ifTrue: [ ^ false ].
	^ (aPath copyFrom: 2 to: aSchemeEnd - 1) allSatisfy: [ :aChar | aChar isAlphaNumeric or: [ '_+.-' includes: aChar ] ]
]

{ #category : #heartbeat }
GtLACPCodexAgentText >> isIdChar: aChar [
	^ aChar notNil and: [ (aChar between: $a and: $z) or: [ (aChar between: $A and: $Z) or: [ (aChar between: $0 and: $9) or: [ aChar = $_ or: [ aChar = $- ] ] ] ] ]
]

{ #category : #heartbeat }
GtLACPCodexAgentText >> isTrailingBlock: aString [
	| anEnd |
	anEnd := self parseBlock: aString at: 0.
	^ anEnd >= 0 and: [ (aString copyFrom: anEnd + 1 to: aString size) trimBoth isEmpty ]
]

{ #category : #citations }
GtLACPCodexAgentText >> join: aDirectory with: aPath [
	"path.join on the agent's system: the folder and the relative path, normalized ('.', '..', repeated separators); a Windows folder joins with \ and reads / as \ too."
	| aSeparator theParts aPrefix |
	aDirectory ifNil: [ ^ aPath ].
	aSeparator := GtLACPStoredSessionBuilder separatorOf: aDirectory.
	theParts := OrderedCollection new.
	((aDirectory , aSeparator asString , aPath) findTokens: (aSeparator = $\ ifTrue: [ '\/' ] ifFalse: [ '/' ]))
		do: [ :aPart |
			aPart = '..'
				ifTrue: [ theParts ifNotEmpty: [ theParts removeLast ] ]
				ifFalse: [ aPart = '.' ifFalse: [ theParts add: aPart ] ] ].
	aPrefix := aSeparator = $\
			ifTrue: [ (aDirectory beginsWith: '\\') ifTrue: [ '\\' ] ifFalse: [ '' ] ]
			ifFalse: [ (aDirectory beginsWith: '/') ifTrue: [ '/' ] ifFalse: [ '' ] ].
	^ aPrefix , (aSeparator asString join: theParts)
]

{ #category : #heartbeat }
GtLACPCodexAgentText >> literal: aValue in: aString at: aStart limit: aLimit [
	| anIndex |
	anIndex := aStart.
	aValue do: [ :aChar |
		anIndex = aLimit ifTrue: [ ^ self partial ].
		(self at: anIndex in: aString) ~= aChar ifTrue: [ ^ self mismatch ].
		anIndex := anIndex + 1 ].
	^ anIndex
]

{ #category : #citations }
GtLACPCodexAgentText >> markdownFileLink: aPath [
	| aDestination aTarget |
	aDestination := (self isAbsoluteOrUrl: aPath)
		ifTrue: [ aPath ]
		ifFalse: [ self join: cwd with: aPath ].
	aTarget := (aDestination anySatisfy: [ :aChar | { Character space. Character tab. Character lf. Character cr. $(. $). $<. $> } includes: aChar ])
		ifTrue: [ '<' , (self escapeMarkdown: aDestination special: '<>') , '>' ]
		ifFalse: [ self escapeMarkdown: aDestination special: '' ].
	^ '[' , (self escapeMarkdown: aPath special: '[]') , '](' , aTarget , ')'
]

{ #category : #accessing }
GtLACPCodexAgentText >> mismatch [
	^ -1
]

{ #category : #heartbeat }
GtLACPCodexAgentText >> parseBlock: aString at: aStart [
	| aLimit anEnd |
	aLimit := aString size min: aStart + 4096.
	anEnd := self parseBlock: aString at: aStart limit: aLimit.
	^ (anEnd = self partial and: [ aLimit < aString size ]) ifTrue: [ self mismatch ] ifFalse: [ anEnd ]
]

{ #category : #heartbeat }
GtLACPCodexAgentText >> parseBlock: aString at: aStart limit: aLimit [
	| anIndex anIdStart aDecisionStart aDecision aClose |
	anIndex := self literal: '<heartbeat>' in: aString at: aStart limit: aLimit.
	anIndex < 0 ifTrue: [ ^ anIndex ].
	anIndex := self literal: '<automation_id>' in: aString at: (self skipSpaces: aString at: anIndex limit: aLimit) limit: aLimit.
	anIndex < 0 ifTrue: [ ^ anIndex ].
	anIdStart := anIndex.
	[ anIndex < aLimit and: [ self isIdChar: (self at: anIndex in: aString) ] ] whileTrue: [ anIndex := anIndex + 1 ].
	anIndex = aLimit ifTrue: [ ^ self partial ].
	anIndex = anIdStart ifTrue: [ ^ self mismatch ].
	anIndex := self literal: '</automation_id>' in: aString at: anIndex limit: aLimit.
	anIndex < 0 ifTrue: [ ^ anIndex ].
	anIndex := self literal: '<decision>' in: aString at: (self skipSpaces: aString at: anIndex limit: aLimit) limit: aLimit.
	anIndex < 0 ifTrue: [ ^ anIndex ].
	aDecisionStart := anIndex.
	[ anIndex < aLimit and: [ (self at: anIndex in: aString) ~= $< ] ] whileTrue: [ anIndex := anIndex + 1 ].
	aDecision := aString copyFrom: aDecisionStart + 1 to: anIndex.
	anIndex = aLimit ifTrue: [ ^ (#('NOTIFY' 'DONT_NOTIFY') anySatisfy: [ :each | each beginsWith: aDecision ]) ifTrue: [ self partial ] ifFalse: [ self mismatch ] ].
	(#('NOTIFY' 'DONT_NOTIFY') includes: aDecision) ifFalse: [ ^ self mismatch ].
	anIndex := self literal: '</decision>' in: aString at: anIndex limit: aLimit.
	anIndex < 0 ifTrue: [ ^ anIndex ].
	anIndex := self skipSpaces: aString at: anIndex limit: aLimit.
	anIndex = aLimit ifTrue: [ ^ self partial ].
	(self at: anIndex + 1 in: aString) ~= $/ ifTrue: [
		anIndex := self literal: '<message>' in: aString at: anIndex limit: aLimit.
		anIndex < 0 ifTrue: [ ^ anIndex ].
		aClose := (aString indexOfSubCollection: '</message>' startingAt: anIndex + 1) - 1.
		(aClose < 0 or: [ aClose + '</message>' size > aLimit ]) ifTrue: [ ^ self partial ].
		anIndex := self skipSpaces: aString at: aClose + '</message>' size limit: aLimit ].
	^ self literal: '</heartbeat>' in: aString at: anIndex limit: aLimit
]

{ #category : #citations }
GtLACPCodexAgentText >> parseCitation: aString at: aStart [
	^ (self parseCitation: aString at: aStart backslashEscapesQuote: false) ifNil: [ self parseCitation: aString at: aStart backslashEscapesQuote: true ]
]

{ #category : #citations }
GtLACPCodexAgentText >> parseCitation: aString at: aStart backslashEscapesQuote: aBoolean [
	"nil (no citation), #partial (the text ends inside one), or path -> the index after its closing brace."
	| aLimit anEnded anIndex theKeys aCitedPath |
	aLimit := aString size min: aStart + 4096.
	anEnded := aLimit = aString size ifTrue: [ #partial ] ifFalse: [ nil ].
	anIndex := aStart.
	[ anIndex < aLimit and: [ (self at: anIndex in: aString) = $: ] ] whileTrue: [ anIndex := anIndex + 1 ].
	anIndex = aLimit ifTrue: [ ^ anEnded ].
	anIndex - aStart > 3 ifTrue: [ ^ nil ].
	'codex-file-citation{' do: [ :anExpected |
		anIndex = aLimit ifTrue: [ ^ anEnded ].
		(self at: anIndex in: aString) ~= anExpected ifTrue: [ ^ nil ].
		anIndex := anIndex + 1 ].
	theKeys := Set new.
	aCitedPath := ''.
	[ | aKeyStart aKey aValue aQuote |
	anIndex := self skipBlanks: aString at: anIndex limit: aLimit.
	anIndex = aLimit ifTrue: [ ^ anEnded ].
	(self at: anIndex in: aString) = $} ifTrue: [
		^ aCitedPath isEmpty ifTrue: [ nil ] ifFalse: [ aCitedPath -> (anIndex + 1) ] ].
	aKeyStart := anIndex.
	[ anIndex < aLimit and: [ self isIdChar: (self at: anIndex in: aString) ] ] whileTrue: [ anIndex := anIndex + 1 ].
	anIndex = aLimit ifTrue: [ ^ anEnded ].
	aKey := aString copyFrom: aKeyStart + 1 to: anIndex.
	(aKey isEmpty or: [ theKeys includes: aKey ]) ifTrue: [ ^ nil ].
	theKeys add: aKey.
	anIndex := self skipBlanks: aString at: anIndex limit: aLimit.
	anIndex = aLimit ifTrue: [ ^ anEnded ].
	(self at: anIndex in: aString) ~= $= ifTrue: [ ^ nil ].
	anIndex := self skipBlanks: aString at: anIndex + 1 limit: aLimit.
	anIndex = aLimit ifTrue: [ ^ anEnded ].
	aQuote := self at: anIndex in: aString.
	(aQuote = $" or: [ aQuote = $' ])
		ifTrue: [ | aStream |
			aStream := WriteStream on: String new.
			anIndex := anIndex + 1.
			[ | aChar |
			anIndex = aLimit ifTrue: [ ^ anEnded ].
			aChar := self at: anIndex in: aString.
			aChar = aQuote ] whileFalse: [ | aChar |
				aChar := self at: anIndex in: aString.
				(aChar = Character lf or: [ aChar = Character cr ]) ifTrue: [ ^ nil ].
				(aBoolean and: [ aChar = $\ and: [ (self at: anIndex + 1 in: aString) = aQuote ] ]) ifTrue: [ anIndex := anIndex + 1 ].
				aStream nextPut: (self at: anIndex in: aString).
				anIndex := anIndex + 1 ].
			anIndex := anIndex + 1.
			aValue := aStream contents ]
		ifFalse: [ | aValueStart |
			aValueStart := anIndex.
			[ anIndex < aLimit and: [ ({ Character space. Character tab. $}. Character lf. Character cr } includes: (self at: anIndex in: aString)) not ] ] whileTrue: [ anIndex := anIndex + 1 ].
			anIndex = aLimit ifTrue: [ ^ anEnded ].
			anIndex = aValueStart ifTrue: [ ^ nil ].
			aValue := aString copyFrom: aValueStart + 1 to: anIndex ].
	aKey = 'path' ifTrue: [ aCitedPath := aValue ] ] repeat
]

{ #category : #accessing }
GtLACPCodexAgentText >> partial [
	^ -2
]

{ #category : #citations }
GtLACPCodexAgentText >> renderFileCitations: aString [
	"renderFileCitations: FileCitationStream push of the whole text, then flush (the held-back rest as is)."
	| anOutput anIndex aCodeRun aPrevious |
	(aString includesSubstring: 'codex-file-citation') ifFalse: [ ^ aString ].
	anOutput := WriteStream on: String new.
	anIndex := 0.
	aCodeRun := 0.
	aPrevious := nil.
	[ anIndex < aString size ] whileTrue: [ | aChar aBefore aCitation |
		aChar := self at: anIndex in: aString.
		aChar = $`
			ifTrue: [ | anEnd aRun |
				anEnd := anIndex.
				[ (self at: anEnd in: aString) = $` ] whileTrue: [ anEnd := anEnd + 1 ].
				anEnd = aString size ifTrue: [ ^ anOutput contents , (aString copyFrom: anIndex + 1 to: aString size) ].
				aRun := anEnd - anIndex.
				aCodeRun = 0 ifTrue: [ aCodeRun := aRun ] ifFalse: [ aCodeRun = aRun ifTrue: [ aCodeRun := 0 ] ].
				anOutput nextPutAll: (aString copyFrom: anIndex + 1 to: anEnd).
				anIndex := anEnd ]
			ifFalse: [
				aBefore := anIndex > 0 ifTrue: [ self at: anIndex - 1 in: aString ] ifFalse: [ aPrevious ].
				aCitation := (aChar = $: and: [ aCodeRun = 0 and: [ aBefore ~= $: and: [ aBefore ~= $\ ] ] ])
					ifTrue: [ self parseCitation: aString at: anIndex ]
					ifFalse: [ nil ].
				aCitation = #partial ifTrue: [ ^ anOutput contents , (aString copyFrom: anIndex + 1 to: aString size) ].
				aCitation
					ifNotNil: [ anOutput nextPutAll: (self markdownFileLink: aCitation key).
						anIndex := aCitation value ]
					ifNil: [ anOutput nextPut: aChar.
						anIndex := anIndex + 1 ] ] ].
	^ anOutput contents
]

{ #category : #rendering }
GtLACPCodexAgentText >> rendered [
	^ self renderFileCitations: (self stripHeartbeatBlock: text)
]

{ #category : #initialization }
GtLACPCodexAgentText >> setText: aString cwd: aPathString [
	text := aString.
	cwd := aPathString
]

{ #category : #citations }
GtLACPCodexAgentText >> skipBlanks: aString at: aStart limit: aLimit [
	"skipSpaces of the citations: spaces and tabs."
	| anIndex |
	anIndex := aStart.
	[ anIndex < aLimit and: [ { Character space. Character tab } includes: (self at: anIndex in: aString) ] ] whileTrue: [ anIndex := anIndex + 1 ].
	^ anIndex
]

{ #category : #heartbeat }
GtLACPCodexAgentText >> skipSpaces: aString at: aStart limit: aLimit [
	"skipSpaces2: spaces, tabs and line ends."
	| anIndex |
	anIndex := aStart.
	[ anIndex < aLimit and: [ { Character space. Character tab. Character cr. Character lf } includes: (self at: anIndex in: aString) ] ] whileTrue: [ anIndex := anIndex + 1 ].
	^ anIndex
]

{ #category : #heartbeat }
GtLACPCodexAgentText >> stripHeartbeatBlock: aString [
	"stripHeartbeatBlock: push the whole text, then flush."
	| aStart aRest |
	(aString includesSubstring: '<heartbeat>') ifFalse: [ ^ aString ].
	aStart := self heldStartIn: aString.
	aRest := aString copyFrom: aStart + 1 to: aString size.
	^ (aString copyFrom: 1 to: aStart) , ((self isTrailingBlock: aRest) ifTrue: [ '' ] ifFalse: [ aRest ])
]
