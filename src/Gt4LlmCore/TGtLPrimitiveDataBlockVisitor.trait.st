"
I give a visitor of primitive data blocks (GtLPrimitiveDataBlock) a visit method for each block class, the selector its #acceptVisitor: sends, and #visitNode: to visit a block. Each visit method defaults to the visit method of the block's superclass, so a visitor overrides only the blocks it treats differently; #visitGtLPrimitiveDataBlock:, for the root, is a subclass responsibility. Used by GtLPrimitiveDataBlockVisitor.
"
Trait {
	#name : #TGtLPrimitiveDataBlockVisitor,
	#category : #'Gt4LlmCore-Data Views'
}

{ #category : #visiting }
TGtLPrimitiveDataBlockVisitor >> visitGtLPrimitiveCompositeJsonArrayDataBlock: aDataBlock [
	^ self visitGtLPrimitiveCompositeJsonDataBlock: aDataBlock
]

{ #category : #visiting }
TGtLPrimitiveDataBlockVisitor >> visitGtLPrimitiveCompositeJsonDataBlock: aDataBlock [
	^ self visitGtLPrimitiveDataBlock: aDataBlock
]

{ #category : #visiting }
TGtLPrimitiveDataBlockVisitor >> visitGtLPrimitiveCompositeJsonGenericDataBlock: aDataBlock [
	^ self visitGtLPrimitiveCompositeJsonDataBlock: aDataBlock
]

{ #category : #visiting }
TGtLPrimitiveDataBlockVisitor >> visitGtLPrimitiveDataBlock: aDataBlock [
	"Visit a data block that no more specific visit method handles; each visitor decides what to answer"

	^ self subclassResponsibility
]

{ #category : #visiting }
TGtLPrimitiveDataBlockVisitor >> visitGtLPrimitiveDocumentDataBlock: aDataBlock [
	^ self visitGtLPrimitiveDataBlock: aDataBlock
]

{ #category : #visiting }
TGtLPrimitiveDataBlockVisitor >> visitGtLPrimitiveImageDataBlock: aDataBlock [
	^ self visitGtLPrimitiveDataBlock: aDataBlock
]

{ #category : #visiting }
TGtLPrimitiveDataBlockVisitor >> visitGtLPrimitiveJsonArrayDataBlock: aDataBlock [
	^ self visitGtLPrimitiveStandaloneJsonBlock: aDataBlock
]

{ #category : #visiting }
TGtLPrimitiveDataBlockVisitor >> visitGtLPrimitiveJsonBareDataBlock: aDataBlock [
	^ self visitGtLPrimitiveStandaloneJsonBlock: aDataBlock
]

{ #category : #visiting }
TGtLPrimitiveDataBlockVisitor >> visitGtLPrimitiveJsonDataBlock: aDataBlock [
	^ self visitGtLPrimitiveStandaloneJsonBlock: aDataBlock
]

{ #category : #visiting }
TGtLPrimitiveDataBlockVisitor >> visitGtLPrimitiveJsonDictionaryDataBlock: aDataBlock [
	^ self visitGtLPrimitiveJsonDataBlock: aDataBlock
]

{ #category : #visiting }
TGtLPrimitiveDataBlockVisitor >> visitGtLPrimitiveMessageDataBlock: aDataBlock [
	^ self visitGtLPrimitiveDataBlock: aDataBlock
]

{ #category : #visiting }
TGtLPrimitiveDataBlockVisitor >> visitGtLPrimitiveStandaloneJsonBlock: aDataBlock [
	^ self visitGtLPrimitiveDataBlock: aDataBlock
]

{ #category : #visiting }
TGtLPrimitiveDataBlockVisitor >> visitNode: aDataBlock [
	^ aDataBlock acceptVisitor: self
]
