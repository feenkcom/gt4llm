"
I show that ACP timestamps stay strictly increasing under a frozen time source, and that the work graph keeps chronological delegation order when the platform clock cannot tell events apart.
"
Class {
	#name : #GtLACPClockExamples,
	#superclass : #Object,
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #examples }
GtLACPClockExamples >> frozenClock [
	<gtExample>
	<return: #GtLACPClock>
	| frozen clock times |
	frozen := DateAndTime fromString: '2026-01-01T00:00:00Z'.
	clock := GtLACPClock new timeSource: [ frozen ].
	times := (1 to: 3) collect: [ :each | clock now ].
	self assert: times first equals: frozen.
	self
		assert: ((1 to: times size - 1) allSatisfy: [ :i | (times at: i) < (times at: i + 1) ]).
	self assert: times last - frozen equals: (Duration nanoSeconds: 2).
	^ clock
]

{ #category : #examples }
GtLACPClockExamples >> nestedWorkWithFrozenClock [
	<gtExample>
	<return: #GtLACPWorkGraph>
	| graph |
	graph := GtLACPClock
			use: self frozenClock
			during: [ GtLACPWorkGraphExamples new nestedLanesAndReturns ].
	self
		assert: (graph rows collect: #kind) asArray
		equals: #(#prompt #tool #spawn #tool #spawn #tool #spawn #tool #reply #reply #reply #reply).
	self
		assert: ((1 to: graph rows size - 1)
				allSatisfy: [ :i | (graph rows at: i) timestamp < (graph rows at: i + 1) timestamp ]).
	^ graph
]
