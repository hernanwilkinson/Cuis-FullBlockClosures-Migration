'From Cuis7.9 [latest update: #8121] on 7 August 2026 at 5:44:19 pm'!

!CodeCoverageSourceCodeGenerator methodsFor: 'visiting' stamp: 'HAW 4/Aug/2026, 9:28:48 pm (UTC)'!
visitBlockNode: aBlockNode

	"Add tracing to block nodes.
	I consider a block node covered when all of its statements are covered."

	aBlockNode arguments do: [ :argument | self registerDeclarationSourceRangeOf: argument ].
	self visitIfNotNil: aBlockNode temporariesDeclaration.

	aBlockNode statements: (self addTracingToAll: aBlockNode statements).
	
	aBlockNode = methodNode block ifFalse: [
		self consumeNextSourceRangeFor: aBlockNode.
		self consumeNextSourceRangeFor: (aBlockNode ensureClosureCreationNode: encoder)
		].
	
	^ aBlockNode.! !

