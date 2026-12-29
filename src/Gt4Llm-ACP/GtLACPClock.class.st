"
I answer strictly increasing timestamps for ACP events. When the time source repeats or goes backwards, as a coarse platform clock can, I advance one nanosecond past the last timestamp so that reception order survives sorting by time. {{gtMethod:GtLACPClock class>>#default}} is the shared clock; {{gtMethod:GtLACPClock class>>#use:during:}} replaces it for every process while a block runs (examples). While a process builds a stored session, the clock answers that process the record time of the update it feeds ({{gtClass:GtLACPRecordedTime}}), in that process only.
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
	"The record time while this process builds a stored session (GtLACPRecordedTime), else my default's time."
	^ GtLACPRecordedTime value ifNil: [ self default now ]
]

{ #category : #accessing }
GtLACPClock class >> use: aClock during: aBlock [
	"For examples: aClock is the clock of every process while aBlock runs."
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
