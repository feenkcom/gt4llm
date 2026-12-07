Extension { #name : #MADescription }

{ #category : #'*Gt4LlmCore' }
MADescription >> beOmittedWhenNil [
	"In the JSON data made from the description (GtMagriteJSONDataCreationVisitor), a nil value has no key instead of null"

	self propertyAt: #isOmittedWhenNil put: true
]

{ #category : #'*Gt4LlmCore' }
MADescription >> isOmittedWhenNil [
	^ self propertyAt: #isOmittedWhenNil ifAbsent: [ false ]
]
