Class {
	#name : #GtLVariableNamesValidatorExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLVariableNamesValidatorExamples >> refuseInvalidNames [
	"The class builder would accept an empty name, a reserved word or a class variable starting with a digit"

	<gtExample>
	| errors |
	errors := #('' '  ' '1x' 'a-b' 'self' 'nil')
			collect: [ :aName | 
				GtLVariableNamesValidator new
					namesIn: {'ok'.
							aName}
					field: 'classVariableNames'
					ifError: [ :anError | anError ] ].
	self
		assert: (errors collect: [ :each | each errorMessage ])
		equals: #('classVariableNames has an empty name' 'classVariableNames has an empty name' '1x in classVariableNames is not a valid variable name' 'a-b in classVariableNames is not a valid variable name' 'self in classVariableNames is not a valid variable name' 'nil in classVariableNames is not a valid variable name').
	^ errors
]

{ #category : #examples }
GtLVariableNamesValidatorExamples >> refuseRepeatedName [
	"Names are compared once trimmed"

	<gtExample>
	| error |
	error := GtLVariableNamesValidator new
			namesIn: #('first' 'second' ' first')
			field: 'instanceSlotNames'
			ifError: [ :anError | anError ].
	self
		assert: error errorMessage
		equals: 'first is given more than once in instanceSlotNames'.
	^ error
]

{ #category : #examples }
GtLVariableNamesValidatorExamples >> trimmedNames [
	"An omitted list answers nil, so that the class change keeps the current variables"

	<gtExample>
	| names |
	names := GtLVariableNamesValidator new
			namesIn: #(' first ' 'second_2' '_third' 'Fourth')
			field: 'instanceSlotNames'
			ifError: [ :anError | self error: anError errorMessage ].
	self assert: names equals: #('first' 'second_2' '_third' 'Fourth').
	self
		assert: (GtLVariableNamesValidator new
				namesIn: nil
				field: 'instanceSlotNames'
				ifError: [ :anError | self error: anError errorMessage ]) isNil.
	^ names
]
