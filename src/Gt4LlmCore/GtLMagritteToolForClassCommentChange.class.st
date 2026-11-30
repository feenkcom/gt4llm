Class {
	#name : #GtLMagritteToolForClassCommentChange,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #magritte }
GtLMagritteToolForClassCommentChange >> classCommentDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Class comment';
		accessor: #classComment;
		kind: String;
		beRequired
]

{ #category : #magritte }
GtLMagritteToolForClassCommentChange >> classNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Class name';
		accessor: #className;
		kind: String;
		addCondition: [ :aValue | aValue trimBoth isNotEmpty ]
			labelled: 'Non empty class name';
		beRequired
]

{ #category : #magritte }
GtLMagritteToolForClassCommentChange >> description [
	^ 'Changes the comment of a class or trait; both take the same arguments and answer the same response. The comment is trimmed and its line endings become CR, as the image stores them; its text is not otherwise changed.

Example JSON arguments:
{
  "className": "MyClass",
  "classComment": "description of the class"
}

Example JSON response:
{
  "changedClassName": "MyClass",
  "status": "changed"
}'
]

{ #category : #magritte }
GtLMagritteToolForClassCommentChange >> name [
	^ 'changeClassOrTraitComment'
]

{ #category : #private }
GtLMagritteToolForClassCommentChange >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	<gsCode: '	| arguments className class classComment originalDescription |
 arguments := aToolCall arguments.
 className := (arguments at: ''className'') trimBoth.
 className = ''Trait'' ifTrue: [
 ^ GtLProblemDomainObject new errorMessage: ''GemStone does not support Trait modification'' ].
 class := GsSession currentSession objectNamed: className asSymbol.
 class ifNil: [ ^ GtLMissingDomainObject new objectName: className ].
 class isBehavior ifFalse: [ ^ GtLProblemDomainObject new errorMessage: ''Target must be a class'' ].
 class isTrait ifTrue: [
 ^ GtLProblemDomainObject new errorMessage: ''GemStone does not support Trait modification'' ].
 classComment := (arguments at: ''classComment'') trimBoth.
 originalDescription := GtLClassDefinitionDescription fromClass: class.
 class comment: classComment.
 ^ GtLClassCommentChangeResult new
 updatedClass: (GtLClassDefinitionDescription fromClass: class);
 originalClass: originalDescription;
 status: ''changed'''>
	| arguments className class classComment originalDescription |
	arguments := aToolCall arguments.

	className := arguments
			at: 'className'
			ifPresent: [ :aString | aString trimBoth ].
	class := className
			asClassIfAbsent: [ ^ GtLMissingDomainObject new objectName: className ].

	classComment := arguments
			at: 'classComment'
			ifPresent: [ :aString | aString trimBoth withInternalLineEndings ].

	originalDescription := GtLClassDefinitionDescription fromClass: class.

	class comment: classComment.

	^ GtLClassCommentChangeResult new
		updatedClass: (GtLClassDefinitionDescription fromClass: class);
		originalClass: originalDescription;
		status: 'changed'
]
