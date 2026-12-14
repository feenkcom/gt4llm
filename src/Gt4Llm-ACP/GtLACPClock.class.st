"
I answer strictly increasing timestamps for ACP events. When the time source repeats or goes backwards, as a coarse platform clock can, I advance one nanosecond past the last timestamp so that reception order survives sorting by time. GtLACPClock default is the shared clock; use:during: replaces it for the duration of a block.
"
Class {
	#name : #GtLACPClock,
	#superclass : #Object,
	#instVars : [
		'timeSource',
		'lastTime',
		'mutex'
	],
	#classInstVars : [
		'default'
	],
	#category : #'Gt4Llm-ACP-Core'
}

{ #category : #accessing }
GtLACPClock class >> default [
	^ default ifNil: [ default := self new ]
]

{ #category : #accessing }
GtLACPClock class >> now [
	^ self default now
]

{ #category : #accessing }
GtLACPClock class >> use: aClock during: aBlock [
	| previous |
	previous := default.
	default := aClock.
	^ aBlock ensure: [ default := previous ]
]

{ #category : #initialization }
GtLACPClock >> initialize [
	super initialize.
	mutex := Mutex new.
	timeSource := [ DateAndTime now ]
]

{ #category : #accessing }
GtLACPClock >> now [
	^ mutex
		critical: [ | aTime |
			aTime := timeSource value.
			(lastTime notNil and: [ aTime <= lastTime ])
				ifTrue: [ aTime := lastTime + (Duration nanoSeconds: 1) ].
			lastTime := aTime ]
]

{ #category : #accessing }
GtLACPClock >> timeSource: aBlock [
	timeSource := aBlock
]
