'From Cuis7.9 [latest update: #8121] on 7 August 2026 at 5:44:24 pm'!

!ReplaceIfNilWithPolymorphismParameters methodsFor: 'accessing' stamp: 'HAW 4/Aug/2026, 9:29:12 pm (UTC)'!
sourceRangeFor: aBlockNode in: aMethodNode

	| blockRange encoder |

	encoder := aMethodNode encoder.
	blockRange := encoder 
		rangeForNode: (aBlockNode ensureClosureCreationNode: encoder)
		ifAbsent: [ self shouldNotHappen ].

	^Interval from: blockRange first + 1 to: blockRange last - 1

	! !

