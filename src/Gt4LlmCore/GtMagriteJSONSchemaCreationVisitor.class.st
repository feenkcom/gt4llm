Class {
	#name : #GtMagriteJSONSchemaCreationVisitor,
	#superclass : #MAVisitor,
	#instVars : [
		'currentSchema',
		'shouldMarkAllAsRequired'
	],
	#category : #'Gt4LlmCore-Core'
}

{ #category : #accessing }
GtMagriteJSONSchemaCreationVisitor >> currentSchema [
	"we have this state because magritte does not return the value of the accepting a visitor"
	^ currentSchema
]

{ #category : #accessing }
GtMagriteJSONSchemaCreationVisitor >> extractAnyOfSchemaForClasses: aCollectioOfClasses [ 
	| individualSchema |
	
 	individualSchema :=	aCollectioOfClasses 
 		collect: [ :aClass |
 			self extractSingleSchemaForClass: aClass ]
 		as: NeoJSONArray.
 		
 	^ NeoJSONObject  new 
		at: 'anyOf' put: individualSchema;
		yourself.
]

{ #category : #accessing }
GtMagriteJSONSchemaCreationVisitor >> extractSchemaForClasses: aCollectioOfClasses [
	^ (aCollectioOfClasses size = 1)
		ifTrue: [ self extractSingleSchemaForClass: aCollectioOfClasses anyOne ] 
		ifFalse: [ self extractAnyOfSchemaForClasses: aCollectioOfClasses ]
]

{ #category : #accessing }
GtMagriteJSONSchemaCreationVisitor >> extractSchemaWithExplicitContainersForClasses: aCollectioOfClasses [ 
	| individualSchema |
	
 	individualSchema :=	aCollectioOfClasses 
 		collect: [ :aClass |
			| singleSchema containerSchema propertiesSchema |
			singleSchema := self extractSingleSchemaForClass: aClass.
 			
			containerSchema := NeoJSONObject new
				at: 'type' put: 'object';
			yourself.
			propertiesSchema := NeoJSONObject new.
			propertiesSchema at: aClass jsonSchemaLabel put: singleSchema.
			
			containerSchema 
				at: 'properties' put: propertiesSchema;
				at: 'required'put: (NeoJSONArray withAll: {aClass jsonSchemaLabel});
				at: 'additionalProperties' put: false.
			containerSchema ]
 		as: NeoJSONArray.
 				
 	^ NeoJSONObject  new 
		at: 'anyOf' put: individualSchema;
		yourself.
]

{ #category : #accessing }
GtMagriteJSONSchemaCreationVisitor >> extractSingleSchemaForClass: aClass [
	| itemsDescription |
	itemsDescription := aClass new 
			magritteDescription.
	itemsDescription acceptMagritte:  self.
	^ self currentSchema
]

{ #category : #accessing }
GtMagriteJSONSchemaCreationVisitor >> markAllAsRequired [
	shouldMarkAllAsRequired := true
]

{ #category : #accessing }
GtMagriteJSONSchemaCreationVisitor >> shouldMarkAllAsRequired [
	^ shouldMarkAllAsRequired ifNil: [ false ]
]

{ #category : #accessing }
GtMagriteJSONSchemaCreationVisitor >> shouldMarkAllAsRequired: aBoolean [
	shouldMarkAllAsRequired := aBoolean
]

{ #category : #visiting }
GtMagriteJSONSchemaCreationVisitor >> visitBooleanDescription: aBooleanDescription [
	| schema |
	schema := NeoJSONObject new
		at: 'type' put: 'boolean';
		yourself.
	aBooleanDescription hasComment ifTrue: [
		schema at: 'description' put: aBooleanDescription comment ].
	^ currentSchema := schema
]

{ #category : #'visiting-description' }
GtMagriteJSONSchemaCreationVisitor >> visitDateAndTimeDescription: aDateTimeDescription [
	| schema |
	
	schema := NeoJSONObject  new 
			at: 'type' put: 'string';
			at: 'format' put: 'date-time';
			yourself.
	
	schema 
		at: 'description' 
		put: ((aDateTimeDescription hasComment 
			ifTrue: [ aDateTimeDescription comment, '. '] ifFalse: [ '' ]),
				'ISO-8601 timestamp (RFC3339) like 2026-03-05T14:30:00Z').
			
	^ currentSchema := schema
]

{ #category : #visiting }
GtMagriteJSONSchemaCreationVisitor >> visitJsonObjectDescription: aDescription [
	"An object whose keys are not listed: no properties, and other keys are allowed"

	| schema |
	schema := NeoJSONObject new
			at: 'type' put: 'object';
			yourself.
	aDescription hasComment
		ifTrue: [ schema at: 'description' put: aDescription comment ].
	^ currentSchema := schema
]

{ #category : #visiting }
GtMagriteJSONSchemaCreationVisitor >> visitNumberDescription: aNumberDescription [
	"The schema has the minimum and maximum of the description, when it has them"

	| schema |
	schema := NeoJSONObject new
			at: 'type'
				put: (aNumberDescription isIntegerInJsonSchema
						ifTrue: [ 'integer' ]
						ifFalse: [ 'number' ]);
			yourself.
	aNumberDescription hasComment
		ifTrue: [ schema at: 'description' put: aNumberDescription comment ].
	aNumberDescription min
		ifNotNil: [ :aMinimum | schema at: 'minimum' put: aMinimum ].
	aNumberDescription max
		ifNotNil: [ :aMaximum | schema at: 'maximum' put: aMaximum ].
	^ currentSchema := schema
]

{ #category : #'visiting-description' }
GtMagriteJSONSchemaCreationVisitor >> visitPriorityContainer: aContainer [
	| schema propertiesSchema |
	schema := NeoJSONObject new
			at: 'type' put: 'object';
			yourself.
	propertiesSchema := NeoJSONObject new.
	aContainer hasComment ifTrue: [
		schema at: 'description' put: aContainer comment	].

	(aContainer children
		sorted: [ :a :b | a accessor readSelector <= b accessor readSelector ])
		do: [ :aDescription | 
			aDescription acceptMagritte: self.
			propertiesSchema
				at: aDescription accessor readSelector asString
				put: self currentSchema ].
			
	schema at: 'properties' put: propertiesSchema.
	self shouldMarkAllAsRequired 
		ifTrue: [
			schema
				at: 'required'
				put: (aContainer children
					collect: [ :aDescription | aDescription accessor readSelector asString ]
					as: NeoJSONArray) sorted] 
		ifFalse: [
			schema
				at: 'required'
				put: ((aContainer children
					select: [:aDescription | aDescription isRequired])
						collect: [ :aDescription | aDescription accessor readSelector asString ]
						as: NeoJSONArray) sorted ].
		schema at: 'additionalProperties' put: false.

	^ currentSchema := schema
]

{ #category : #'visiting-description' }
GtMagriteJSONSchemaCreationVisitor >> visitStringDescription: aStringDescription [
	| schema |
	
	schema := NeoJSONObject  new 
			at: 'type' put: 'string';
			yourself.
			
	(aStringDescription hasProperty: 'enum') ifTrue: [
		schema 
			at: 'enum' 
			put: (aStringDescription propertyAt: 'enum') asArray ].
			
	aStringDescription hasComment ifTrue: [
		schema at: 'description' put: aStringDescription comment	].
			
	^ currentSchema := schema
]

{ #category : #'visiting-description' }
GtMagriteJSONSchemaCreationVisitor >> visitStringEncodedValueDescription: aDescription [
	| schema |
	schema := NeoJSONObject new
			at: 'type' put: 'string';
			yourself.
	schema
		at: 'description'
		put: (aDescription hasComment
				ifTrue: [ aDescription comment , ' ' , aDescription encodedStringFormDescription ]
				ifFalse: [ aDescription encodedStringFormDescription ]).
	^ currentSchema := schema
]

{ #category : #'visiting-description' }
GtMagriteJSONSchemaCreationVisitor >> visitStringEncodedValuesDescription: aDescription [
	| schema |
	schema := NeoJSONObject new
			at: 'type' put: 'array';
			at: 'items'
				put: (NeoJSONObject new
						at: 'type' put: 'string';
						at: 'description' put: aDescription encodedStringFormDescription;
						yourself);
			yourself.
	aDescription hasComment
		ifTrue: [ schema at: 'description' put: aDescription comment ].
	^ currentSchema := schema
]

{ #category : #'visiting-description' }
GtMagriteJSONSchemaCreationVisitor >> visitToManyRelationDescription: aDescription [
	| schema itemSchema  |
	
	itemSchema :=  (aDescription shouldUseExplicitContainerForChildren)
		ifTrue: [
			self extractSchemaWithExplicitContainersForClasses: aDescription classes ]
		ifFalse: [
			self extractSchemaForClasses: aDescription classes ].
	
	schema := NeoJSONObject  new 
		at: 'type' put: 'array';
		at: 'items' put: itemSchema;
		yourself.
						
		^ currentSchema := schema
]

{ #category : #'visiting-description' }
GtMagriteJSONSchemaCreationVisitor >> visitToManyScalarRelationDescription: aDescription [
	| scalarType schema |
	self 
		assert: aDescription classes size = 1
		description: 'Only one scalar type supported at the moment'.
	
	scalarType := nil.
	aDescription classes first = String 
		ifTrue: [ scalarType := 'string' ].
	aDescription classes first = Boolean 
		ifTrue: [ scalarType := 'boolean' ].
	scalarType ifNil: [
		^ Error signal: 'Unsupported scallar type: ', aDescription classes first name ].
	
	schema := NeoJSONObject new
		at: 'type' put: 'array';
		at: 'items' put: (NeoJSONObject new
			at: 'type' put: scalarType;
			yourself);
		yourself.
	
	aDescription hasComment ifTrue: [
		schema at: 'description' put: aDescription comment ].
		
	^ currentSchema := schema
]

{ #category : #'visiting-description' }
GtMagriteJSONSchemaCreationVisitor >> visitToOneRelationDescription: aDescription [ 
	^ currentSchema := self 
			extractSchemaForClasses: aDescription classes.
]
