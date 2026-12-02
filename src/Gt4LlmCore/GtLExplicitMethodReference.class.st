"
I am a method reference in three fields: methodClassName, methodName and classSide, with their Magritte descriptions. The method tools used this form before; they now take and answer a {{gtClass:GtLMethodReference}}, written as one string such as Foo class>>#bar.

{{gtMethod:GtLExplicitMethodReference>>#asMethodReference}} converts me. I have no lookup code: it lives in {{gtClass:GtLMethodReference}}.
"
Class {
	#name : #GtLExplicitMethodReference,
	#superclass : #Object,
	#instVars : [
		'methodClassName',
		'methodName',
		'classSide'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #converting }
GtLExplicitMethodReference >> asMethodReference [
	^ GtLMethodReference
		className: self methodClassName
		selector: self methodName
		classSide: self isClassSide
]

{ #category : #accessing }
GtLExplicitMethodReference >> classSide [
	^ classSide
]

{ #category : #accessing }
GtLExplicitMethodReference >> classSide: aBoolean [
	classSide := aBoolean
]

{ #category : #descriptions }
GtLExplicitMethodReference >> classSideDescription [
	<magritteDescription>
	^ MABooleanDescription new
		label: 'Class side';
		accessor: #classSide;
		comment: 'True for a method of the class side.';
		beRequired
]

{ #category : #testing }
GtLExplicitMethodReference >> isClassSide [
	^ classSide = true
]

{ #category : #accessing }
GtLExplicitMethodReference >> methodClassName [
	^ methodClassName
]

{ #category : #accessing }
GtLExplicitMethodReference >> methodClassName: aString [
	methodClassName := aString
]

{ #category : #descriptions }
GtLExplicitMethodReference >> methodClassNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Class name';
		accessor: #methodClassName;
		comment: 'The name of the class or trait, without " class": classSide tells the side.';
		beRequired
]

{ #category : #accessing }
GtLExplicitMethodReference >> methodName [
	^ methodName
]

{ #category : #accessing }
GtLExplicitMethodReference >> methodName: aString [
	methodName := aString
]

{ #category : #descriptions }
GtLExplicitMethodReference >> methodNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Method name';
		accessor: #methodName;
		comment: 'The selector of the method, such as at:put:.';
		beRequired
]
