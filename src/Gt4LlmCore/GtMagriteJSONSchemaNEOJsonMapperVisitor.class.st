Class {
	#name : #GtMagriteJSONSchemaNEOJsonMapperVisitor,
	#superclass : #MAVisitor,
	#instVars : [
		'neoJsonMapper'
	],
	#category : #'Gt4LlmCore-Core'
}

{ #category : #'instance creation' }
GtMagriteJSONSchemaNEOJsonMapperVisitor class >> forNeoJsonMapper: aNeoJsonMapper [ 
	^ self new  
		neoJsonMapper: aNeoJsonMapper 
]

{ #category : #accessing }
GtMagriteJSONSchemaNEOJsonMapperVisitor >> addExtraMappingsForDescriptors: targetDescriptions [ 
	| itemName  |
	itemName := String streamContents: [ :s | 
			(targetDescriptions collect: [ :each | 
						(each properties at: 'originalClass' ) name ] )
					asStringOn: s 
					 	delimiter: 'Or' ].
	neoJsonMapper
			for: itemName
			customDo: [ :mapping | 
				mapping
					reader: [ :jsonReader | 
						| aResult propertyNames |
						propertyNames := jsonReader peekPropertyNames asSet .
						aResult := targetDescriptions 
							detect: [ :each | propertyNames = (each children 
								collect: [ :aProperty |
									aProperty accessor readSelector asString ]) asSet  ]
							ifFound: [ :each | 
								jsonReader nextAs: each gtJsonSchemaTypeName]
							ifNone: [  jsonReader parseValue].
						aResult ].
				mapping
					writer: [ :jsonWriter :object | 
						self error: 'Writer should not be used!' ] ]
]

{ #category : #accessing }
GtMagriteJSONSchemaNEOJsonMapperVisitor >> addMappingDecodingStringsFor: aDescription [
	neoJsonMapper
		for: aDescription gtJsonSchemaTypeName
		customDo: [ :mapping | 
			mapping
				reader: [ :jsonReader | aDescription decodeArgument: jsonReader parseValue ].
			mapping
				writer: [ :jsonWriter :object | self error: 'Writer should not be used!' ] ]
]

{ #category : #accessing }
GtMagriteJSONSchemaNEOJsonMapperVisitor >> addMappingForArrayOfEntitiesFor: aDescription [ 
	| itemName |
	itemName := aDescription classes size > 1 
		ifTrue: [ String streamContents: [ :s | 
			(aDescription classes collect: [ :each | each name ] )
					asStringOn: s 
					 	delimiter: 'Or' ] ]
		ifFalse: [ aDescription classes first ] .
	
	neoJsonMapper
		for: (self listMappingNameFor: aDescription)
		customDo: [ :mapping | 
			mapping
				reader: [ :jsonReader | self readListOf: itemName for: aDescription from: jsonReader ].
			mapping
				writer: [ :jsonWriter :object | 
					self error: 'Writer should not be used!' ] ].
]

{ #category : #accessing }
GtMagriteJSONSchemaNEOJsonMapperVisitor >> addMappingWithExplicitContainersFor: aDescription [ 
	| itemName |
	
	self 
		assert:  aDescription classes size > 1  
		description: 'Explicit container only works with multiple classes'.

	itemName := aDescription classes size > 1 
		ifTrue: [ 'EntityFromContainerOfType', (String streamContents: [ :s | 
			(aDescription classes collect: [ :each | each name ] )
					asStringOn: s 
					 	delimiter: 'Or' ]) ]
		ifFalse: [ Error signal: 'Not Supported' ] .
		
	neoJsonMapper
		for: (self listMappingNameFor: aDescription)
		customDo: [ :mapping | 
			mapping
				reader: [ :jsonReader | self readListOf: itemName for: aDescription from: jsonReader ].
			mapping
				writer: [ :jsonWriter :object | 
					self error: 'Writer should not be used!' ] ].

	neoJsonMapper
		for: itemName
		customDo: [ :mapping | 
			mapping reader: [ :jsonReader | 
				| result |
				result := OrderedCollection new.
				jsonReader parseMapKeysDo: [ :key | 
					| value |
					aDescription classes 
						detect: [ :aDomainClass | 
							aDomainClass jsonSchemaLabel = key ]
						ifFound: [ :aDomainClass |
							value := GtLStringEncodedArgumentsError
								prefixing: {key}
								during: [ jsonReader nextAs: aDomainClass ] ]
						ifNone: [ Error signal: 'Schema not found: ', key ].
					result add: value ].
					self 
						assert: result size = 1 
						description: 'Only '.
						
					result first ].
			mapping writer: [ :jsonWriter :map | 
				self error: 'to be implemented' ] ].
]

{ #category : #accessing }
GtMagriteJSONSchemaNEOJsonMapperVisitor >> addMappingsForClasses: aCollectionOfClasses [
	| targetDescriptions |
	
	targetDescriptions := aCollectionOfClasses
		collect: [ :aModelClass | 
			| magritteDescription |
			magritteDescription := aModelClass new 
				magritteDescription.
			magritteDescription properties
				at: 'originalClass'
				put: aModelClass.
			magritteDescription ].
	
	targetDescriptions do: [ :magritteDescription |
			magritteDescription acceptMagritte: self ].

	aCollectionOfClasses size > 1  
		ifTrue: [ 
			self addExtraMappingsForDescriptors: targetDescriptions ].
]

{ #category : #accessing }
GtMagriteJSONSchemaNEOJsonMapperVisitor >> listMappingNameFor: aDescription [
	"One mapping per list property, named with its accessor, so that the reader puts the right property name in front of the locations of an arguments error"

	^ (aDescription gtJsonSchemaTypeName asString , ' '
		, aDescription accessor readSelector asString) asSymbol
]

{ #category : #accessing }
GtMagriteJSONSchemaNEOJsonMapperVisitor >> neoJsonMapper: aNeoJsonMapper [ 
	neoJsonMapper := aNeoJsonMapper 
]

{ #category : #accessing }
GtMagriteJSONSchemaNEOJsonMapperVisitor >> readListOf: anItemName for: aDescription from: aJsonReader [
	"Read all the entries. An arguments error of an entry gets the argument name and the 0-based index in front of its locations and is passed on: GtLStringEncodedArgumentsError class>>#signalProblemsDuring: collects it and resumes it, so that the other entries are read too"

	| anIndex |
	anIndex := 0.
	^ aJsonReader listClass
		streamContents: [ :aStream | 
			aJsonReader
				parseListDo: [ aStream
						nextPut: (GtLStringEncodedArgumentsError
								prefixing: {aDescription accessor readSelector asString.
										anIndex}
								during: [ aJsonReader nextAs: anItemName ]).
					anIndex := anIndex + 1 ] ]
]

{ #category : #accessing }
GtMagriteJSONSchemaNEOJsonMapperVisitor >> valueSchemaFor: aDescription [
	"The NeoJSON mapping that reads the value of aDescription in its container. A to-one relation and a list of objects get their own mapping, named with the accessor, that puts the relation name in front of the locations of an arguments error of the nested objects"

	| aSchema aName |
	((aDescription isKindOf: MAToManyRelationDescription)
		and: [ (aDescription isKindOf: MAToManyScalarRelationDescription) not ])
		ifTrue: [ ^ self listMappingNameFor: aDescription ].
	aSchema := aDescription gtJsonSchemaTypeName.
	(aDescription isKindOf: MAToOneRelationDescription) ifFalse: [ ^ aSchema ].
	aName := ('ToOne ' , aSchema asString , ' ' , aDescription accessor readSelector asString)
			asSymbol.
	neoJsonMapper
		for: aName
		customDo: [ :mapping | 
			mapping
				reader: [ :jsonReader | 
					GtLStringEncodedArgumentsError
						prefixing: {aDescription accessor readSelector asString}
						during: [ jsonReader nextAs: aSchema ] ].
			mapping
				writer: [ :jsonWriter :object | self error: 'Writer should not be used!' ] ].
	^ aName
]

{ #category : #'visiting-description' }
GtMagriteJSONSchemaNEOJsonMapperVisitor >> visitPriorityContainer: aContainer [
	
	neoJsonMapper
		for: aContainer gtJsonSchemaTypeName
		do: [ :mapping | 
			aContainer children do: [ :aDescriptor |
				(mapping mapAccessor: aDescriptor accessor readSelector) 
					valueSchema: (self valueSchemaFor: aDescriptor) ] ].
			
	aContainer children
		do: [ :aDescription | 
			aDescription acceptMagritte: self ].
]

{ #category : #'visiting-description' }
GtMagriteJSONSchemaNEOJsonMapperVisitor >> visitStringEncodedValueDescription: aDescription [
	self addMappingDecodingStringsFor: aDescription
]

{ #category : #'visiting-description' }
GtMagriteJSONSchemaNEOJsonMapperVisitor >> visitStringEncodedValuesDescription: aDescription [
	self addMappingDecodingStringsFor: aDescription
]

{ #category : #'visiting-description' }
GtMagriteJSONSchemaNEOJsonMapperVisitor >> visitToManyRelationDescription: aDescription [

	(aDescription shouldUseExplicitContainerForChildren)
		ifTrue: [
			self addMappingWithExplicitContainersFor: aDescription ]
		ifFalse: [
			self addMappingForArrayOfEntitiesFor: aDescription].
	
	self addMappingsForClasses: aDescription classes.
]

{ #category : #'visiting-description' }
GtMagriteJSONSchemaNEOJsonMapperVisitor >> visitToManyScalarRelationDescription: aDescription [
	neoJsonMapper
		for: aDescription gtJsonSchemaTypeName
		customDo: [ :mapping |
			mapping listOfType: Array ]
]

{ #category : #'visiting-description' }
GtMagriteJSONSchemaNEOJsonMapperVisitor >> visitToOneRelationDescription: aDescription [
	
	self addMappingsForClasses: aDescription classes.
]
