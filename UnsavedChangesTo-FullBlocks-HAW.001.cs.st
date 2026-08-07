'From Cuis7.9 [latest update: #8121] on 7 August 2026 at 5:44:16 pm'!
!classDefinition: #FullBlocksCompiler category: #FullBlocks!
Compiler subclass: #FullBlocksCompiler
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'FullBlocks'!
!classDefinition: #FullBlocksParser category: #FullBlocks!
Parser subclass: #FullBlocksParser
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'FullBlocks'!
!classRenamed: #ClassWithFullBlocksCompiled as: #FullBlocksExamples!
Smalltalk renameClassNamed: #ClassWithFullBlocksCompiled as: #FullBlocksExamples!

!classDefinition: #FullBlocksExamples category: #FullBlocks!
Object subclass: #FullBlocksExamples
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'FullBlocks'!

!FullBlocksCompiler class methodsFor: 'as yet unclassified' stamp: 'HAW 31/Jul/2026, 6:30:41 pm (UTC)'!
parserClass 

	^FullBlocksParser ! !


!FullBlocksParser methodsFor: 'as yet unclassified' stamp: 'HAW 1/Aug/2026, 10:06:49 pm (UTC)'!
encoder
	^encoder ifNil:
		[encoder := EncoderForSistaV1 new]! !


!FullBlocksExamples methodsFor: 'as yet unclassified' stamp: 'HAW 6/Aug/2026, 11:38:29 am (UTC)'!
m1 ^[10] value
"
self >>#m1.

self new m1 
"

! !

!FullBlocksExamples methodsFor: 'as yet unclassified' stamp: 'HAW 6/Aug/2026, 11:39:04 am (UTC)'!
m1: p1 ^[:p2 | 10 + p2 ] value: p1
"
self >>#m1:.

self new m1: 20 
"

! !

!FullBlocksExamples methodsFor: 'as yet unclassified' stamp: 'HAW 6/Aug/2026, 11:47:04 am (UTC)'!
m2: p1 ^[:p2 | | v1 | 
	v1 := 10 + p2.
	v1 factorial ] value: p1
"
self >>#m2:.

self new m2: 30 
"

! !


!FullBlocksExamples class methodsFor: 'as yet unclassified' stamp: 'HAW 31/Jul/2026, 6:26:52 pm (UTC)'!
compilerClass

	^FullBlocksCompiler ! !

!FullBlocksExamples class methodsFor: 'as yet unclassified' stamp: 'HAW 3/Aug/2026, 8:48:01 pm (UTC)'!
defaultMethodTrailerIfLogSource: logSource

	logSource ifFalse: [ ^self defaultMethodTrailer ].
	^CompiledMethodTrailer sourcePointerInFile: 2! !

!methodRemoval: FullBlocksExamples class #defaultMethodTrailer stamp: 'HAW 4/Aug/2026, 11:41:34 pm (UTC)'!
FullBlocksExamples class removeSelector: #defaultMethodTrailer!
!methodRemoval: FullBlocksParser #statements:innerBlock: stamp: 'HAW 3/Aug/2026, 8:21:01 pm (UTC)'!
FullBlocksParser removeSelector: #statements:innerBlock:!
!methodRemoval: FullBlocksParser #blockExpression stamp: 'HAW 3/Aug/2026, 8:20:59 pm (UTC)'!
FullBlocksParser removeSelector: #blockExpression!
