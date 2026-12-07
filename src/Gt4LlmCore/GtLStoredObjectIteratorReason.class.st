"
I am the reason of a stored {{gtClass:GtLPaginationIterator}}: the name of the tool that made it and the arguments of that call ({{gtMethod:GtLStoredObjectIteratorReason class>>#toolName:toolCall:}}).

I keep the arguments as plain JSON values and not the tool call, so a stored iterator does not keep its first page alive.
"
Class {
	#name : #GtLStoredObjectIteratorReason,
	#superclass : #GtLStoredObjectReason,
	#instVars : [
		'toolName',
		'arguments'
	],
	#category : #'Gt4LlmCore-Object Storage'
}

{ #category : #'instance creation' }
GtLStoredObjectIteratorReason class >> toolName: aString arguments: aDictionary [
	^ self new
		toolName: aString;
		arguments: aDictionary;
		yourself
]

{ #category : #'instance creation' }
GtLStoredObjectIteratorReason class >> toolName: aString toolCall: aToolCall [
	"The arguments are read again from the JSON of aToolCall, as plain values: its decoded arguments hold domain objects, such as the filter"

	| plainArguments |
	plainArguments := [ (NeoJSONReader fromString: aToolCall rawArgumentsJsonString)
			ifNil: [ Dictionary new ] ] on: Error do: [ :anError | Dictionary new ].
	^ self toolName: aString arguments: plainArguments
]

{ #category : #accessing }
GtLStoredObjectIteratorReason >> arguments [
	^ arguments ifNil: [ Dictionary new ]
]

{ #category : #accessing }
GtLStoredObjectIteratorReason >> arguments: aDictionary [
	arguments := aDictionary
]

{ #category : #printing }
GtLStoredObjectIteratorReason >> asReasonString [
	"The tool and the arguments that chose the items, such as: listObjectStorage filter={""operator"":""and"",""conditions"":[...]} pageSize=5"

	^ String
		streamContents: [ :aStream | 
			aStream nextPutAll: (toolName ifNil: [ '' ]) asString.
			(self arguments keys asSortedCollection: [ :a :b | a asString <= b asString ])
				do: [ :aKey | 
					| aValue |
					aValue := self arguments at: aKey.
					aStream
						space;
						nextPutAll: aKey asString;
						nextPut: $=;
						nextPutAll: (aValue isString
								ifTrue: [ aValue ]
								ifFalse: [ [ NeoJSONWriter toString: aValue ]
										on: Error
										do: [ :anError | aValue printString ] ]) ] ]
]

{ #category : #accessing }
GtLStoredObjectIteratorReason >> reasonKind [
	^ 'pagination'
]

{ #category : #accessing }
GtLStoredObjectIteratorReason >> toolName [
	^ toolName
]

{ #category : #accessing }
GtLStoredObjectIteratorReason >> toolName: aString [
	toolName := aString
]
