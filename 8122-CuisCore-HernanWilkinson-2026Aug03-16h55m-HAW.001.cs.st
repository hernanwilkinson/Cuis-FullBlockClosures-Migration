'From Cuis7.9 [latest update: #8121] on 7 August 2026 at 5:30:48 pm'!
!classDefinition: #BytecodeEncoder category: #'Compiler-Kernel'!
Encoder subclass: #BytecodeEncoder
	instanceVariableNames: 'stream position rootNode blockExtentsToLocals blockMethod '
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Compiler-Kernel'!
!classDefinition: #CompiledCode category: #'Kernel-Methods'!
ByteArray variableByteSubclass: #CompiledCode
	instanceVariableNames: ''
	classVariableNames: 'LargeFrame PreferredBytecodeSetEncoderClass PrimaryBytecodeSetEncoderClass SecondaryBytecodeSetEncoderClass SmallFrame'
	poolDictionaries: ''
	category: 'Kernel-Methods'!

!CompiledCode commentStamp: 'eem 2/27/2018 12:23' prior: 0!
CompiledCode instances are methods suitable for execution by the virtual machine.  Instances of CompiledCode and its subclasses are the only objects in the system that have both indexable pointer fields and indexable 8-bit integer fields.  The pointer fields are used for literals and metadata, and the bytes are used for bytecodes and a variety of encoded informaton such as source code, source code position, etc.  The first part of a CompiledCode object is pointers, the second part is bytes.  CompiledCode inherits from ByteArray to avoid duplicating some of ByteArray's methods, not because a CompiledCode is-a ByteArray.Instance variables: *indexed* (no named inst vars)Class variables:SmallFrame								- the number of stack slots in a small frame ContextLargeFrame							- the number of stack slots in a large frame ContextPrimaryBytecodeSetEncoderClass		- the encoder class that defines the primary instruction setSecondaryBytecodeSetEncoderClass	- the encoder class that defines the secondary instruction setThe current format of a CompiledCode object is as follows:	header (4 or 8 bytes, SmallInteger)	literals (4 or 8 bytes each, Object, see "The last literal..." below)	bytecodes  (variable, bytes)	trailer (variable, bytes)The header is a SmallInteger (which in the 32-bit system has 31 bits, and in the 64-bit system, 61 bits) in the following format:	(index 0)		15 bits:	number of literals (#numLiterals)	(index 15)		  1 bit:	jit without counters - reserved for methods that have been optimized by Sista	(index 16)		  1 bit:	has primitive	(index 17)		  1 bit:	whether a large frame size is needed (#frameSize => either SmallFrame or LargeFrame)	(index 18)		  6 bits:	number of temporary variables (#numTemps)	(index 24)		  4 bits:	number of arguments to the method (#numArgs)	(index 28)		  2 bits:	reserved for an access modifier (00-unused, 01-private, 10-protected, 11-public), although accessors for bit 29 exist (see #flag).	sign bit:		  1 bit: selects the instruction set, >= 0 Primary, < 0 Secondary (#signFlag)If the method has a primitive then the first bytecode of the method must be a callPrimitive: bytecode that encodes the primitive index.  This bytecode can encode a primitive index from 0 to 65535.The trailer is an encoding of an instance of CompiledMethodTrailer.  It is typically used to encode the index into the source files array of the method's source, but may be used to encode other values, e.g. tempNames, source as a string, etc.  See the class CompiledMethodTrailer.While there are disadvantages to this "flat" representation (it is impossible to add named instance variables to CompiledCode or its subclasses, but it is possible indirectly; see AdditionalMethodState) it is effective for interpreters.  It means that both bytecodes and literals can be fetched directly from a single method object, and that only one object, the method, must be saved and restored on activation and return.  A more natural representation, in which there are searate instance variables for the bytecode, and (conveniently) the literals, requires either much more work on activation and return setting up references to the literals and bytecodes, or slower access to bytecodes and literals, indirecting on each access.The last literal of a CompiledCode object is reserved for special use by the kernel and/or the virtual machine.  In CompiledMethod instances it must either be the methodClassAssociation, used to implement super sends, or nil, if the method is anonymous. In CompiledBlock it is to be used for a reference to the enclosing method or block object.By convention, the penultimate literal is reserved for special use by the kernel. In CompiledMethod instances it must either be the method selector, or an instance of AdditionalMethodState which holds the selector and any pragmas or properties in the method.  In CompiledBlock it is reserved for use for an AdditionalMethodState.Note that super sends in CompiledBlock instances do not use a methodClass association, but expect a directed supersend bytecode, in which the method class (the subclass of the class in which to start the lookup) is a literal.  Logically when we switch to a bytecode set that supports the directed super send bytecode, and discard the old super send bytecodes, we can use the last literal to store the selector or the enclosing method/block or an AdditionalMethodState, and the AdditionalMethodState can hold the selector and/or the enclosing method/block.!

!classDefinition: #CompiledBlock category: #'Kernel-Methods'!
CompiledCode variableByteSubclass: #CompiledBlock
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Kernel-Methods'!

!CompiledBlock commentStamp: 'eem 2/27/2018 12:27' prior: 0!
CompiledBlock instances are blocks suitable for interpretation by the virtual machine.  They are a specialization of CompiledCode.  This requires both bytecode set and compiler support.  The V3 bytecode (EncoderForV3PlusClosures) does not provide support for CompiledBlock.  The SistaV1 set does (EncoderForSistaV1).The last literal in a CompiledBlock is reserved for a reference to its enclosing CompiledBlock or CompiledMethod.  Super sends in CompiledBlocks must use the directed super send bytecode.  By convention the penultimate literal of a method is either its selector or an instance of AdditionalMethodState.  AdditionalMethodState may be used to add instance variables to a method, albeit ones held in the method's AdditionalMethodState.  Subclasses of CompiledBlock that want to add state should subclass AdditionalMethodState to add the state they want, and implement methodPropertiesClass on the class side of the CompiledBlock subclass to answer the specialized subclass of AdditionalMethodState.  Enterprising programmers are encouraged to try and implement this support automatically through suitable modifications to the compiler and class builder.!

!classDefinition: #CompiledMethod category: #'Kernel-Methods'!
CompiledCode variableByteSubclass: #CompiledMethod
	instanceVariableNames: ''
	classVariableNames: 'LargeFrame PreferredBytecodeSetEncoderClass SmallFrame '
	poolDictionaries: ''
	category: 'Kernel-Methods'!
!classDefinition: #FullBlockClosure category: #'Kernel-Methods'!
BlockClosure variableSubclass: #FullBlockClosure
	instanceVariableNames: 'receiver'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Kernel-Methods'!

!FullBlockClosure commentStamp: 'eem 5/1/2020 10:24' prior: 0!
Instances of FullBlockClosure represent blocks, a sequence of statements inside square brackets that can be evaluated at any time via one of the value messages (value, value:, value:value:, ..., valueWithArguments:), which answer their last statement.  Blocks therefore allow deferred evaluation and so are used to build control structures where a sequence of statements are evaluated or not depending on other values in the program.FullBlockClosure is a refinement of BlockClosure that allows the block to use its own method to hold its code instead of embedding that code within its home method.Instance Variables (inherited)	numArgs			<SmallInteger> 	outerContext:		<Context|nil> 	startpcOrMethod	<CompiledBlock>Instance Variables	receiver:			<Object>numArgs	- the number of arguments the block expects. This is superfluous; the number of arguments can be obtained from the receiver's compiledBlock.outerContext	- the Context of the method or block activation in which the receiver is created.compiledBlock(startpcOrMethod)	- reused to refer to the CompiledBlock that implements the receiver's code.receiver	- the receiver of the message that created the block's home method activation.Implementation notes:A FullBlockClosure is a closure that can be independent of any outerContext if desired.  It has its own method (reusing the startpcOrMethod inst var) and its own receiver.  outerContext can be either a Context or nil.This closure design, implemented by Eliot Miranda and Clement Bera along with the Sista work, aims to simplify the block closure model while enhacing its capabilities. It allows lazy decompilation of closures and fast machine code dispatch in Cog's JIT, while allowing inlining of methods and blocks to be independent from their enclosing blocks.At closure creation time, the Sista closure creation bytecode specifies:- the compiledBlock to execute when executing this block's code (in the literal frame)- if the receiver is the current receiver or a receiver passed on stack before the copied values.- if the closure needs an outerContext. outerContexts are used for non local returns and debugging. Blocks with non-local (up arrow) returns have to set their outerContext. For other blocks (97% of blocks), it's a trade-off between performance and debuggability.!

!classDefinition: #CompiledMethodTrailer category: #'Kernel-Methods'!
Object subclass: #CompiledMethodTrailer
	instanceVariableNames: 'data encodedData kind size method'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Kernel-Methods'!

!CompiledMethodTrailer commentStamp: 'ul 12/31/2009 19:03' prior: 0!
I am responsible for encoding and decoding various kinds of compiled method trailer data.I should not expose any binary data outside of myself, so all tools which working with compiled methodsshould ask me to encode the meta-data, they want to be added to the compiled method trailer, as well as retrieve it.To add a new kind of trailer, you should give it a proper name and define it in the #trailerKinds method at my class side.Then you need to implement a corresponding #encode<your name> and #decode<your name> methods at instance side. Then add any public accessor methods, which will use a newly introduced trailer kind for communicating with outer layer(s). And finally evaluate: self generateTrailerKindDecoders.An encodeXXX methods should store result (byte array) into encodedData instance variable.A decodeXXX methods should read the data from compiled method instance, held by 'method' ivar,and always set 'size' ivar (denoting a total length of trailer in compiled method) and optionally 'data' ivar which should keep a decoded data, ready to be used by outer layer(s) using accessor method(s) you providing.The kind of compiled method trailer is determined by the last byte of compiled method.The byte format used is following: 	"2rkkkkkkdd"where 'k' bits stands for 'kind' , allowing totally 64 different kinds of method trailerand 'd' bits is data.Following is the list of currently defined trailer kinds:NoTrailer , k = 000000, dd unusedmethod has no trailer, and total trailer size bytes is always 1ClearedTrailer, k = 000001, method has cleared trailer (it was set to something else, but then cleared) dd+1  determines the number of bytes for size field, and size is a total length of trailer bytesSo a total length of trailer is: 1 + (dd + 1) + sizeTempsNamesQCompress, k = 000010the trailer contains a list of method temp names,  compressed using qCompress: method. dd+1  determines the number of bytes for size field, and size is a number of bytes of compressed buffer.So a total length of trailer is:  1 + (dd + 1) + sizeTempsNamesZip, k = 000011the trailer contains a list of method temp names,  compressed using GZIP compression method. dd+1  determines the number of bytes for size field, and size is a number of bytes of compressed bufferSo a total length of trailer is: 1 + (dd + 1) + sizeSourceBySelector, k = 000100the trailer indicates , that method source is determined by a class + selector where it is installed to. Trailer size = 1.SourceByStringIdentifier, k = 000101the trailer indicates , that method source is determined by a class + some ByteString identifier. dd+1  determines the number of bytes for size of ByteString identifier, and size is number of bytes of string.A total length of trailer is:  1 + (dd + 1) + sizeEmbeddedSourceQCompress, k = 000110the trailer contains an utf-8 encoded method source code, compressed using qCompress methoddd+1  determines the number of bytes for size field, and size is a number of bytes of compressed source codeA total length of trailer is:  1 + (dd + 1) + sizeEmbeddedSourceZip, k = 000111the trailer contains an utf-8 encoded method source code, comressed using GZIP dd+1  determines the number of bytes for size field, and size is a number of bytes of compressed bufferA total length of trailer is:  1 + (dd + 1) + sizeVarLengthSourcePointer, k = 001000the trailer is variable-length encoded source pointer. dd bits is unused.ExtendedKind, k = 001001the next byte of trailer (one that prepends the last byte of compiled method)denotes an extended kind of trailer, allowing to use additional 256 kinds of encoding method's trailer in future. SourcePointer, k = 111111 the trailer is encoded source pointer. Total trailer size is 4-bytes (this kind of encoding is backwards compatible with most of existing compiled methods)!

!classDefinition: #InstructionPrinter category: #'Kernel-Methods'!
InstructionClient subclass: #InstructionPrinter
	instanceVariableNames: 'method scanner stream oldPC innerIndents indent printPC indentSpanOfFollowingJump fullBlockRecursionSelector '
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Kernel-Methods'!

!Object methodsFor: 'literals' stamp: 'HAW 6/Aug/2026, 11:46:16 am (UTC)'!
allLiteralsDo: aBlock scanForSpecial: aBoolean
	"Backstop. Avoid bytecode scanning in CompiledCode and below"
	
	self allLiteralsDo: aBlock.! !


!BytecodeEncoder methodsFor: 'as yet unclassified' stamp: 'HAW 3/Aug/2026, 9:24:29 pm (UTC)'!
allLiteralsForBlockMethod
	addedSelectorAndMethodClassLiterals ifFalse:
		[addedSelectorAndMethodClassLiterals := true.
		"Put the optimized selectors in literals so as to browse senders more easily"
		optimizedSelectors := optimizedSelectors reject: [:e| literalStream originalContents hasLiteral: e].
		optimizedSelectors isEmpty ifFalse: [
			"Use one entry per literal if enough room, else make anArray"
			literalStream position + optimizedSelectors size + 2 >= self maxNumLiterals
				ifTrue: [self litIndex: optimizedSelectors asArray]
				ifFalse: [optimizedSelectors do: [:e | self litIndex: e]]].
		"Add a slot for outerCode"
		self litIndex: nil].
	^literalStream contents! !

!BytecodeEncoder methodsFor: 'as yet unclassified' stamp: 'HAW 3/Aug/2026, 9:05:38 pm (UTC)'!
blockLiteralFor: aBlockNode
	"Answer a new CompiledBlock for the code in aBlockNode"
	^self reindexingLiteralsDo:
		[self shallowCopy resetForFullBlockGeneration
			generateBlockMethodOfClass: CompiledBlock
			trailer: CompiledMethodTrailer empty
			from: aBlockNode]! !

!BytecodeEncoder methodsFor: 'as yet unclassified' stamp: 'HAW 3/Aug/2026, 9:21:32 pm (UTC)'!
generateBlockMethodOfClass: aCompiledBlockClass trailer: trailer from: blockNode
	"Generate a CompiledBlock for the block whose parse tree is blockNode."

	"The closure analysis should already have been done."
	| blkSize header literals locals method nLits stack |
	self assert: blockNode blockExtent notNil.
	self assert: rootNode notNil.
	blkSize := blockNode sizeCodeForEvaluatedFullClosureValue: self.
	locals := blockNode localsNodes.
	self noteBlockExtent: blockNode blockExtent hasLocals: locals.
	header := self computeMethodHeaderForNumArgs: blockNode arguments size
					numTemps: locals size
					numLits: (nLits := (literals := self allLiteralsForBlockMethod) size)
					primitive: 0.
	method := trailer
					createMethod: blkSize
					class: aCompiledBlockClass
					header: header.
	1 to: nLits do:
		[:lit |
		(method literalAt: lit put: (literals at: lit)) isCompiledCode ifTrue:
			[(literals at: lit) outerCode: method]].
	self streamToMethod: method.
	stack := ParseStack new init.
	stack position: method numTemps.
	blockMethod := method. "For BytecodeEncoder>>pc & BytecodeEncoder>>nextPC"
	[blockNode emitCodeForEvaluatedFullClosureValue: stack encoder: self]
		on: Error "If an attempt is made to write too much code the method will be asked"
		do: [:ex|  "to grow, and the grow attempt will fail in CompiledCode class>>#newMethodViaNewError"
			ex signalerContext sender method = (CompiledCode class>>#newMethodViaNewError)
				ifTrue: [^self error: 'Compiler code size discrepancy']
				ifFalse: [ex pass]].
	stack position ~= (method numTemps + 1) ifTrue:
		[^self error: 'Compiler stack discrepancy'].
	stream position ~= (method size - trailer size) ifTrue:
		[^self error: 'Compiler code size discrepancy'].
	method needsFrameSize: stack size - method numTemps.
	^method! !

!BytecodeEncoder methodsFor: 'as yet unclassified' stamp: 'HAW 3/Aug/2026, 8:55:56 pm (UTC)'!
generateMethodOfClass: aCompiledMethodClass trailer: trailer from: methodNode
	"The receiver is the root of a parse tree. Answer an instance of aCompiledMethodClass.
	 The argument, trailer, is arbitrary but is typically either the reference to the source code
	 that is stored with every CompiledMethod, or an encoding of the method's temporary names."

	| primErrNode blkSize nLits locals literals header method stack |
	primErrNode := methodNode primitiveErrorVariableName ifNotNil:
						[self fixTemp: methodNode primitiveErrorVariableName].
	methodNode ensureClosureAnalysisDone.
	self rootNode: methodNode. "this is for BlockNode>>sizeCodeForClosureValue:"
	blkSize := (methodNode block sizeCodeForEvaluatedValue: self)
				+ (methodNode primitive > 0
					ifTrue: [self sizeCallPrimitive: methodNode primitive]
					ifFalse: [0])
				+ (primErrNode
					ifNil: [0]
					ifNotNil:
						[primErrNode
							index: methodNode arguments size + methodNode temporaries size;
							sizeCodeForStore: self "The VM relies on storeIntoTemp: (129)"]).
	locals := methodNode arguments, methodNode temporaries, (primErrNode ifNil: [#()] ifNotNil: [{primErrNode}]).
	self noteBlockExtent: methodNode block blockExtent hasLocals: locals.
	header := self computeMethodHeaderForNumArgs: methodNode arguments size
					numTemps: locals size
					numLits: (nLits := (literals := self allLiterals) size)
					primitive: methodNode primitive.
	method := trailer
					createMethod: blkSize
					class: aCompiledMethodClass
					header: header.
	1 to: nLits do:
		[:lit |
		(method literalAt: lit put: (literals at: lit)) isCompiledCode ifTrue:
			[(literals at: lit) outerCode: method]].
	self streamToMethod: method.
	stack := ParseStack new init.
	methodNode primitive > 0 ifTrue:
		[self genCallPrimitive: methodNode primitive].
	primErrNode ifNotNil:
		[primErrNode emitCodeForStore: stack encoder: self].
	stack position: method numTemps.
	[methodNode block emitCodeForEvaluatedValue: stack encoder: self]
		on: Error "If an attempt is made to write too much code the method will be asked"
		do: [:ex|  "to grow, and the grow attempt will fail in CompiledCode class>>#newMethodViaNewError"
			ex signalerContext sender method = (CompiledCode class>>#newMethodViaNewError)
				ifTrue: [^self error: 'Compiler code size discrepancy']
				ifFalse: [ex pass]].
	stack position ~= (method numTemps + 1) ifTrue:
		[^self error: 'Compiler stack discrepancy'].
	stream position ~= (method size - trailer size) ifTrue:
		[^self error: 'Compiler code size discrepancy'].
	method needsFrameSize: stack size - method numTemps.
	^method! !

!BytecodeEncoder methodsFor: 'as yet unclassified' stamp: 'HAW 3/Aug/2026, 9:06:15 pm (UTC)'!
reindexingLiteralsDo: aBlock
	"Reset any and all literals so that they will be given new indices in
	 the literalStream during aBlock (which will be used to generate a
	 nested block method).  Afterwards restore those same literals to
	 their original state, and reset any and all new literals added during
	 aBlock  so that they will be given new indices if used subsequently."
	| savedNodes saveBlock |
	savedNodes := IdentityDictionary new.
	saveBlock := [:node|
					savedNodes at: node put: node shallowCopy.
					node resetForBlockGeneration].
	litSet do: saveBlock.
	litIndSet do: saveBlock.
	selectorSet do: saveBlock.
	^aBlock ensure:
		[| restoreBlock |
		 restoreBlock := [:node|
							savedNodes
								at: node
								ifPresent: [:copy| node resetFromCopy: copy]
								ifAbsent: [node resetForBlockGeneration]].
		 litSet do: restoreBlock.
		 litIndSet do: restoreBlock.
		 selectorSet do: restoreBlock]! !

!BytecodeEncoder methodsFor: 'as yet unclassified' stamp: 'HAW 3/Aug/2026, 9:19:22 pm (UTC)'!
resetForFullBlockGeneration
	literalStream := WriteStream on: (Array new: 8).
	addedSelectorAndMethodClassLiterals := false.
	optimizedSelectors := Set new! !

!BytecodeEncoder methodsFor: 'as yet unclassified' stamp: 'HAW 4/Aug/2026, 9:30:22 pm (UTC)'!
sizePushFullClosure: compiledBlockLiteralIndex numCopied: numCopied
	^self sizeOpcodeSelector: #genPushFullClosure:numCopied:
		withArguments: {compiledBlockLiteralIndex. numCopied}! !

!BytecodeEncoder methodsFor: 'as yet unclassified' stamp: 'HAW 3/Aug/2026, 9:22:53 pm (UTC)'!
sizeReturnNilToCaller
	^self sizeOpcodeSelector: #genReturnNilToCaller withArguments: #()! !


!BlockNode methodsFor: 'as yet unclassified' stamp: 'HAW 3/Aug/2026, 9:04:44 pm (UTC)'!
createBlockLiteral: encoder
	^self
		reindexingLocalsDo: [encoder blockLiteralFor: self]
		encoder: encoder! !

!BlockNode methodsFor: 'as yet unclassified' stamp: 'HAW 3/Aug/2026, 9:25:04 pm (UTC)'!
emitCodeForEvaluatedFullClosureValue: stack encoder: encoder
	| position |
	position := stack position.
	self emitCodeExceptLast: stack encoder: encoder.
	((statements last isJust: NodeNil)
	 and: [self returns not])
		ifTrue:
			[stack push: 1.
			 encoder genReturnNilToCaller.
			 pc := encoder pc]
		ifFalse:
			[statements last emitCodeForBlockValue: stack encoder: encoder.
			 self returns ifFalse:
				[encoder genReturnTopToCaller.
				 pc := encoder pc]].
	self assert: stack position - 1 = position! !

!BlockNode methodsFor: 'as yet unclassified' stamp: 'HAW 4/Aug/2026, 10:10:32 pm (UTC)'!
emitCodeForFullBlockValue: stack encoder: encoder
	copiedValues do:
		[:copiedValue| copiedValue emitCodeForValue: stack encoder: encoder].
	closureCreationNode pc: encoder nextPC.
	encoder
		genPushFullClosure: closureCreationNode index
		numCopied: copiedValues size.
	stack
		pop: copiedValues size;
		push: 1! !

!BlockNode methodsFor: 'as yet unclassified' stamp: 'HAW 3/Aug/2026, 9:23:23 pm (UTC)'!
localsNodes
	"Answer the correctly ordered sequence of local nodes (arguments and temporaries) in the receiver."
	^arguments asArray, copiedValues, temporaries! !

!BlockNode methodsFor: 'as yet unclassified' stamp: 'HAW 3/Aug/2026, 9:22:26 pm (UTC)'!
sizeCodeForEvaluatedFullClosureValue: encoder
	"The closure value primitives push the arguments and the copied values.
	 The compiler guarantees that any copied values come before all local temps.
	 So on full closure activation we need do nothing."
	((statements last isJust: NodeNil)
	 and: [self returns not]) ifTrue:
		[^(self sizeCodeExceptLast: encoder)
		 + encoder sizeReturnNilToCaller].
	^(self sizeCodeForEvaluatedValue: encoder)
	+ (self returns ifTrue: [0] ifFalse: [encoder sizeReturnTopToCaller])! !


!MethodNode methodsFor: 'accessing' stamp: 'HAW 4/Aug/2026, 10:00:06 pm (UTC)'!
primitive
	
	^primitive! !


!LeafNode methodsFor: 'code generation' stamp: 'eem 11/Jul/2024, 5:23:00 pm (UTC)'!
resetFromCopy: aLeafNode
	"Reset the state of the recever to match that of the argument.
	 This is used to reset nodes that may have been repurposed
	 while generating the compiled method for a full block."

	code := aLeafNode code.
	index := aLeafNode index! !

!LeafNode methodsFor: 'as yet unclassified' stamp: 'HAW 3/Aug/2026, 9:44:05 pm (UTC)'!
index
	"Answer the index of the receiver, which has various uses depending on the class of the receiver."

	^index! !


!LiteralNode methodsFor: 'code generation' stamp: 'eem 6/Jan/2018, 4:10:00 pm (UTC)'!
resetForBlockGeneration
	"Reset the receiver to an unassigned state such that its index
	 in the encoder's literalStream is as yet to be determined."
	code := LdLitType negated.
	index := nil! !


!SelectorNode methodsFor: 'code generation' stamp: 'eem 6/Jan/2018, 4:10:00 pm (UTC)'!
resetForBlockGeneration
	"Reset the receiver to an unassigned state such that its index
	 in the encoder's literalStream is as yet to be determined."
	code := SendType negated.
	index := nil! !


!SpecialSelectorNode methodsFor: 'code generation' stamp: 'eem 6/Jan/2018, 4:10:00 pm (UTC)'!
resetForBlockGeneration
	"Reset the receiver to an unassigned state such that its index
	 in the encoder's literalStream is as yet to be determined."
	index := nil! !


!LiteralVariableNode methodsFor: 'code generation' stamp: 'eem 6/Jan/2018, 4:09:00 pm (UTC)'!
resetForBlockGeneration
	"Reset the receiver to an unassigned state such that its index
	 in the encoder's literalStream is as yet to be determined."
	code := LdLitIndType negated.
	index := nil! !


!TempVariableNode methodsFor: 'code generation' stamp: 'eem 11/Jul/2024, 5:24:00 pm (UTC)'!
resetFromCopy: aFieldNode
	"Reset the state of the recever to match that of the argument.
	 This is used to reset nodes that may have been repurposed
	 while generating the compiled method for a full block.
	 Temps are managed via the reindexingLocalsDo:encoder: route,
	 not via reindexingLiteralsDo:."
	self shouldNotImplement! !


!CompiledCode methodsFor: 'comparing' stamp: 'eem 13/Jan/2018, 10:12:00 pm (UTC)'!
= aMethod
	"Answer whether the receiver implements the same code as the argument, aMethod.
	 Here ``same code'' means that if the receiver's source is compiled with the same
	 compiler it should produce the same sequence of bytecodes and literals, same
	 trailer and same properties.  Hence this definition of #= (only one of many plausible
	 definitions) can be used to quickly identify changes in the compiler's output."
	self == aMethod ifTrue:
		[^true].
	(aMethod isCompiledCode
	 and: [self size = aMethod size
	 and: [self header = aMethod header]]) ifFalse:"N.B. includes numLiterals comparison."
		[^false].
	self initialPC to: self endPC do:
		[:i | (self at: i) = (aMethod at: i) ifFalse: [^false]].
	^self hasSameLiteralsAs: aMethod! !

!CompiledCode methodsFor: 'comparing' stamp: 'eem 13/Jan/2018, 10:10:00 pm (UTC)'!
hasSameLiteralsAs: aMethod
	"Answer whether the receiver has the same sequence of literals as the argument."
	self subclassResponsibility! !

!CompiledCode methodsFor: 'comparing' stamp: 'ul 13/Sep/2021, 10:31:00 pm (UTC)'!
hash
	"CompiledCode>>#= compares code, i.e. same literals and same bytecode.
	 So we look at the size, the header and some bytes between initialPC and endPC,
	 but neither selector nor methodClass because the #= does not either..
	 Note that we must override ByteArray>>#hash which looks at all bytes of the receiver.
	 Using bytes from the pointer part of a CompiledCode can lead to a variable hash
	 if and when when the GC moves literals in the receiver."

	| initialPC endPC hash |
	initialPC := self initialPC.
	endPC := self endPC.
	hash := (((self size hashMultiply + self header) hashMultiply + initialPC) hashMultiply + endPC) hashMultiply.
	"sample approximately 20 bytes"
	initialPC to: endPC by: (endPC - initialPC // 20 max: 1) do:
		[:i| hash := (hash + (self at: i)) hashMultiply].
	^hash

	"(CompiledCode>>#hash) hash"! !

!CompiledCode methodsFor: 'converting' stamp: 'ul 8/Dec/2010, 6:24:00 am (UTC)'!
asString

	^self printString! !

!CompiledCode methodsFor: 'accessing' stamp: 'eem 14/May/2015, 8:30:00 pm (UTC)'!
at: index ifAbsent: exceptionBlock 
	"Answer the element at my position index. If I do not contain an element 
	at index, answer the result of evaluating the argument, exceptionBlock."

	(index <= self size  and: [self initialPC <= index]) ifTrue: [^self at: index].
	^exceptionBlock value! !

!CompiledCode methodsFor: 'accessing' stamp: 'HAW 5/Aug/2026, 8:03:39 pm (UTC)'!
bytecodeSetName
	^self encoderClass name copyReplaceAll: 'EncoderFor' with: ''
	"^self encoderClass bytecodeSetName"! !

!CompiledCode methodsFor: 'accessing' stamp: 'eem 20/Aug/2009, 2:43:00 pm (UTC)'!
clearFlag
	"Clear the user-level flag bit"

	self objectAt: 1 put: (self header bitAnd: (1 << 29) bitInvert)! !

!CompiledCode methodsFor: 'accessing' stamp: 'eem 19/Feb/2012, 1:59:00 pm (UTC)'!
clearSignFlag
	"Clear the sign flag bit.  The sign flag bit may be
	 used by the VM to select an alternate bytecode set."

	self signFlag ifTrue:
		[self objectAt: 1 put: self header - SmallInteger minVal]! !

!CompiledCode methodsFor: 'accessing' stamp: 'eem 5/Aug/2014, 11:52:00 pm (UTC)'!
encoderClass
	"Answer the encoder class that encoded the bytecodes in this method.
	 The sign flag bit is used by the VM to select a bytecode set.  This formulation
	 may seem odd but this has to be fast, so no property probe unless needed."

	^self header >= 0
		ifTrue: 
			[PrimaryBytecodeSetEncoderClass]
		ifFalse:
			[PrimaryBytecodeSetEncoderClass == SecondaryBytecodeSetEncoderClass
				ifTrue: "Support for testing prior to installing another set"
					[(self propertyValueAt: #encoderClass) ifNil: [SecondaryBytecodeSetEncoderClass]]
				ifFalse:
					[SecondaryBytecodeSetEncoderClass]]! !

!CompiledCode methodsFor: 'accessing' stamp: 'Igor.Stasenko 20/Dec/2009, 10:04:00 pm (UTC)'!
endPC
	"Answer the index of the last bytecode."
	^ self trailer endPC
! !

!CompiledCode methodsFor: 'accessing' stamp: 'eem 20/Aug/2009, 2:42:00 pm (UTC)'!
flag
	"Answer the user-level flag bit"

	^((self header bitShift: -29) bitAnd: 1) = 1! !

!CompiledCode methodsFor: 'accessing' stamp: 'di 24/Oct/1999, 1:00:00 am (UTC)'!
frameSize
	"Answer the size of temporary frame needed to run the receiver."
	"NOTE:  Versions 2.7 and later use two sizes of contexts."

	(self header noMask: 16r20000)
		ifTrue: [^ SmallFrame]
		ifFalse: [^ LargeFrame]
! !

!CompiledCode methodsFor: 'accessing' stamp: 'eem 23/Mar/2017, 5:33:00 pm (UTC)'!
hasNoCountersFlag
	"The Cog Sista VMs interpret bit 16 of the method header as suppressing the generation of performance counters."
	^self header anyMask: 16r8000! !

!CompiledCode methodsFor: 'accessing' stamp: 'jar 15/Feb/2023, 12:29:00 am (UTC)'!
homeMethod
	"Answer the home method associated with the receiver.
	 This is polymorphic with BlockClosure, CompiledCode, Context etc."

	^self method! !

!CompiledCode methodsFor: 'accessing' stamp: 'di 29/Jun/2004, 3:28:00 pm (UTC)'!
initialPC
	"Answer the program counter for the receiver's first bytecode."

	^ (self numLiterals + 1) * Smalltalk wordSize + 1
! !

!CompiledCode methodsFor: 'accessing' stamp: 'eem 23/Mar/2017, 2:14:00 pm (UTC)'!
method
	"Answer the home method associated with the receiver."

	^self subclassResponsibility! !

!CompiledCode methodsFor: 'accessing' stamp: 'eem 2/Jan/2018, 8:03:00 pm (UTC)'!
methodClass
	"Answer the class that I am installed in."
	^self subclassResponsibility! !

!CompiledCode methodsFor: 'accessing' stamp: 'ar 2/Jun/1998, 7:26:00 pm (UTC)'!
numArgs
	"Answer the number of arguments the receiver takes."

	^ (self header bitShift: -24) bitAnd: 16r0F! !

!CompiledCode methodsFor: 'accessing' stamp: 'eem 22/Jan/2015, 6:49:00 pm (UTC)'!
numLiterals
	"Answer the number of literals used by the receiver."
	^self header bitAnd: 16r7FFF! !

!CompiledCode methodsFor: 'accessing' stamp: ''!
numTemps
	"Answer the number of temporary variables used by the receiver."
	
	^ (self header bitShift: -18) bitAnd: 16r3F! !

!CompiledCode methodsFor: 'accessing' stamp: 'eem 1/Aug/2014, 9:12:00 am (UTC)'!
protocol
	^self methodClass ifNotNil:
		[:class|
		self selector ifNotNil:
			[:selector|
			class whichCategoryIncludesSelector: selector]]! !

!CompiledCode methodsFor: 'accessing' stamp: 'eem 20/May/2012, 2:45:00 pm (UTC)'!
referredInstVars
	"Answer a Set of the inst var names the receiver accesses."
	| allInstVarNames instVarNames |
	allInstVarNames := self methodClass allInstVarNames.
	self isReturnField ifTrue:
		[^Set with: (allInstVarNames at: self returnField + 1)].
	instVarNames := Set new.
	self abstractBytecodeMessagesDo:
		[:msg|
		(#(#popIntoReceiverVariable:
		    #pushReceiverVariable:
		    #storeIntoReceiverVariable:) includes: msg selector) ifTrue:
			[instVarNames add: (allInstVarNames at: msg argument + 1)]].
	^instVarNames

	"Dictionary newFromPairs: (Point selectors collect: [:s| { s. (Point >> s) referredInstVars}])"! !

!CompiledCode methodsFor: 'accessing' stamp: 'md 20/Jan/2006, 7:09:00 pm (UTC)'!
scanner

	^ InstructionStream on: self! !

!CompiledCode methodsFor: 'accessing' stamp: 'eem 23/Mar/2017, 2:16:00 pm (UTC)'!
selector
	^self subclassResponsibility! !

!CompiledCode methodsFor: 'accessing' stamp: 'eem 23/Mar/2017, 5:32:00 pm (UTC)'!
setHasNoCountersFlag
	"The Cog Sista VMs interpret bit 16 of the method header as suppressing the generation of performance counters."
	self objectAt: 1 put: (self header bitOr: 16r8000)! !

!CompiledCode methodsFor: 'accessing' stamp: 'eem 19/Feb/2012, 1:59:00 pm (UTC)'!
setSignFlag
	"Set the sign flag bit.  The sign flag bit may be
	 used by the VM to select an alternate bytecode set."

	self signFlag ifFalse:
		[self objectAt: 1 put: self header + SmallInteger minVal]! !

!CompiledCode methodsFor: 'accessing' stamp: 'eem 19/Feb/2012, 1:59:00 pm (UTC)'!
signFlag
	"Answer the sign flag bit.  The sign flag bit may be
	 used by the VM to select an alternate bytecode set."

	^self header < 0! !

!CompiledCode methodsFor: 'accessing' stamp: 'Igor.Stasenko 20/Dec/2009, 10:02:00 pm (UTC)'!
trailer
	"Answer the receiver's trailer"
	^ CompiledMethodTrailer new method: self
! !

!CompiledCode methodsFor: 'copying' stamp: 'ct 24/Feb/2024, 11:39:00 pm (UTC)'!
copyFrom: anotherObject
	"Copy to myself all slots I have in common with anotherObject, i.e., all variables names which have the same index in both classes and all element indices which are available in both classes.
	This is dangerous because it ignores an object's control over its own inst vars."

	<primitive: 168>
	anotherObject isCompiledCode
		ifTrue:
			[1 to: self numLiterals do:
				[:i| self literalAt: i put: (anotherObject literalAt: i)]]
		ifFalse:
			[1 to: self numLiterals do:
				[:i| self literalAt: i put: (anotherObject at: i)]].
	self initialPC to: (self basicSize min: anotherObject basicSize) do:
		[:i|
		 self basicAt: i put: (anotherObject basicAt: i)]! !

!CompiledCode methodsFor: 'decompiling' stamp: 'eem 26/Sep/2011, 8:25:00 pm (UTC)'!
decompile
	"Return the decompiled parse tree that represents self"

	|  class selector |
	class := self methodClass ifNil: [Object].
	selector := self selector ifNil: [self defaultSelector].
	^class decompilerClass new decompile: selector in: class method: self methodForDecompile! !

!CompiledCode methodsFor: 'decompiling' stamp: 'eem 12/Jan/2018, 6:27:00 pm (UTC)'!
decompileWithTemps
	"Answer the decompiled parse tree that represents self, but with the temp names obtained
	 either by compiling the source code, or directly if the method has temps in its trailer."

	^self homeMethod decompileWithTemps! !

!CompiledCode methodsFor: 'cleaning' stamp: 'eem 23/Mar/2017, 1:38:00 pm (UTC)'!
flushCache
	"Tell the virtual machine to remove all references to this method from its method
	 lookup cache(s), if it has them. This is provided for backwards compatibility.
	 When a method is redefined (added to, removed from, or replaced in, a method
	 dictionary) then Symbol flushCache should be used. This is because adding or
	 removing a method may alter the method that a given selector should invoke
	 for methods other than the receiver.  For example, if a subclass inherits a
	 method and this is overridden, flushing the new method will not flush the existing
	 method.

	 If a method is modified in-place (for example, some bytecode is replaced by
	 bytecode that effects a breakpoint) then voidCogVMState should be used."

	<primitive: 116>! !

!CompiledCode methodsFor: 'cleaning' stamp: 'MarianoMartinezPeck 27/Apr/2012, 10:59:00 pm (UTC)'!
voidCogVMState
	"Tell the VM to remove all references to any machine code form of the method.
	 This primitive must be called whenever a method is in use and modified.  This is
	 more aggressive (and *much* more costly) than flushCache since it must search
	 through all context objects, making sure that none have a (hidden) machine code pc
	 in the receiver.  Since modifying a method will likely change the generated machine code,
	 modifying a method (rather than redefining it) requires this more aggressive flush."

	<primitive: 215>
	^self flushCache! !

!CompiledCode methodsFor: 'source code management' stamp: ''!
getSource
	^ self getSourceFor: self selector in:self methodClass.! !

!CompiledCode methodsFor: 'source code management' stamp: 'eem 23/Mar/2017, 2:28:00 pm (UTC)'!
getSourceFor: selector in: class
	"Retrieve or reconstruct the source code for this method."

	^self method getSourceFor: selector in: class! !

!CompiledCode methodsFor: 'literals' stamp: 'mt 15/Dec/2023, 1:52:00 pm (UTC)'!
allImplicitLiteralsDo: aBlock

	self codeLiteralsDo: [:compiledCode |
		compiledCode implicitLiteralsDo: aBlock].! !

!CompiledCode methodsFor: 'literals' stamp: 'mt 4/Jul/2019, 12:27:00 pm (UTC)'!
allLiterals
	"Skip compiled-code objects. Keep literal arrays, bindings, etc."
	
	^ Array streamContents: [:result |
		self allLiteralsDo: [:literal | result nextPut: literal]]! !

!CompiledCode methodsFor: 'literals' stamp: 'mt 15/Dec/2023, 1:29:00 pm (UTC)'!
allLiteralsDo: aBlock
	"Overwritten to really enumerate all literals. Also the implicit ones."
	
	self
		allLiteralsDo: aBlock
		scanForSpecial: true.! !

!CompiledCode methodsFor: 'literals' stamp: 'mt 15/Dec/2023, 1:27:00 pm (UTC)'!
allLiteralsDo: aBlock scanForSpecial: aBoolean
	"Enumerate all literals thoroughly. Follow nested instances of CompiledCode. Do not treat compiled code as literals here."

	self codeLiteralsDo: [:compiledCode |
		compiledCode literalsDo: [:literal |
			literal isCompiledCode ifFalse: [literal allLiteralsDo: aBlock scanForSpecial: aBoolean] ].
		aBoolean ifTrue: [ "Enumerate special selectors/literals such as true/false."
			compiledCode implicitLiteralsDo: aBlock] ].! !

!CompiledCode methodsFor: 'literals' stamp: 'mt 4/Jul/2019, 11:46:00 am (UTC)'!
codeLiterals

	^ Array streamContents: [:stream |
		self codeLiteralsDo: [:compiledCode | stream nextPut: compiledCode]]! !

!CompiledCode methodsFor: 'literals' stamp: 'mt 4/Jul/2019, 11:37:00 am (UTC)'!
codeLiteralsDo: aBlock
	"Enumerate all literals that represent instances of CompiledCode. This is especially required for SistaV1."
	
	aBlock value: self.
	
	self literalsDo: [:literal | literal isCompiledCode ifTrue: [
		literal codeLiteralsDo: aBlock]].! !

!CompiledCode methodsFor: 'literals' stamp: 'mt 15/Dec/2023, 4:49:00 pm (UTC)'!
hasImplicitLiteral: anImplicitLiteral
	"Like #hasLiteral:, check thoroughly, whether anImplicitLiteral is in the receiver. See #allImplicitLiteralsDo:."
	
	self allImplicitLiteralsDo: [:lit | (lit literalEqual: anImplicitLiteral) ifTrue: [^ true]].
	^ false! !

!CompiledCode methodsFor: 'literals' stamp: 'eem 8/Jul/2024, 6:15:00 pm (UTC)'!
hasLiteral: aLiteral
	"Overwrite this method to invoke the bytecode encoder scanner explicitly.
	 This might be removed if there would be a way to enumerate special literals in a compiled-code object. See #allLiteralsDo:."

	^ self
		hasLiteralSuchThat: [:lit | lit literalEqual: aLiteral]
		scanForSpecial: (self encoderClass canBeSpecialLiteral: aLiteral)! !

!CompiledCode methodsFor: 'literals' stamp: 'eem 23/Mar/2017, 2:01:00 pm (UTC)'!
header
	"Answer the word containing the information about the form of the 
	 receiver and the form of the context needed to run the receiver.

		sign:1 29-28:accessModifier 27-24:numArgs 23-18:numTemps 17:largeFrameFlag 16:hasPrimitive 15:isOptimized 14-0:numLits"

	^self objectAt: 1! !

!CompiledCode methodsFor: 'literals' stamp: 'eem 12/Sep/2021, 6:03:00 pm (UTC)'!
implicitLiteralsDo: aBlock
	"Enumerate the implicit literals in bytecodes of the receiver."
	
	| stream client encoderClass endPC |
	"Enumerate special selectors & special literals such as true and false."
	stream := InstructionStream on: self.
	encoderClass := self encoderClass.
	"cache endPC for methods with embedded source; finding out the endPC is very slow in this case..."
	endPC := self endPC.
	client := ImplicitLiteralFinder new.
	[stream pc <= endPC] whileTrue:
		[| literalOrClient |
		literalOrClient := encoderClass interpretNextInstructionFor: client in: stream.
		literalOrClient ~~ client ifTrue:
			[aBlock value: literalOrClient]]! !

!CompiledCode methodsFor: 'literals' stamp: 'eem 13/Mar/2018, 2:51:00 pm (UTC)'!
indexOfLiteral: literal
	"Answer the literal index of the argument, literal, or zero if none."
	2 to: self numLiterals - 1 "exclude selector/properties + methodClass"
	   do:
		[:index |
		literal == (self objectAt: index) ifTrue: [^index - 1]].
	^0! !

!CompiledCode methodsFor: 'literals' stamp: ''!
literalAt: index 
	"Answer the literal indexed by the argument."

	^self objectAt: index + 1! !

!CompiledCode methodsFor: 'literals' stamp: ''!
literalAt: index put: value 
	"Replace the literal indexed by the first argument with the second 
	argument. Answer the second argument."

	^self objectAt: index + 1 put: value! !

!CompiledCode methodsFor: 'literals' stamp: 'squeak 7/2/2022 a squeak 2/Jul/2022, 1:04:00 pm (UTC)'!
literals
	"Answer an Array of the literals referenced by the receiver."
	| literals numberLiterals |
	literals := Array new: (numberLiterals := self numLiterals).
	1 to: numberLiterals do:
		[:index |
		literals at: index put: (self objectAt: index + 1)].
	^literals! !

!CompiledCode methodsFor: 'literals' stamp: 'mt 4/Jul/2019, 12:18:00 pm (UTC)'!
literalsDo: aBlock
	"Evaluate aBlock for each of the literals referenced by the receiver. Note that this (raw) enumeration addresses *all* objects stored *after* the method header and *before* the first byte code. If you require a deep and meaningful enumeration of literals use #allLiteralsDo: or #codeLiteralsDo:."
	
	1 to: self numLiterals do: [:index |
		aBlock value: (self literalAt: index)].! !

!CompiledCode methodsFor: 'literals' stamp: ''!
objectAt: index 
	"Primitive. Answer the method header (if index=1) or a literal (if index 
	>1) from the receiver. Essential. See Object documentation 
	whatIsAPrimitive."

	<primitive: 68>
	self primitiveFailed! !

!CompiledCode methodsFor: 'literals' stamp: ''!
objectAt: index put: value 
	"Primitive. Store the value argument into a literal in the receiver. An 
	index of 2 corresponds to the first literal. Fails if the index is less than 2 
	or greater than the number of literals. Answer the value as the result. 
	Normally only the compiler sends this message, because only the 
	compiler stores values in CompiledMethods. Essential. See Object 
	documentation whatIsAPrimitive."

	<primitive: 69>
	self primitiveFailed! !

!CompiledCode methodsFor: 'testing' stamp: 'eem 5/Jul/2022, 7:00:00 pm (UTC)'!
hasMethodReturn
	"Answer whether the receiver has a method-return ('^') in its code."

	self codeLiteralsDo: [:compiledCode | | scanner |
		scanner := InstructionStream on: compiledCode.
		(scanner scanFor:
				[:x |
				scanner willReturn
				and: [scanner willBlockReturn not
				"ignore any final ^self in the home method"
				and: [compiledCode isCompiledBlock
					or: [(compiledCode encoderClass isReturnSelfFromMethodAt: scanner pc in: compiledCode)
							ifTrue: [scanner pc < compiledCode endPC]
							ifFalse: [true]]]]])
			ifTrue: [^ true]].
	^ false! !

!CompiledCode methodsFor: 'testing' stamp: 'eem 23/Mar/2017, 12:44:00 pm (UTC)'!
isCompiledBlock
	^false! !

!CompiledCode methodsFor: 'testing' stamp: 'eem 23/Mar/2017, 12:43:00 pm (UTC)'!
isCompiledCode
	^true! !

!CompiledCode methodsFor: 'testing' stamp: 'eem 23/Mar/2017, 12:45:00 pm (UTC)'!
isCompiledMethod
	^false! !

!CompiledCode methodsFor: 'testing' stamp: 'mt 3/Jul/2019, 7:33:00 pm (UTC)'!
isQuick

	self subclassResponsibility.! !

!CompiledCode methodsFor: 'testing' stamp: 'eem 18/Feb/2020, 10:42:00 pm (UTC)'!
sendsSelector: aSelector 
	"Answer if the receiver sends a message whose selector is aSelector."

	self selectorsDo:
		[:selector | selector = aSelector ifTrue: [^true]].
	self flag: #todo. "The use of #= instead of #== is extremely dubious, and IMO erroneous. eem 2/18/2020"
	^false! !

!CompiledCode methodsFor: 'testing' stamp: 'eem 5/Jul/2022, 6:02:00 pm (UTC)'!
sendsToSuper
	"Answer whether the receiver sends any message to super."

	self codeLiteralsDo:
		[:compiledCode | | scanner |
		scanner := InstructionStream on: compiledCode.
		(scanner scanFor: (self encoderClass superSendScanBlockUsing: scanner)) ifTrue:
			[^ true]].
	^ false! !

!CompiledCode methodsFor: 'testing' stamp: 'eem 8/Jul/2024, 6:33:00 pm (UTC)'!
usesPrimaryBytecodeSet
	"Answer if the receiver uses the primary byetcode set
	 (with the implication that it uses the secondary set if not.
	 c.f. encoderClass"

	^self header >= 0! !

!CompiledCode methodsFor: 'initialize-release' stamp: 'di 22/Oct/1999, 4:14:00 pm (UTC)'!
needsFrameSize: newFrameSize
	"Set the largeFrameBit to accomodate the newFrameSize"
	| largeFrameBit header |
	largeFrameBit := 16r20000.
	(self numTemps + newFrameSize) > LargeFrame ifTrue:
		[^ self error: 'Cannot compile -- stack including temps is too deep'].
	header := self objectAt: 1.
	(header bitAnd: largeFrameBit) ~= 0
		ifTrue: [header := header - largeFrameBit].
	self objectAt: 1 put: header
			+ ((self numTemps + newFrameSize) > SmallFrame
					ifTrue: [largeFrameBit]
					ifFalse: [0])! !

!CompiledCode methodsFor: 'tracing' stamp: 'mtf 20/Aug/2008, 1:36:00 am (UTC)'!
outboundPointersDo: aBlock

	| numLiterals |
	aBlock value: self class.
	numLiterals := self numLiterals.
	1 to: numLiterals do: [:i | aBlock value: (self literalAt: i)]! !

!CompiledCode methodsFor: 'printing' stamp: 'eem 15/May/2008, 2:04:00 pm (UTC)'!
abstractSymbolic
	"Answer a String that contains a list of all the byte codes in a method with a
	 short description of each, using relative addresses and not including code bytes."

	| aStream |
	aStream := WriteStream on: (String new: 1000).
	self longPrintRelativeOn: aStream indent: 0.
	^aStream contents! !

!CompiledCode methodsFor: 'printing' stamp: 'ct 1/Jul/2025, 2:10:00 am (UTC)'!
abstractSymbolicText
	"Answer a Text that contains a list of all the byte codes in a method with a
	 short description of each, using relative addresses and not including code bytes."

	^ Text new: 1000 streamContents: [:stream |
		self longPrintRelativeOn: stream indent: 0]! !

!CompiledCode methodsFor: 'printing' stamp: 'eem 1/Jan/2018, 8:02:00 pm (UTC)'!
headerDescription
	"Answer a description containing the information about the form of the
	 receiver and the form of the context needed to run the receiver."

	self subclassResponsibility! !

!CompiledCode methodsFor: 'printing' stamp: 'ct 1/Jul/2025, 2:57:00 am (UTC)'!
longPrint: printerClass on: aStream

	^ self longPrint: printerClass on: aStream indent: 0! !

!CompiledCode methodsFor: 'printing' stamp: 'ct 26/Jun/2025, 1:33:00 am (UTC)'!
longPrint: printerClass on: aStream indent: tabs

	(printerClass on: self)
		indent: tabs;
		printInstructionsOn: aStream.! !

!CompiledCode methodsFor: 'printing' stamp: 'ajh 9/Feb/2003, 5:17:00 pm (UTC)'!
longPrintOn: aStream
	"List of all the byte codes in a method with a short description of each" 

	self longPrintOn: aStream indent: 0! !

!CompiledCode methodsFor: 'printing' stamp: 'ct 1/Jul/2025, 2:42:00 am (UTC)'!
longPrintOn: aStream indent: tabs
	"List of all the byte codes in a method with a short description of each" 

	self longPrint: InstructionPrinter on: aStream indent: tabs! !

!CompiledCode methodsFor: 'printing' stamp: 'ct 1/Jul/2025, 2:00:00 am (UTC)'!
longPrintRelativeOn: aStream indent: tabs
	"List of all the byte codes in a method with a short description of each" 

	(RelativeInstructionPrinter on: self)
		indent: tabs;
		printCode: false;
		printInstructionsOn: aStream.! !

!CompiledCode methodsFor: 'printing' stamp: 'eem 1/Oct/2025, 9:06:00 pm (UTC)'!
printOn: aStream 
	^self subclassResponsibility! !

!CompiledCode methodsFor: 'printing' stamp: 'cmm 20/Sep/2010, 4:58:00 pm (UTC)'!
printReferenceOn: aStream 
	"Print a string that can be used to access the currently installed method."
	aStream print: self methodClass;
		 nextPutAll: '>>';
		 nextPutAll: self selector storeString! !

!CompiledCode methodsFor: 'printing' stamp: 'cmm 20/Sep/2010, 4:59:00 pm (UTC)'!
reference
	^ String streamContents: [ : stream | self printReferenceOn: stream ]! !

!CompiledCode methodsFor: 'printing' stamp: ''!
storeOn: aStream
	| noneYet |
	aStream nextPutAll: '(('.
	aStream nextPutAll: self class name.
	aStream nextPutAll: ' newMethod: '.
	aStream store: self size - self initialPC + 1.
	aStream nextPutAll: ' header: '.
	aStream store: self header.
	aStream nextPut: $).
	noneYet := self storeElementsFrom: self initialPC to: self endPC on: aStream.
	1 to: self numLiterals do:
		[:index |
		noneYet
			ifTrue: [noneYet := false]
			ifFalse: [aStream nextPut: $;].
		aStream nextPutAll: ' literalAt: '.
		aStream store: index.
		aStream nextPutAll: ' put: '.
		aStream store: (self literalAt: index)].
	noneYet ifFalse: [aStream nextPutAll: '; yourself'].
	aStream nextPut: $)! !

!CompiledCode methodsFor: 'printing' stamp: 'ct 1/Jul/2025, 2:47:00 am (UTC)'!
symbolic
	"Answer a String that contains a list of all the byte codes in a method 
	with a short description of each."

	| aStream |
	aStream := WriteStream on: (String new: 1000).
	self longPrintOn: aStream.
	aStream peekLast isSeparator "self isQuick not" ifTrue:
		[aStream skip: -1].
	^aStream contents! !

!CompiledCode methodsFor: 'printing' stamp: 'nice 24/Feb/2013, 9:06:00 pm (UTC)'!
symbolicLinesDo: aBlock
	"Evaluate aBlock with each of the lines in the symbolic output."

	| aStream pc |
	aStream := (String new: 64) writeStream.
	self isQuick ifTrue:
		[self longPrintOn: aStream.
		 aBlock value: 0 value: aStream contents.
		 ^self].

	self primitive ~= 0 ifTrue:
		[self printPrimitiveOn: aStream.
		 aBlock value: 1 value: aStream contents.
		 aStream resetContents].

	pc := self initialPC.
	(InstructionPrinter on: self)
		indent: 0;
		printPC: false; "explorer provides pc anyway"
		printInstructionsOn: aStream
		do:	[:printer :scanner :stream| | line index |
			line := stream contents allButLast.
			(line includes: Character cr) ifTrue:
				[line := (line copyUpTo: Character cr), '...'' (continues)'].
			(index := line indexOf: $>) > 0 ifTrue:
				[[(line at: index + 1) isSeparator] whileTrue: [index := index + 1].
				 line := ((line copyFrom: 1 to: index) copyReplaceAll: (String with: Character tab) with: (String new: 8 withAll: Character space)),
						(line copyFrom: index + 1 to: line size)].
			aBlock value: pc value: line.
			pc := scanner pc.
			stream resetContents]! !

!CompiledCode methodsFor: 'printing' stamp: 'ct 1/Jul/2025, 2:53:00 am (UTC)'!
symbolicText
	"Answer a Text that contains a list of all the byte codes in a method with a short description of each."

	^ Text new: 1000 streamContents: [:stream |
		self longPrintOn: stream.
		stream peekLast isSeparator "self isQuick not" ifTrue:
			[stream skip: -1]]! !

!CompiledCode methodsFor: 'file in/out' stamp: 'tk 6/Oct/2000, 5:22:00 pm (UTC)'!
readDataFrom: aDataStream size: varsOnDisk
	"Fill in my fields.  My header and number of literals are already installed.  Must read both objects for the literals and bytes for the bytecodes."

	self error: 'Must use readMethod'.! !

!CompiledCode methodsFor: 'file in/out' stamp: 'eem 14/Dec/2017, 1:52:00 pm (UTC)'!
storeDataOn: aDataStream
	"Store myself on a DataStream.  I am a mixture of objects and raw data bytes.  Only use this for blocks.  Normal methodDictionaries should not be put out using ReferenceStreams.  Their fileOut should be attached to the beginning of the file."

	| byteLength lits |
	"No inst vars of the normal type"
	byteLength := self basicSize.
	aDataStream
		beginInstance: self class
		size: byteLength.
	lits := self numLiterals + 1.	"counting header"
	1 to: lits do:
		[:ii | aDataStream nextPut: (self objectAt: ii)].
	self initialPC to: byteLength do:
		[:ii | aDataStream byteStream nextPut: (self basicAt: ii)].
			"write bytes straight through to the file"! !

!CompiledCode methodsFor: 'file in/out' stamp: 'tk 19/Aug/1998, 7:20:00 pm (UTC)'!
veryDeepCopyWith: deepCopier
	"Return self.  I am always shared.  Do not record me.  Only use this for blocks.  Normally methodDictionaries should not be copied this way."! !

!CompiledCode methodsFor: '*System-Support' stamp: 'rhi 14/May/2018, 9:45:00 pm (UTC)'!
methodReference

	| class selector |
	class := self methodClass ifNil: [^nil].
	selector := self selector ifNil: [^nil].
	^ MethodReference class: class selector: selector! !

!CompiledCode methodsFor: 'scanning' stamp: 'eem 12/Sep/2021, 5:20:00 pm (UTC)'!
abstractBytecodeMessageAt: pc
	"Answer the abstract bytecode message at pc in the receiver."
	^[(InstructionStream new method: self pc: pc) interpretNextInstructionFor: ImplicitLiteralInstructionClientHook new]
		on: MessageNotUnderstood
		do: [:ex| ex message]! !

!CompiledCode methodsFor: 'scanning' stamp: 'eem 12/Sep/2021, 5:21:00 pm (UTC)'!
abstractBytecodeMessagesAndPCs
	"Answer the receiver's sequence of abstract bytecodes as a sequence of tuples of bytecode message and pc."
	"(CompiledCode >> #abstractBytecodeMessagesAndPCs) abstractBytecodeMessagesAndPCs"
	| msgs initial endpc pc scanner encoderClass implciitLiteralHook |
	scanner := InstructionStream new method: self pc: (initial := self initialPC).
	msgs := OrderedCollection new: (endpc  := self endPC) - initial.
	encoderClass := self encoderClass.
	implciitLiteralHook := ImplicitLiteralInstructionClientHook new.
	[(pc := scanner pc) <= endpc] whileTrue:
		"i.e. nil will not understand any message and so the exception block will collect all of them."
		[[encoderClass interpretNextInstructionFor: implciitLiteralHook in: scanner]
			on: MessageNotUnderstood
			do: [:ex| msgs addLast: { ex message. pc }]].
	^msgs! !

!CompiledCode methodsFor: 'scanning' stamp: 'eem 14/Nov/2017, 1:24:00 pm (UTC)'!
abstractBytecodeMessagesDo: aBlock
	"Evaluate aBlock with the sequence of abstract bytecodes in the receiver"
	self abstractBytecodeMessagesFrom: self initialPC
		to: self endPC
		do: aBlock

	"| msgs |
	 msgs := OrderedCollection new.
	 CompiledCode >> #abstractBytecodeMessagesFrom:to: abstractBytecodeMessagesDo:
		[:msg| msgs addLast: msg selector].
	 msgs"! !

!CompiledCode methodsFor: 'scanning' stamp: 'eem 12/Sep/2021, 5:21:00 pm (UTC)'!
abstractBytecodeMessagesFrom: startpc to: endpc do: aBlock
	"Evaluate aBlock with the sequence of abstract bytecodes from startpc through endpc in the receiver"
	| scanner encoderClass implciitLiteralHook |
	scanner := InstructionStream new method: self pc: startpc.
	encoderClass := self encoderClass.
	implciitLiteralHook := ImplicitLiteralInstructionClientHook new.
	[scanner pc <= endpc] whileTrue:
		"i.e. nil will not understand any message and so the exception block will collect all of them."
		[[encoderClass interpretNextInstructionFor: implciitLiteralHook in: scanner]
			on: MessageNotUnderstood
			do: [:ex| aBlock value: ex message]]

	"| m msgs |
	 msgs := OrderedCollection new.
	 (m := CompiledCode >> #abstractBytecodeMessagesFrom:to:do:)
		abstractBytecodeMessagesFrom: m initialPC
		to: m endPC
		do: [:msg| msgs add: msg selector].
	 msgs"! !

!CompiledCode methodsFor: 'scanning' stamp: 'mt 9/Aug/2023, 6:18:00 pm (UTC)'!
hasInstVarRef
	"Answer whether the receiver references an instance variable."

	| printer |
	printer := InstVarRefLocator new.
	self codeLiteralsDo: [:compiledCode | | scanner end |
		scanner :=  InstructionStream on: compiledCode.
		end := compiledCode endPC.
		[scanner pc <= end] whileTrue: [
			(printer interpretNextInstructionUsing: scanner) ifTrue: [^true]]].
	^ false! !

!CompiledCode methodsFor: 'scanning' stamp: 'eem 15/Apr/2020, 7:04:00 pm (UTC)'!
messages
	"Answer a Set of all the message selectors sent by this method."

	| result |
	result := Set new.
	self selectorsDo: [:selector | result add: selector].
	^ result! !

!CompiledCode methodsFor: 'scanning' stamp: 'eem 15/Apr/2020, 7:05:00 pm (UTC)'!
messagesSequence
	"Answer a sequence of all the message selectors sent by this method in the order they are sent. Unlike #messages this may include duplicates. Note that both the sources and the decompiled sources might suggest different results. The returned information reflect the actual bytecode."

	^ Array streamContents: [:result |
		self selectorsDo: [:selector | result nextPut: selector]]! !

!CompiledCode methodsFor: 'scanning' stamp: 'eem 13/May/2016, 3:45:00 pm (UTC)'!
pcPreviousTo: thePC
	"Answer the pc of the bytecode before the bytecode at thePC."
	| pc prevPc byte encoderClass |
	thePC > self endPC ifTrue: [^self endPC].
	pc := self initialPC.
	encoderClass := self encoderClass.
	[pc < thePC] whileTrue:
		[byte := self at: (prevPc := pc).
		 [pc := pc + (encoderClass bytecodeSize: byte).
		  encoderClass isExtension: byte] whileTrue:
			[byte := self at: pc]].
	^prevPc! !

!CompiledCode methodsFor: 'scanning' stamp: 'mt 3/Jul/2019, 10:42:00 pm (UTC)'!
scanFor: byteOrClosure
	"Answer whether the receiver contains the argument as a bytecode, if it is a number,
	 or evaluates to true if a block.  If a block it can take from one to four bytes."
	| s end |
	^(s := InstructionStream on: self)
		scanFor: (byteOrClosure isBlock
					ifTrue: [byteOrClosure numArgs caseOf: {
							[1] -> [byteOrClosure].
							[2] -> [[:byte| byteOrClosure value: byte value: s secondByte]].
							[3] -> [end := self endPC - 2.
									[:byte|
									s pc <= end
									and: [byteOrClosure
											value: byte
											value: s secondByte
											value: s thirdByte]]].
							[4] -> [end := self endPC - 3.
									[:byte|
									s pc <= end
									and: [byteOrClosure
											value: byte
											value: s secondByte
											value: s thirdByte
											value: s fourthByte]]] }]
					ifFalse: [[:instr | instr = byteOrClosure]])
"
SystemNavigation default browseAllSelect: [:m | m scanFor: 134]
"! !

!CompiledCode methodsFor: 'scanning' stamp: 'eem 18/Feb/2020, 10:33:00 pm (UTC)'!
selectorsDo: workBlock
	"Evaluate aBlock with all the message selectors sent by me. Duplicate selectors are possible."

	| encoderClass |
	self isQuick ifTrue: [^self].
	encoderClass := self encoderClass.
	self codeLiteralsDo:
		[:compiledCode | | scanner limit |
		limit := compiledCode size - 1.
		(scanner := InstructionStream on: compiledCode) scanFor:
			[:byte| | selector |
			(selector := scanner selectorToSendOrSelf) ~~ scanner ifTrue:
				[workBlock value: selector].
			((encoderClass isExtension: byte)
			 and: [scanner pc < limit]) ifTrue:
				[scanner pc: scanner pc + (encoderClass bytecodeSize: (compiledCode at: scanner pc + 2))].
			false "keep scanning"]]! !

!CompiledCode methodsFor: '*Kernel-tool support' stamp: 'cmm 5/Aug/2015, 10:59:00 pm (UTC)'!
hasBreakpoint
	^ self class environment
		at: #BreakpointManager
		ifPresent: [:bpm | bpm methodHasBreakpoint: self]
		ifAbsent: [false]! !

!CompiledCode methodsFor: '*Morphic-Explorer' stamp: 'eem 1/Jan/2018, 8:00:00 pm (UTC)'!
explorerContents
	"(CompiledCode compiledMethodAt: #explorerContents) explore"
	
	^Array streamContents:
		[:s| | tokens |
		tokens := Scanner new scanTokens: (self headerDescription readStream skipTo: $"; upTo: $").
		s nextPut: (ObjectExplorerWrapper
						with: ((0 to: tokens size by: 2) collect:
								[:i| i = 0 ifTrue: [self header] ifFalse: [{tokens at: i - 1. tokens at: i}]])
						name: 'header'
						model: self).
		(1 to: self numLiterals) do:
			[:key|
			s nextPut: (ObjectExplorerWrapper
							with: (self literalAt: key)
							name: ('literal', key printString contractTo: 32)
							model: self)].
		self isQuick
			ifTrue: [s nextPut: (ObjectExplorerWrapper
									with: self symbolic
									name: #symbolic
									model: self)]
			ifFalse:
				[self symbolicLinesDo:
					[:pc :line|
					pc <= 1
						ifTrue:
							[s nextPut: (ObjectExplorerWrapper
											with: line
											name: 'pragma'
											model: self)]
						ifFalse:
							[s nextPut: (ObjectExplorerWrapper
											with: line
											name: pc printString
											model: self)]]].
				"should be self numLiterals + 1 * Smalltalk wordSize + 1"
		self endPC + 1
			to: self basicSize
			do: [:key|
				s nextPut: (ObjectExplorerWrapper
								with: (self basicAt: key)
								name: key printString
								model: self)]]! !

!CompiledCode methodsFor: '*Tools-Inspector' stamp: 'HAW 5/Aug/2026, 3:26:48 pm (UTC)'!
inspectorClass
	"Answer the class of the inspector to be used on the receiver.  Called by inspect; 
	use basicInspect to get a normal (less useful) type of inspector."

	"^ CompiledCodeInspector"
	^super inspectorClass ! !

!CompiledCode methodsFor: '*Tools-Debugger-support' stamp: 'eem 20/Mar/2015, 3:27:00 pm (UTC)'!
abstractPCForConcretePC: concretePC
	"Answer the abstractPC matching concretePC."

	| abstractPC scanner client endPC |
	self flag: 'belongs in DebuggerMethodMap?'.
	abstractPC := 1.
	scanner := InstructionStream on: self.
	client := InstructionClient new.
	"cache endPC for methods with embedded source; finding out the endPC is very slow in this case..."
	endPC := self endPC.
	[(scanner pc > endPC
	  or: [scanner pc >= concretePC]) ifTrue:
		[^abstractPC].
	 abstractPC := abstractPC + 1.
	 scanner interpretNextInstructionFor: client] repeat! !

!CompiledCode methodsFor: '*Tools-Debugger-support' stamp: 'eem 5/Jun/2018, 5:41:00 pm (UTC)'!
concretePCForAbstractPC: abstractPCQuery
	"Answer the concretePC matching abstractPC."

	| abstractPC scanner client endPC |
	self flag: 'belongs in DebuggerMethodMap?'.
	abstractPC := 1.
	scanner := InstructionStream on: self.
	client := InstructionClient new.
	"cache endPC for methods with embedded source; finding out the endPC is very slow in this case..."
	endPC := self endPC.
	[abstractPC >= abstractPCQuery ifTrue:
		[^scanner pc].
	 abstractPC := abstractPC + 1.
	 scanner interpretNextInstructionFor: client.
	 scanner pc < endPC] whileTrue.
	^endPC! !

!CompiledCode methodsFor: '*60Deprecated-printing' stamp: 'mt 24/May/2018, 12:27:00 pm (UTC)'!
printSignatureOn: aStream
	
	self deprecated: 'Use #printReferenceOn:.'.
	^ self printReferenceOn: aStream! !

!CompiledCode methodsFor: '*System-converting' stamp: 'mt 25/May/2018, 12:25:00 pm (UTC)'!
asCodeReference

	^ self methodReference ifNil: [MethodReference invalid]! !

!CompiledCode methodsFor: '*60Deprecated-private' stamp: 'mt 3/Jul/2019, 7:46:00 pm (UTC)'!
messagesDo: aBlock encoderClass: encoderClass visitedSet: visitedSet

	self deprecated: 'Use #messagesDo:.'.
	self messagesDo: aBlock.! !

!CompiledCode methodsFor: '*60Deprecated-literals' stamp: 'mt 4/Jul/2019, 1:34:00 pm (UTC)'!
refersTo: literal bytecodeScanner: scanBlockOrNil thorough: thorough

	self deprecated: 'Use #hasLiteral:.'.
	^ self hasLiteral: literal! !

!CompiledCode methodsFor: '*60Deprecated-literals' stamp: 'mt 4/Jul/2019, 1:33:00 pm (UTC)'!
refersTo: literal primaryBytecodeScanner: primaryScanBlockOrNil secondaryBytecodeScanner: secondaryScanBlockOrNil thorough: thorough
	
	self deprecated: 'Use #hasLiteral:.'.
	^ self hasLiteral: literal! !

!CompiledCode methodsFor: '*60Deprecated-scanning' stamp: 'ct 8/Sep/2021, 2:45:00 am (UTC)'!
messagesDo: workBlock

	self deprecated: 'ct: Use #selectorsDo:.'.
	^ self selectorsDo: workBlock! !

!CompiledCode methodsFor: '*60Deprecated-testing' stamp: 'ct 8/Sep/2021, 2:45:00 am (UTC)'!
sendsMessage: selector

	self deprecated: 'ct: Use #sendsSelector:.'.
	^ self sendsSelector: selector! !

!CompiledCode methodsFor: '*Tools-Browsing' stamp: 'ct 4/Sep/2025, 4:37:00 am (UTC)'!
browse

	^ self inspect"Field: #source"! !

!CompiledCode methodsFor: '*VMMaker-Support-printing' stamp: 'ct 3/Jul/2025, 6:19:00 am (UTC)'!
abstractDetailedSymbolic

	^ String streamContents: [:stream |
		self longPrint: RelativeDetailedInstructionPrinter on: stream.
		stream peekLast isSeparator "self isQuick not" ifTrue:
			[stream skip: -1]]! !

!CompiledCode methodsFor: '*VMMaker-Support-printing' stamp: 'ct 24/Feb/2026, 11:29:00 pm (UTC)'!
abstractDetailedSymbolicText

	^ Text streamContents: [:stream |
		self longPrint: RelativeDetailedInstructionPrinter on: stream.
		stream peekLast isSeparator "self isQuick not" ifTrue:
			[stream skip: -1]]! !

!CompiledCode methodsFor: '*VMMaker-Support-printing' stamp: 'ct 3/Jul/2025, 6:19:00 am (UTC)'!
detailedSymbolic

	^ String streamContents: [:stream |
		self longPrint: DetailedInstructionPrinter on: stream.
		stream peekLast isSeparator "self isQuick not" ifTrue:
			[stream skip: -1]]! !

!CompiledCode methodsFor: '*VMMaker-Support-printing' stamp: 'ct 3/Jul/2025, 6:19:00 am (UTC)'!
detailedSymbolicText

	^ Text streamContents: [:stream |
		self longPrint: DetailedInstructionPrinter on: stream.
		stream peekLast isSeparator "self isQuick not" ifTrue:
			[stream skip: -1]]! !

!CompiledCode methodsFor: '*VMMaker-benchmarks' stamp: 'eem 13/Jan/2023, 5:48:00 pm (UTC)'!
benchmarkJITReceiver
	"Answer the elapsed time in microseconds to jit the receiver."

	| ticksPerMicrosecond |
	ticksPerMicrosecond := Time highResClockTicksPerMillisecond / 1000.0.
	^self primitiveBenchmarkJITReceiver / ticksPerMicrosecond

	"| methods times nBytecodes nLiterals |
	methods := self methodDict values.
	times := methods collect: [:m| m benchmarkJITReceiver].
	nLiterals := methods collect: #numLiterals.
	nBytecodes := methods collect: [:m| m isQuick ifTrue: [1] ifFalse: [m endPC - m initialPC + 1]].
	{times. nLiterals. nBytecodes} collect: [:stats| {stats min. stats max. stats average asFloat} collect: [:stat| stat roundTo: 0.001]]"

	"On an Apple MacBook Pro (16-inch, 2021), Apple M1 Max, Cores:	10 (8 performance and 2 efficiency):

	((Array withAllSuperclasses copyUpThrough: Collection) collect: [:c| c methodDict values]) fold: #,
		 ((2.375	87.466		7.672)		(2		28		4.682)		(1	299	17.996))

	CompiledCode methodDict values
		((2.25		35.961		7.883)		(2		20		5.938)		(1	106	17.464))

	((LargeNegativeInteger withAllSuperclasses copyUpThrough: Magnitude) collect: [:c| c methodDict values]) fold: #,
		((1.458		148.429	8.951)		(2		51		5.405)		(1	569	22.580))"! !

!CompiledCode methodsFor: '*VMMaker-benchmarks' stamp: 'eem 13/Jan/2023, 4:25:00 pm (UTC)'!
primitiveBenchmarkJITReceiver
	"Answer the elapsed value of the high-performance clock for jitting the receiver."

	<primitive: 'primitiveBenchmarkJITReceiver' module: '' error: ec>
	^self primitiveFailed

	"(self methodDict values collect: [:m| m primitiveBenchmarkJITReceiver]) asSet asArray sort"! !

!CompiledCode methodsFor: '*VMMaker-Support' stamp: 'ct 3/Jul/2025, 2:42:00 am (UTC)'!
inspectorFieldAbstractDetailedSymbolicFor: anInspector

	^ (anInspector newFieldForType: #all key: #abstractDetailedSymbolic)
		name: 'detailed bytecodes' translated; emphasizeName;
		valueGetter: [:obj | obj abstractDetailedSymbolicText]; printValueAsIs;
		yourself! !

!CompiledCode methodsFor: '*VMMaker-Support' stamp: 'ct 3/Jul/2025, 2:41:00 am (UTC)'!
streamVMMakerInspectorFieldsFor: anInspector on: aStream
	<inspectorFieldsWithPriority: 10>

	aStream nextPut: (self inspectorFieldAbstractDetailedSymbolicFor: anInspector).! !

!CompiledCode methodsFor: '*Cog-Tests-xrays' stamp: 'eem 29/Jul/2025, 4:36:00 pm (UTC)'!
primitiveCogitMethod
	<primitive: #primitiveCogitMethod module: '' error: ec>
	self primitiveFailed! !

!CompiledCode methodsFor: '*Cog-Tests-xrays' stamp: 'eem 27/Sep/2025, 4:40:00 pm (UTC)'!
primitiveCogitMethod: detalClosedPICs
	<primitive: #primitiveCogitMethod module: '' error: ec>
	self primitiveFailed! !


!CompiledCode class methodsFor: 'instance creation' stamp: 'eem 23/Mar/2017, 1:05:00 pm (UTC)'!
basicNew
	^self newMethodViaNewError! !

!CompiledCode class methodsFor: 'instance creation' stamp: 'eem 23/Mar/2017, 1:05:00 pm (UTC)'!
basicNew: size
	^self newMethodViaNewError! !

!CompiledCode class methodsFor: 'instance creation' stamp: 'nice 1/Dec/2017, 2:02:00 am (UTC)'!
initializedInstance
	"Don't even think of it.
	This low level machinery is not for general use."
	
	^nil! !

!CompiledCode class methodsFor: 'instance creation' stamp: 'eem 23/Mar/2017, 1:05:00 pm (UTC)'!
new
	^self newMethodViaNewError! !

!CompiledCode class methodsFor: 'instance creation' stamp: 'eem 23/Mar/2017, 1:05:00 pm (UTC)'!
new: size
	^self newMethodViaNewError! !

!CompiledCode class methodsFor: 'instance creation' stamp: 'ul 26/Aug/2015, 1:43:00 am (UTC)'!
newBytes: numberOfBytes trailerBytes: trailer nArgs: nArgs nTemps: nTemps nStack: stackSize nLits: nLits primitive: primitiveIndex
	"Answer an instance of me. The header is specified by the message 
	 arguments. The remaining parts are not as yet determined."
	| method pc |
	nArgs > 15 ifTrue:
		[^self error: 'Cannot compile -- too many arguments'].
	nTemps > 63 ifTrue:
		[^self error: 'Cannot compile -- too many temporary variables'].	
	nLits > 32767 ifTrue:
		[^self error: 'Cannot compile -- too many literals'].

	method := trailer
				createMethod: numberOfBytes
				class: self
				header:    (nArgs bitShift: 24)
						+ (nTemps bitShift: 18)
						+ ((nTemps + stackSize) > SmallFrame ifTrue: [1 bitShift: 17] ifFalse: [0])
						+ nLits
						+ (primitiveIndex > 0 ifTrue: [1 bitShift: 16] ifFalse: [0]).
	primitiveIndex > 0 ifTrue:
		[pc := method initialPC.
		 method
			at: pc + 0 put: method encoderClass callPrimitiveCode;
			at: pc + 1 put: (primitiveIndex bitAnd: 16rFF);
			at: pc + 2 put: (primitiveIndex bitShift: -8)].
	^method! !

!CompiledCode class methodsFor: 'instance creation' stamp: 'ul 26/Aug/2015, 1:43:00 am (UTC)'!
newBytes: numberOfBytes trailerBytes: trailer nArgs: nArgs nTemps: nTemps nStack: stackSize nLits: nLits primitive: primitiveIndex flag: flag
	"Answer an instance of me. The header is specified by the message 
	 arguments. The remaining parts are not as yet determined."
	| method pc |
	nArgs > 15 ifTrue:
		[^self error: 'Cannot compile -- too many arguments'].
	nTemps > 63 ifTrue:
		[^self error: 'Cannot compile -- too many temporary variables'].	
	nLits > 32767 ifTrue:
		[^self error: 'Cannot compile -- too many literals'].

	method := trailer
				createMethod: numberOfBytes
				class: self
				header:    (nArgs bitShift: 24)
						+ (nTemps bitShift: 18)
						+ ((nTemps + stackSize) > SmallFrame ifTrue: [1 bitShift: 17] ifFalse: [0])
						+ nLits
						+ (primitiveIndex > 0 ifTrue: [1 bitShift: 16] ifFalse: [0])
						+ (flag ifTrue: [1 bitShift: 29] ifFalse: [0]).
	primitiveIndex > 0 ifTrue:
		[pc := method initialPC.
		 method
			at: pc + 0 put: method encoderClass callPrimitiveCode;
			at: pc + 1 put: (primitiveIndex bitAnd: 16rFF);
			at: pc + 2 put: (primitiveIndex bitShift: -8)].
	^method! !

!CompiledCode class methodsFor: 'instance creation' stamp: 'eem 1/Dec/2014, 2:44:00 pm (UTC)'!
newFrom: aCompiledMethod
	"Clone the argument, aCompiledMethod"
	| inst |
	"CompiledMethod newFrom: CompiledMethod class >> #newFrom:"
	inst := self newMethod: aCompiledMethod basicSize - aCompiledMethod initialPC + 1
				header: aCompiledMethod header.
	1 to: aCompiledMethod numLiterals do:
		[:index|
		inst literalAt: index put: (aCompiledMethod literalAt: index)].
	aCompiledMethod initialPC to: aCompiledMethod size do:
		[:index |
		inst at: index put: (aCompiledMethod at: index)].
	inst postCopy.
	^inst! !

!CompiledCode class methodsFor: 'instance creation' stamp: 'NS 12/Dec/2003, 6:08:00 pm (UTC)'!
newInstanceFrom: oldInstance variable: variable size: instSize map: map
	"Create a new instance of the receiver based on the given old instance.
	The supplied map contains a mapping of the old instVar names into
	the receiver's instVars"
	| new |
	new := self newFrom: oldInstance.
	1 to: instSize do: 
		[:offset |  (map at: offset) > 0 ifTrue:
			[new instVarAt: offset
					put: (oldInstance instVarAt: (map at: offset))]].
	^new! !

!CompiledCode class methodsFor: 'instance creation' stamp: 'eem 13/Aug/2014, 8:55:00 am (UTC)'!
newMethod: numberOfBytes header: headerWord
	"Primitive. Answer an instance of me. The number of literals (and other 
	 information) is specified by the headerWord (see my class comment).
	 The first argument specifies the number of fields for bytecodes in the
	 method. Fail if either argument is not a SmallInteger, or if numberOfBytes
	 is negative, or if memory is low. Once the header of a method is set by
	 this primitive, it cannot be changed to change the number of literals.
	 Essential. See Object documentation whatIsAPrimitive."

	<primitive: 79 error: ec>
	ec == #'insufficient object memory' ifTrue:
		[^self handleFailingNewMethod: numberOfBytes header: headerWord].
	^self primitiveFailed! !

!CompiledCode class methodsFor: 'constants' stamp: 'di 12/Jan/1999, 1:13:00 am (UTC)'!
fullFrameSize  "CompiledMethod fullFrameSize"
	^ LargeFrame! !

!CompiledCode class methodsFor: 'constants' stamp: 'eem 25/Aug/2015, 6:35:00 pm (UTC)'!
maxNumLiterals
	"The current header format and the VM's interpretation of it allows for a maximum of 32767 literals."
	^32767! !

!CompiledCode class methodsFor: 'constants' stamp: 'ajh 18/Jul/2001, 5:04:00 am (UTC)'!
smallFrameSize

	^ SmallFrame! !

!CompiledCode class methodsFor: 'private' stamp: 'eem 13/Aug/2014, 8:52:00 am (UTC)'!
handleFailingFailingNewMethod: numberOfBytes header: headerWord
	"This newMethod:header: gets sent after handleFailingBasicNew: has done a full
	 garbage collection and possibly grown memory.  If this basicNew: fails then the
	 system really is low on space, so raise the OutOfMemory signal.

	 Primitive. Answer an instance of this class with the number of indexable variables
	 specified by the argument, headerWord, and the number of bytecodes specified
	 by numberOfBytes.  Fail if this if the arguments are not Integers, or if numberOfBytes
	 is negative, or if the receiver is not a CompiledMethod class, or if there is not enough
	 memory available. Essential. See Object documentation whatIsAPrimitive."

	<primitive: 79>
	"space must be low."
	OutOfMemory signal.
	"retry if user proceeds"
	^self newMethod: numberOfBytes header: headerWord! !

!CompiledCode class methodsFor: 'private' stamp: 'eem 13/Aug/2014, 8:51:00 am (UTC)'!
handleFailingNewMethod: numberOfBytes header: headerWord
	"This newMethod:header: gets sent after newMethod:header: has failed
	 and allowed a scavenging garbage collection to occur.  The scavenging
	 collection will have happened as the VM is activating the (failing) basicNew:.
	 If handleFailingBasicNew: fails then the scavenge failed to reclaim sufficient
	 space and a global garbage collection is required.  Retry after garbage
	 collecting and growing memory if necessary.

	 Primitive. Answer an instance of this class with the number of indexable variables
	 specified by the argument, headerWord, and the number of bytecodes specified
	 by numberOfBytes.  Fail if this if the arguments are not Integers, or if numberOfBytes
	 is negative, or if the receiver is not a CompiledMethod class, or if there is not enough
	 memory available. Essential. See Object documentation whatIsAPrimitive."

	<primitive: 79>
	| bytesRequested |
	bytesRequested := (headerWord bitAnd: 16rFFFF) + 1 * Smalltalk wordSize + numberOfBytes + 16.
	Smalltalk garbageCollect < bytesRequested ifTrue:
		[Smalltalk growMemoryByAtLeast: bytesRequested].
	"retry after global garbage collect and possible grow"
	^self handleFailingFailingNewMethod: numberOfBytes header: headerWord! !

!CompiledCode class methodsFor: 'private' stamp: 'ct 8/Sep/2025, 10:25:00 pm (UTC)'!
newMethodViaNewError

	^self error: ('{1}s may only be created with {2}' translated format: {self name. #newMethod:header:})! !

!CompiledCode class methodsFor: 'method encoding' stamp: 'dtl 6/May/2022, 10:03:00 pm (UTC)'!
byteCodeSetsKnownToTheVM
	"Answer the encoder names for the bytecode sets reported to be supported
	by the virtual machine. Informational, failure indicates only that the VM does
	not support the primitive query."

	"CompiledCode byteCodeSetsKnownToTheVM"

	<primitive: 'primitiveBytecodeSetsAvailable'>
	^ self primitiveFailed
! !

!CompiledCode class methodsFor: 'method encoding' stamp: 'pre 19/May/2017, 5:15:00 pm (UTC)'!
headerFlagForEncoder: anEncoder
	"This allows subclasses for compiler variants such as the ScriptEncoder in EToys
	 to continue to function."
	(anEncoder isKindOf: PrimaryBytecodeSetEncoderClass) ifTrue:
		[^0].
	(anEncoder isKindOf: SecondaryBytecodeSetEncoderClass) ifTrue:
		[^SmallInteger minVal].
	self error: 'The encoder is not one of the two installed bytecode sets'! !

!CompiledCode class methodsFor: 'method encoding' stamp: 'dtl 19/May/2022, 11:39:00 pm (UTC)'!
multipleBytecodeSetsActive
	"Answer if the VM supports multiple bytecode sets, typically the Sista bytecodes
	in addition to the traditional V3 bytecode set."

	<primitive: 'primitiveMultipleBytecodeSetsActive'>
	self primitiveFailed
! !

!CompiledCode class methodsFor: 'method encoding' stamp: 'dtl 6/Mar/2020, 12:53:00 am (UTC)'!
multipleBytecodeSetsActive: aBoolean
	"Inform the VM when multiple bytecode sets, typically the Sista bytecodes
	in addition to the traditional V3 bytecode set, are now in use is this image.
	The VM may use this information to update the image format number when
	saving the image to the file system."

	<primitive: 'primitiveMultipleBytecodeSetsActive'>
! !

!CompiledCode class methodsFor: 'method encoding' stamp: 'eem 9/Oct/2020, 2:22:00 pm (UTC)'!
primaryBytecodeSetEncoderClass
	^PrimaryBytecodeSetEncoderClass! !

!CompiledCode class methodsFor: 'method encoding' stamp: 'eem 9/Oct/2020, 2:22:00 pm (UTC)'!
secondaryBytecodeSetEncoderClass
	^SecondaryBytecodeSetEncoderClass! !

!CompiledCode class methodsFor: 'method encoding' stamp: 'dtl 6/Mar/2020, 10:13:00 pm (UTC)'!
useSistaBytecodeSet: useSistaEncoder
	"Switch to or from the Sista bytecode encoder, and recompile the system
	using that encoder. Assumes that Compiler recompileAll is working for the
	existing system. Assumes that the currently available primary and secondary
	bytecode encoders are EncoderForV3PlusClosures and EncoderForSistaV1.
	This is a convenience method that must be updated as the available encoders
	are changed."

	"CompiledCode useSistaBytecodeSet: true"
	"CompiledCode useSistaBytecodeSet: false"

	| standardEncoder sistaEncoder activeEncoder |
	standardEncoder := Smalltalk classNamed: #EncoderForV3PlusClosures.
	sistaEncoder := Smalltalk classNamed: #EncoderForSistaV1.
	activeEncoder := self preferredBytecodeSetEncoderClass.
	useSistaEncoder
		ifTrue: [sistaEncoder ifNil: [self error: 'EncoderForSistaV1 not present in this image'].
			self preferredBytecodeSetEncoderClass: sistaEncoder.
			activeEncoder ~= sistaEncoder
				ifTrue: [(Smalltalk classNamed: #Compiler) recompileAll.
			self multipleBytecodeSetsActive: true "VM should support Sista plus V3" ]]
		ifFalse: [standardEncoder ifNil: [self error: 'EncoderForV3PlusClosures not present in this image'].
			self preferredBytecodeSetEncoderClass: standardEncoder.
			activeEncoder ~= standardEncoder
				ifTrue: [(Smalltalk classNamed: #Compiler) recompileAll.
			self multipleBytecodeSetsActive: false "VM needs to support V3 only" ]].

! !

!CompiledCode class methodsFor: 'class initialization' stamp: 'eem 21/Jan/2025, 3:07:00 pm (UTC)'!
initialize    "CompiledMethod initialize"
	"Initialize class variables specifying the size of the temporary frame
	needed to run instances of me."

	SmallFrame := 16.	"Context range for temps+stack"
	LargeFrame := 56.
	PrimaryBytecodeSetEncoderClass ifNil:
		[PrimaryBytecodeSetEncoderClass := EncoderForV3PlusClosures].
	SecondaryBytecodeSetEncoderClass ifNil:
		[SecondaryBytecodeSetEncoderClass := EncoderForSistaV1].
	PreferredBytecodeSetEncoderClass ifNil:
		[PreferredBytecodeSetEncoderClass := PrimaryBytecodeSetEncoderClass]! !

!CompiledCode class methodsFor: 'class initialization' stamp: 'eem 13/Aug/2014, 4:29:00 pm (UTC)'!
installPrimaryBytecodeSet: aBytecodeEncoderSubclass
	PrimaryBytecodeSetEncoderClass == aBytecodeEncoderSubclass ifTrue:
		[^self].
	(aBytecodeEncoderSubclass inheritsFrom: BytecodeEncoder) ifFalse:
		[self error: 'A bytecode set encoder is expected to be a subclass of BytecodeEncoder'].
	(self allSubInstances
			detect: [:m| m header >= 0 and: [m encoderClass ~~ aBytecodeEncoderSubclass]]
			ifNone: []) ifNotNil:
		[Warning signal: 'There are existing CompiledMethods with a different encoderClass.'].
	PrimaryBytecodeSetEncoderClass := aBytecodeEncoderSubclass! !

!CompiledCode class methodsFor: 'class initialization' stamp: 'eem 13/Aug/2014, 4:29:00 pm (UTC)'!
installSecondaryBytecodeSet: aBytecodeEncoderSubclass
	PrimaryBytecodeSetEncoderClass == aBytecodeEncoderSubclass ifTrue:
		[^self].
	(aBytecodeEncoderSubclass inheritsFrom: BytecodeEncoder) ifFalse:
		[self error: 'A bytecode set encoder is expected to be a subclass of BytecodeEncoder'].
	(self allSubInstances
			detect: [:m| m header < 0 and: [m encoderClass ~~ aBytecodeEncoderSubclass]]
			ifNone: []) ifNotNil:
		[Warning signal: 'There are existing CompiledMethods with a different encoderClass.'].
	SecondaryBytecodeSetEncoderClass := aBytecodeEncoderSubclass! !

!CompiledCode class methodsFor: 'preferences' stamp: 'mt 16/Dec/2020, 12:32:00 pm (UTC)'!
preferredBytecodeSetEncoderClass
	<preference: 'Preferred bytecode set encoder class'
	  category: 'Compiler'
	  description: 'The system supports up to two bytecode sets; select the preferred one to use here.  See CompiledCode class variables PrimaryBytecodeSetEncoderClass and SecondaryBytecodeSetEncoderClass.'
	  type: #Class>
	^PreferredBytecodeSetEncoderClass ifNil: [SecondaryBytecodeSetEncoderClass]! !

!CompiledCode class methodsFor: 'preferences' stamp: 'mt 15/Oct/2020, 4:45:18 pm (UTC)'!
preferredBytecodeSetEncoderClass: aBytecodeEncoderSubclass
	"Set the class that determines the bytecode set used to compile methods with.
			[| nPrimary nSecondary |
			nPrimary := nSecondary := 0.
			self allSubInstancesDo:
				[:cm|
				cm header >= 0
					ifTrue: [nPrimary := nPrimary + 1]
					ifFalse: [nSecondary := nSecondary + 1]].
			{nPrimary. nSecondary}]"
	| nPrimary nSecondary |
	aBytecodeEncoderSubclass ifNil: [ "Use default value."
		PreferredBytecodeSetEncoderClass := nil.
		^ self preferredBytecodeSetEncoderClass: self preferredBytecodeSetEncoderClass].
	self assert: (aBytecodeEncoderSubclass includesBehavior: BytecodeEncoder).
	(aBytecodeEncoderSubclass == PrimaryBytecodeSetEncoderClass
	 or: [aBytecodeEncoderSubclass == SecondaryBytecodeSetEncoderClass]) ifTrue:
		[PreferredBytecodeSetEncoderClass := aBytecodeEncoderSubclass.
		 ^self].
	nPrimary := nSecondary := 0.
	self allSubInstancesDo:
		[:cm|
		 cm header >= 0
			ifTrue: [nPrimary := nPrimary + 1]
			ifFalse: [nSecondary := nSecondary + 1]].
	nPrimary = 0 ifTrue:
		[self installPrimaryBytecodeSet: aBytecodeEncoderSubclass.
		 ^self preferredBytecodeSetEncoderClass: aBytecodeEncoderSubclass].
	nSecondary = 0 ifTrue:
		[self installSecondaryBytecodeSet: aBytecodeEncoderSubclass.
		 ^self preferredBytecodeSetEncoderClass: aBytecodeEncoderSubclass].
	self error: 'Cannot set preferred bytecode set.  Both of the current sets appear to be in use.'! !

!CompiledCode class methodsFor: 'scanning' stamp: 'mt 20/Dec/2023, 4:50:00 pm (UTC)'!
scanBlocksForLiteral: aLiteral do: aBinaryBlock
	"Evaluate aBinaryBlock with the literal scanners for aLiteral (which will be nil
	 if there are no special bytecodes that access aLiteral), and answer its value."
	
	self flag: #deprecated. "mt: Use #implicitLiteralsDo:."
	^aBinaryBlock
		value: (PrimaryBytecodeSetEncoderClass scanBlockOrNilForLiteral: aLiteral)
		value: (SecondaryBytecodeSetEncoderClass scanBlockOrNilForLiteral: aLiteral)! !

!CompiledCode class methodsFor: 'testing' stamp: 'eem 6/Feb/2022, 3:48:00 pm (UTC)'!
isCompiledCodeClass
	^true! !

!CompiledCode class methodsFor: '*Cog-Tests-xrays' stamp: 'eem 29/Jul/2025, 5:38:00 pm (UTC)'!
primitiveAllMethodsCompiledToMachineCode
	"Answer an Array of all methods currently cogged."

	<primitive: #primitiveAllMethodsCompiledToMachineCode module: '' error: ec>
	self primitiveFailed! !

!CompiledCode class methodsFor: '*Cog-Tests-xrays' stamp: 'eem 22/Sep/2025, 6:14:00 pm (UTC)'!
primitiveCogStaticSymbols
	<primitive: #primitiveCogStaticSymbols module: '' error: ec>
	self primitiveFailed! !


!CompiledBlock methodsFor: 'testing' stamp: 'eem 23/Mar/2017, 12:44:00 pm (UTC)'!
isCompiledBlock
	^true! !

!CompiledBlock methodsFor: 'testing' stamp: 'eem 1/Jan/2018, 8:26:00 pm (UTC)'!
isQuick
	^false! !

!CompiledBlock methodsFor: 'accessing' stamp: 'ClementBera 23/May/2016, 2:09:00 pm (UTC)'!
method
	"answer the compiled method that I am installed in, or nil if none."
	^self outerCode method! !

!CompiledBlock methodsFor: 'accessing' stamp: 'eem 10/Jan/2018, 8:34:00 pm (UTC)'!
methodClass
	"Answer the class that I am installed in."
	^self homeMethod methodClass! !

!CompiledBlock methodsFor: 'accessing' stamp: 'eem 10/Jan/2018, 8:35:00 pm (UTC)'!
methodNode
	^ self homeMethod methodNode! !

!CompiledBlock methodsFor: 'accessing' stamp: 'eem 11/Jan/2018, 3:45:00 pm (UTC)'!
numCopiedValues
	"Answer the number of copied values the receiver expects.
	 This is not fast as it is not expected to be needed from the
	 compiled block itself.  It is available cheaply from a block
	 closure for the method."

	| locator scanner pc |
	locator := BlockStartLocator new.
	scanner := InstructionStream on: self outerCode.
	[pc := scanner pc.
	 self == (scanner interpretNextInstructionFor: locator) ifTrue:
		[^(self outerCode abstractBytecodeMessageAt: pc) arguments second].
	 scanner atEnd] whileFalse.
	self error: 'cannot find the block creation bytecode for this compiled block in its outer code.'! !

!CompiledBlock methodsFor: 'accessing' stamp: 'ClementBera 23/May/2016, 2:09:00 pm (UTC)'!
outerCode
	"answer the compiled code that I am installed in, or nil if none."
	^self literalAt: self numLiterals! !

!CompiledBlock methodsFor: 'accessing' stamp: 'ClementBera 23/May/2016, 2:09:00 pm (UTC)'!
outerCode: aCompiledCode
	^self literalAt: self numLiterals put: aCompiledCode! !

!CompiledBlock methodsFor: 'accessing' stamp: 'eem 1/Jan/2018, 8:27:00 pm (UTC)'!
primitive
	^0! !

!CompiledBlock methodsFor: 'accessing' stamp: 'eem 10/Jan/2018, 8:35:00 pm (UTC)'!
selector
	^ self homeMethod selector! !

!CompiledBlock methodsFor: 'printing' stamp: 'eem 1/Jan/2018, 8:30:00 pm (UTC)'!
headerDescription
	"Answer a description containing the information about the form of the
	 receiver and the form of the context needed to run the receiver."

	^(ByteString new: 128) writeStream
		print: self header; cr;
		nextPutAll: '"block full'; cr;
		nextPutAll: ' numArgs: '; print: self numArgs; cr;
		nextPutAll: ' numTemps: '; print: self numTemps; cr;
		nextPutAll: ' numLiterals: '; print: self numLiterals; cr;
		nextPutAll: ' frameSize: '; print: self frameSize; cr;
		nextPutAll: ' bytecodeSet: '; nextPutAll: self bytecodeSetName;
		nextPut: $"; cr;
		contents! !

!CompiledBlock methodsFor: 'printing' stamp: 'eem 1/Oct/2025, 9:05:00 pm (UTC)'!
printOn: aStream 
	"Overrides method inherited from the byte arrayed collection."
	aStream nextPutAll: '([] in '.
	self method printReferenceOn: aStream.
	aStream space; nextPut: $".
	self printNameOn: aStream.
	aStream
		nextPut: $(;
		print: self identityHash;
		nextPutAll: ')")'! !

!CompiledBlock methodsFor: 'printing' stamp: 'eem 26/Sep/2025, 4:21:00 pm (UTC)'!
printReferenceOn: aStream
	"Override to indicate that this is a block, and to print a null reference when
	 the CompiledBlock is only partially initialized, as it is during compilation."
	| outer |
	(outer := self outerCode) isVariableBinding
		ifTrue: [aStream nextPutAll: '[] in (as yet unbound)']
		ifFalse:
			[aStream nextPut: $(.
			 outer printReferenceOn: aStream.
			 aStream nextPutAll: ') literalAt: '; print: (outer indexOfLiteral: self)]! !

!CompiledBlock methodsFor: '*Tools-Debugger' stamp: 'eem 2/Jan/2018, 2:53:00 pm (UTC)'!
canonicalArgumentName
	^ 'CompiledBlock'! !

!CompiledBlock methodsFor: 'source code management' stamp: 'eem 10/Jan/2018, 8:34:00 pm (UTC)'!
holdsTempNames
	^self homeMethod holdsTempNames! !

!CompiledBlock methodsFor: 'decompiling' stamp: 'eem 10/Jan/2018, 8:34:00 pm (UTC)'!
methodForDecompile
	^self homeMethod methodForDecompile! !

!CompiledBlock methodsFor: 'accessing-pragmas & properties' stamp: 'eem 10/Jan/2018, 8:35:00 pm (UTC)'!
pragmaAt: aKey
	"Answer the pragma with selector aKey, or nil if none."
	^self homeMethod pragmaAt: aKey! !

!CompiledBlock methodsFor: 'accessing-pragmas & properties' stamp: 'eem 11/Jan/2018, 1:45:00 pm (UTC)'!
pragmas
	^self homeMethod pragmas! !

!CompiledBlock methodsFor: 'accessing-pragmas & properties' stamp: 'eem 16/Mar/2019, 3:37:00 pm (UTC)'!
pragmasAt: aSelector
	"Answer all pragmas with selector aSelector."
	^self homeMethod pragmasAt: aSelector! !

!CompiledBlock methodsFor: 'accessing-pragmas & properties' stamp: 'eem 11/Jan/2018, 1:46:00 pm (UTC)'!
propertyKeysAndValuesDo: aBlock
	"Enumerate the receiver with all the keys and values."
	^self homeMethod propertyKeysAndValuesDo: aBlock! !

!CompiledBlock methodsFor: 'accessing-pragmas & properties' stamp: 'eem 11/Jan/2018, 1:46:00 pm (UTC)'!
propertyValueAt: propName
	^self homeMethod propertyValueAt: propName! !

!CompiledBlock methodsFor: 'accessing-pragmas & properties' stamp: 'eem 11/Jan/2018, 1:46:00 pm (UTC)'!
propertyValueAt: propName ifAbsent: aBlock
	^self homeMethod propertyValueAt: propName ifAbsent: aBlock! !

!CompiledBlock methodsFor: 'accessing-pragmas & properties' stamp: 'eem 11/Jan/2018, 1:47:00 pm (UTC)'!
propertyValueAt: propName put: propValue
	"Set or add the property with key propName and value propValue.
	 If the receiver does not yet have a method properties create one and replace
	 the selector with it.  Otherwise, either relace propValue in the method properties
	 or replace method properties with one containing the new property."
	^self homeMethod propertyValueAt: propName put: propValue! !

!CompiledBlock methodsFor: 'accessing-pragmas & properties' stamp: 'eem 11/Jan/2018, 1:47:00 pm (UTC)'!
removeProperty: propName
	"Remove the property propName if it exists.
	 Do _not_ raise an error if the property is missing."
	^self homeMethod removeProperty: propName! !

!CompiledBlock methodsFor: 'accessing-pragmas & properties' stamp: 'eem 11/Jan/2018, 1:47:00 pm (UTC)'!
removeProperty: propName ifAbsent: aBlock
	"Remove the property propName if it exists.
	 Answer the evaluation of aBlock if the property is missing."
	^self homeMethod removeProperty: propName ifAbsent: aBlock! !

!CompiledBlock methodsFor: '*Tools-Debugger-support' stamp: 'eem 10/Jan/2018, 8:33:00 pm (UTC)'!
blockExtentsToTempsMap
	^self homeMethod blockExtentsToTempsMap! !

!CompiledBlock methodsFor: '*Tools-Debugger-support' stamp: 'eem 10/Jan/2018, 8:33:00 pm (UTC)'!
debuggerMap
	^self homeMethod debuggerMap! !

!CompiledBlock methodsFor: '*Tools-Debugger-support' stamp: 'eem 7/Jan/2018, 6:25:00 pm (UTC)'!
startKey
	"The startKey is used as a key to identify the active sequence of temporaries for a block or
	 method in a DebuggerMethodMapForClosureCompiledMethod's startKeysToTempRefs map."
	^self! !

!CompiledBlock methodsFor: 'comparing' stamp: 'eem 13/Jan/2018, 10:09:00 pm (UTC)'!
hasSameLiteralsAs: aMethod
	"Answer whether the receiver has the same sequence of literals as the argument.
	 Do not fully compare the last literal as this is the outerCode back pointer to the
	 containing method or block, and following it would cause infinite recursion.  In any
	 case this is a useful definition because it considers identical block methods in other-
	 wise different containing blocks or methods to be the same, which makes sense."
	| numLits |
	numLits := self numLiterals.
	numLits = aMethod numLiterals ifFalse: [^false].
	1 to: numLits - 1 do:
		[:i| | lit1 lit2 |
		lit1 := self literalAt: i.
		lit2 := aMethod literalAt: i.
		(lit1 == lit2 or: [lit1 literalEqual: lit2]) ifFalse:
			[^false]].
	^(self literalAt: numLits) isCompiledCode = (aMethod literalAt: numLits) isCompiledCode! !

!CompiledBlock methodsFor: 'literals' stamp: 'eem 3/Jan/2021, 12:21:00 am (UTC)'!
anyAndAllMessages
	^self homeMethod anyAndAllMessages! !

!CompiledBlock methodsFor: 'literals' stamp: 'mt 4/Jul/2019, 11:53:00 am (UTC)'!
codeLiteralsDo: aBlock
	"Overwritten to not cause infinite loop."

	aBlock value: self.

	self literalsDo: [:literal |
		(literal isCompiledCode and: [literal ~~ self outerCode]) ifTrue: [
			literal codeLiteralsDo: aBlock]].! !

!CompiledBlock methodsFor: 'copying' stamp: 'eem 16/Jun/2018, 6:42:00 pm (UTC)'!
postCopy
	1 to: self numLiterals - 1 do:
		[:index| | lit |
		 (lit := self literalAt: index) isCompiledCode ifTrue:
			[lit outerCode: self; postCopy]]! !

!CompiledBlock methodsFor: '*60Deprecated-literals' stamp: 'mt 3/Jul/2019, 10:46:00 pm (UTC)'!
allSubLiterals

	self deprecated: 'Use #allLiterals.'.
	^ self allLiterals! !

!CompiledBlock methodsFor: 'private-copying' stamp: 'eem 9/Oct/2020, 10:02:00 pm (UTC)'!
copyWithOuterCode: aCompiledCode
	"Private; answer a shallow copy of the receiver updated with deep copies of
	 embedded block methods and a reference to aCompiledCode as the outer code."
	| numLiterals copy |
	copy := self shallowCopy.
	1 to: (numLiterals := self numLiterals) - 1 do:
		[:i| | lit |
		(lit := copy literalAt: i) isCompiledCode ifTrue:
			[copy literalAt: i put: (lit copyWithOuterCode: copy)]].
	copy literalAt: numLiterals put: aCompiledCode.
	^copy! !

!CompiledBlock methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 8:00:18 pm (UTC)'!
inspectorClass

	^CompiledMethodInspector ! !


!CompiledMethod methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 2:39:38 pm (UTC)'!
method
	"Answer the home method associated with the receiver.
	 This is polymorphic with closure, CompiledBlock, Context etc"

	^self! !


!FullBlockClosure methodsFor: 'scanning' stamp: 'eem 1/May/2020, 1:14:00 pm (UTC)'!
abstractBytecodeMessagesDo: aBlock
	^startpcOrMethod abstractBytecodeMessagesDo: aBlock! !

!FullBlockClosure methodsFor: 'scanning' stamp: 'eem 1/May/2020, 1:07:00 pm (UTC)'!
blockCreationPC
	self shouldNotImplement! !

!FullBlockClosure methodsFor: 'private' stamp: 'eem 18/Sep/2022, 3:28:00 pm (UTC)'!
asContextWithSender: aContext
	"Inner private support method for evaluation.  Do not use unless you know what you're doing."

	^(Context newForMethod: startpcOrMethod)
		setSender: aContext
		receiver: self receiver
		closure: self
		startpc: startpcOrMethod initialPC;
		privRefresh! !

!FullBlockClosure methodsFor: 'private' stamp: 'ClementBera 1/Sep/2016, 6:42:00 pm (UTC)'!
printOn: s
	[ super printOn: s ] on: Error do: [ :ex | s << '!![' << ex messageText << ']!!' ]! !

!FullBlockClosure methodsFor: 'accessing' stamp: 'eem 1/May/2020, 1:08:00 pm (UTC)'!
endPC
	^startpcOrMethod endPC! !

!FullBlockClosure methodsFor: 'accessing' stamp: 'cb 4/Apr/2016, 9:16:00 pm (UTC)'!
home
	^ outerContext ifNotNil: [ outerContext home ]! !

!FullBlockClosure methodsFor: 'accessing' stamp: 'eem 11/Sep/2025, 12:42:00 pm (UTC)'!
homeMethod
	"Answer the home method associated with the receiver.
	 This is polymorphic with BlockClosure, CompiledCode, Context etc."

	^startpcOrMethod homeMethod! !

!FullBlockClosure methodsFor: 'accessing' stamp: 'eem 1/May/2020, 1:11:00 pm (UTC)'!
method
	^startpcOrMethod! !

!FullBlockClosure methodsFor: 'accessing' stamp: 'cb 8/Apr/2016, 8:05:00 pm (UTC)'!
numArgs: n
	numArgs := n! !

!FullBlockClosure methodsFor: 'accessing' stamp: 'eem 1/May/2020, 1:08:00 pm (UTC)'!
numTemps
	^startpcOrMethod numTemps! !

!FullBlockClosure methodsFor: 'accessing' stamp: 'cb 8/Apr/2016, 8:05:00 pm (UTC)'!
outerContext: ctxt
	outerContext := ctxt! !

!FullBlockClosure methodsFor: 'accessing' stamp: 'cb 4/Apr/2016, 9:17:00 pm (UTC)'!
receiver
	^ receiver! !

!FullBlockClosure methodsFor: 'accessing' stamp: 'eem 6/Apr/2016, 6:35:00 pm (UTC)'!
receiver: anObject
	receiver := anObject! !

!FullBlockClosure methodsFor: 'accessing' stamp: 'eem 1/May/2020, 1:14:00 pm (UTC)'!
size
	"Answer closure's bytecode size (number of bytes) by accessing
	 the closure's method."
	^startpcOrMethod endPC - startpcOrMethod initialPC + 1! !

!FullBlockClosure methodsFor: 'accessing' stamp: 'eem 1/May/2020, 1:15:00 pm (UTC)'!
startpc
	^startpcOrMethod initialPC! !

!FullBlockClosure methodsFor: 'simulation' stamp: 'HAW 5/Aug/2026, 8:43:33 pm (UTC)'!
simulateValueWithArguments: anArray caller: aContext
	"Simulate the valueWithArguments: primitive. Fail if anArray is not an array of the right arity."
	| newContext |
	newContext := (MethodContext newForMethod: startpc)
						setSender: aContext
						receiver: receiver
						closure: self
						startpc: startpc initialPC.
	((newContext objectClass: anArray) ~~ Array
	 or: [numArgs ~= anArray size]) ifTrue:
		[^MethodContext primitiveFailTokenFor: nil].
	newContext stackp: startpc numTemps.
	1 to: numArgs do:
		[:i| newContext at: i put: (anArray at: i)].
	1 to: self basicSize do:
		[:i| newContext at: i + numArgs put: (self at: i)].
	^newContext! !

!FullBlockClosure methodsFor: 'evaluating' stamp: 'eem 28/Oct/2020, 9:01:00 pm (UTC)'!
cull: firstArg
	"Activate the receiver, with one or zero arguments."
	<primitive: 207> "Handle the one argument case primitively"
	numArgs >= 1 ifTrue: [ ^self value: firstArg ].
	^self value! !

!FullBlockClosure methodsFor: 'evaluating' stamp: 'eem 28/Oct/2020, 9:02:00 pm (UTC)'!
cull: firstArg cull: secondArg
	"Activate the receiver, with two or less arguments."
	<primitive: 207> "Handle the two argument case primitively"
	numArgs >= 2 ifTrue: [ ^self value: firstArg value: secondArg ].	
	numArgs = 1 ifTrue: [ ^self value: firstArg ].
	^self value! !

!FullBlockClosure methodsFor: 'evaluating' stamp: 'eem 28/Oct/2020, 9:05:00 pm (UTC)'!
cull: firstArg cull: secondArg cull: thirdArg
	"Activate the receiver, with three or less arguments."
	<primitive: 207> "Handle the three argument case primitively"
	numArgs >= 2 ifTrue:
		[numArgs >= 3 ifTrue:
			[^self value: firstArg value: secondArg value: thirdArg].
		^self value: firstArg value: secondArg].
	numArgs = 1 ifTrue:
		[^self value: firstArg].
	^self value! !

!FullBlockClosure methodsFor: 'evaluating' stamp: 'eem 28/Oct/2020, 9:07:00 pm (UTC)'!
cull: firstArg cull: secondArg cull: thirdArg cull: fourthArg
	"Activate the receiver, with four or less arguments."
	<primitive: 207> "Handle the four argument case primitively"
	numArgs >= 3 ifTrue:
		[numArgs >= 4 ifTrue:
			[^self value: firstArg value: secondArg value: thirdArg value: fourthArg].
		^self value: firstArg value: secondArg value: thirdArg].
	numArgs = 2 ifTrue:
		[^self value: firstArg value: secondArg].
	numArgs = 1 ifTrue:
		[^self value: firstArg].
	^self value! !

!FullBlockClosure methodsFor: 'evaluating' stamp: 'ct 2/Mar/2021, 10:11:00 pm (UTC)'!
cull: firstArg cull: secondArg cull: thirdArg cull: fourthArg cull: fifthArg
	"Activate the receiver, with five or less arguments."
	<primitive: 207> "Handle the five argument case primitively"

	^ numArgs
		caseOf: {
			[5] -> [self value: firstArg value: secondArg value: thirdArg value: fourthArg value: fifthArg].
			[4] -> [self value: firstArg value: secondArg value: thirdArg value: fourthArg].
			[3] -> [self value: firstArg value: secondArg value: thirdArg].
			[2] -> [self value: firstArg value: secondArg].
			[1] -> [self value: firstArg].
			[0] -> [self value] }
		otherwise: [self numArgsError: numArgs]! !

!FullBlockClosure methodsFor: 'evaluating' stamp: 'eem 28/Oct/2020, 9:10:00 pm (UTC)'!
value
	"Activate the receiver, creating a closure activation (MethodContext)
	 whose closure is the receiver and whose caller is the sender of this
	 message. Supply the copied values to the activation as its copied
	 temps. Primitive. Essential."
	<primitive: 207>
	numArgs ~= 0 ifTrue:
		[self numArgsError: 0].
	^self primitiveFailed! !

!FullBlockClosure methodsFor: 'evaluating' stamp: 'eem 28/Oct/2020, 9:10:00 pm (UTC)'!
value: firstArg
	"Activate the receiver, creating a closure activation (MethodContext)
	 whose closure is the receiver and whose caller is the sender of this
	 message. Supply the argument and copied values to the activation
	 as its argument and copied temps. Primitive. Essential."
	<primitive: 207>
	numArgs ~= 1 ifTrue:
		[self numArgsError: 1].
	^self primitiveFailed! !

!FullBlockClosure methodsFor: 'evaluating' stamp: 'eem 28/Oct/2020, 9:10:00 pm (UTC)'!
value: firstArg value: secondArg
	"Activate the receiver, creating a closure activation (MethodContext)
	 whose closure is the receiver and whose caller is the sender of this
	 message. Supply the arguments and copied values to the activation
	 as its arguments and copied temps. Primitive. Essential."
	<primitive: 207>
	numArgs ~= 2 ifTrue:
		[self numArgsError: 2].
	^self primitiveFailed! !

!FullBlockClosure methodsFor: 'evaluating' stamp: 'eem 28/Oct/2020, 9:10:00 pm (UTC)'!
value: firstArg value: secondArg value: thirdArg
	"Activate the receiver, creating a closure activation (MethodContext)
	 whose closure is the receiver and whose caller is the sender of this
	 message. Supply the arguments and copied values to the activation
	 as its arguments and copied temps. Primitive. Essential."
	<primitive: 207>
	numArgs ~= 3 ifTrue:
		[self numArgsError: 3].
	^self primitiveFailed! !

!FullBlockClosure methodsFor: 'evaluating' stamp: 'eem 28/Oct/2020, 9:10:00 pm (UTC)'!
value: firstArg value: secondArg value: thirdArg value: fourthArg
	"Activate the receiver, creating a closure activation (MethodContext)
	 whose closure is the receiver and whose caller is the sender of this
	 message. Supply the arguments and copied values to the activation
	 as its arguments and copied temps. Primitive. Essential."
	<primitive: 207>
	numArgs ~= 4 ifTrue:
		[self numArgsError: 4].
	^self primitiveFailed! !

!FullBlockClosure methodsFor: 'evaluating' stamp: 'eem 28/Oct/2020, 9:10:00 pm (UTC)'!
value: firstArg value: secondArg value: thirdArg value: fourthArg value: fifthArg
	"Activate the receiver, creating a closure activation (MethodContext)
	 whose closure is the receiver and whose caller is the sender of this
	 message. Supply the arguments and copied values to the activation
	 as its arguments and copied temps. Primitive. Essential."
	<primitive: 207>
	numArgs ~= 5 ifTrue:
		[self numArgsError: 5].
	^self primitiveFailed! !

!FullBlockClosure methodsFor: 'evaluating' stamp: 'eem 7/Apr/2016, 3:02:00 pm (UTC)'!
valueNoContextSwitch
	"An exact copy of BlockClosure>>value except that this version will not preempt
	 the current process on block activation if a higher-priority process is runnable.
	 Primitive. Essential."
	<primitive: 209>
	numArgs ~= 0 ifTrue:
		[self numArgsError: 0].
	self primitiveFailed! !

!FullBlockClosure methodsFor: 'evaluating' stamp: 'eem 7/Apr/2016, 3:02:00 pm (UTC)'!
valueNoContextSwitch: anArg
	"An exact copy of BlockClosure>>value: except that this version will not preempt
	 the current process on block activation if a higher-priority process is runnable.
	 Primitive. Essential."
	<primitive: 209>
	numArgs ~= 1 ifTrue:
		[self numArgsError: 1].
	self primitiveFailed! !

!FullBlockClosure methodsFor: 'evaluating' stamp: 'eem 28/Oct/2020, 9:10:00 pm (UTC)'!
valueWithArguments: anArray
	"Activate the receiver, creating a closure activation (MethodContext)
	 whose closure is the receiver and whose caller is the sender of this
	 message. Supply the arguments in an anArray and copied values to
	 the activation as its arguments and copied temps. Primitive. Essential."
	<primitive: 208>
	numArgs ~= anArray size ifTrue:
		[self numArgsError: anArray size].
	^self primitiveFailed! !

!FullBlockClosure methodsFor: 'testing' stamp: 'eem 1/May/2020, 1:08:00 pm (UTC)'!
hasMethodReturn
	"Answer whether the receiver has a method-return ('^') in its code."
	^startpcOrMethod hasMethodReturn! !

!FullBlockClosure methodsFor: 'testing' stamp: 'eem 15/Dec/2017, 3:52:00 pm (UTC)'!
isFullBlock
	^true! !

!FullBlockClosure methodsFor: 'initialize-release' stamp: 'eem 1/Jan/2018, 9:44:00 pm (UTC)'!
outerContext: aContext startpc: aStartpc numArgs: argCount copiedValues: anArrayOrNil
	self shouldNotImplement! !

!FullBlockClosure methodsFor: 'initialize-release' stamp: 'eem 1/May/2020, 12:55:00 pm (UTC)'!
receiver: aReceiver outerContext: aContextOrNil method: aCompiledBlock copiedValues: anArrayOrNil
	receiver := aReceiver.
	outerContext := aContextOrNil.
	startpcOrMethod := aCompiledBlock.
	numArgs := aCompiledBlock numArgs.
	1 to: self numCopiedValues do:
		[:i|
		self at: i put: (anArrayOrNil at: i)]! !

!FullBlockClosure methodsFor: 'comparing' stamp: 'eem 1/May/2020, 1:36:00 pm (UTC)'!
= aClosure
	self == aClosure ifTrue: [^true].
	aClosure class == self class ifFalse: [^false].
	^startpcOrMethod = aClosure method
	 and: [outerContext = aClosure outerContext or: [self isClean]]! !

!FullBlockClosure methodsFor: '*VMMaker-interpreter simulator' stamp: 'eem 17/Oct/2021, 5:55:00 pm (UTC)'!
shouldStopIfAtPC: address
	<primitive: 207>
	^self cull: address! !


!FullBlockClosure class methodsFor: 'instance creation' stamp: 'eem 1/Jan/2018, 9:49:00 pm (UTC)'!
receiver: aReceiver outerContext: aContextOrNil method: aCompiledBlock copiedValues: anArrayOrNil
	^(self new: anArrayOrNil basicSize)
		receiver: aReceiver
		outerContext: aContextOrNil
		method: aCompiledBlock
		copiedValues: anArrayOrNil! !

!FullBlockClosure class methodsFor: 'class initialization' stamp: 'mt 9/Mar/2021, 2:38:00 pm (UTC)'!
initialize
	"Also see SmalltalkImage >> #recreateSpecialObjectsArray."
	
	(Smalltalk specialObjectsArray at: 38)
		ifNil: [Smalltalk specialObjectsArray at: 38 put: self].! !


!CompiledMethodTrailer methodsFor: 'initialize-release' stamp: 'Igor.Stasenko 13/Dec/2009, 2:38:00 pm (UTC)'!
clear
	kind := #NoTrailer.
	size := 1.
	data := encodedData := method := nil! !

!CompiledMethodTrailer methodsFor: 'initialize-release' stamp: 'Igor.Stasenko 13/Dec/2009, 2:51:00 pm (UTC)'!
initialize
	self clear! !

!CompiledMethodTrailer methodsFor: 'initialize-release' stamp: 'ul 31/Dec/2009, 8:05:00 pm (UTC)'!
method: aMethod

	| flagByte index |
	data := size := nil.
	method := aMethod.
	flagByte := method at: method size.

	"trailer kind encoded in 6 high bits of last byte"
	index := flagByte >> 2 + 1.
	kind := self class trailerKinds at: index.

	"decode the trailer bytes"
	self perform: (self class trailerKindDecoders at: index).
	
	"after decoding the trailer, size must be set"
	self assert: size notNil
	
! !

!CompiledMethodTrailer methodsFor: 'creating a method' stamp: 'eem 20/May/2012, 2:42:00 pm (UTC)'!
compiledMethodClass
	"Allow subclasses to create instyances of classes other than CompiledMethod."

	^CompiledMethod! !

!CompiledMethodTrailer methodsFor: 'creating a method' stamp: 'eem 9/Oct/2020, 10:34:00 pm (UTC)'!
copyToMethod: aCompiledMethod
	"Copy the encoded trailer data to aCompiledMethod. Answer aCompiledMethod."
	| delta |
	delta := aCompiledMethod size - self size.
	1 to: size do:
		[:i | aCompiledMethod at: delta + i put: (encodedData at: i)].
	^aCompiledMethod! !

!CompiledMethodTrailer methodsFor: 'creating a method' stamp: 'eem 9/Oct/2020, 10:36:00 pm (UTC)'!
createMethod: numberOfBytesForAllButTrailer class: aCompiledMethodClass header: headerWord
	"Answer a new compiled method of the given class, headerWord (which defines the number of literals)
	 and with the receiver asd its encoded trailer."
	^self copyToMethod: (aCompiledMethodClass newMethod: numberOfBytesForAllButTrailer + self size header: headerWord)! !

!CompiledMethodTrailer methodsFor: 'decoding' stamp: 'Igor.Stasenko 13/Dec/2009, 6:31:00 pm (UTC)'!
decodeClearedTrailer
	"Size is set in #decodeLengthField"

	self decodeLengthField.
! !

!CompiledMethodTrailer methodsFor: 'decoding' stamp: 'Igor.Stasenko 13/Dec/2009, 6:57:00 pm (UTC)'!
decodeEmbeddedSourceQCompress

	"data is string with method's source code, encoded using qCompress method"
	self qDecompress.! !

!CompiledMethodTrailer methodsFor: 'decoding' stamp: 'Igor.Stasenko 13/Dec/2009, 2:56:00 pm (UTC)'!
decodeNoTrailer
	"Not much to decode here"
	size := 1. ! !

!CompiledMethodTrailer methodsFor: 'decoding' stamp: 'Igor.Stasenko 13/Dec/2009, 7:35:00 pm (UTC)'!
decodeSourceBySelector

	"no data, size = 1"
	
	size := 1.! !

!CompiledMethodTrailer methodsFor: 'decoding' stamp: 'Igor.Stasenko 21/Dec/2009, 12:36:00 am (UTC)'!
decodeSourceByStringIdentifier

	"A method source is determined by a class + string identifier"
	| len |
	
	len := self decodeLengthField.

	data := (ReadStream on: method from: method size - size+1 to: method size - size + len) contents asString convertFromEncoding: 'utf8'! !

!CompiledMethodTrailer methodsFor: 'decoding' stamp: 'Igor.Stasenko 13/Dec/2009, 2:25:00 pm (UTC)'!
decodeSourcePointer

	"Trailer is a source pointer"
	| msz |
	
	size := 4.
	msz := method size.
	data := (method at: msz) - 251 << 8 + (method at: msz-1) << 8
	 + (method at: msz-2) << 8 + (method at: msz-3).
	
! !

!CompiledMethodTrailer methodsFor: 'decoding' stamp: 'Igor.Stasenko 13/Dec/2009, 6:57:00 pm (UTC)'!
decodeTempsNamesQCompress

	"data is string with method's temporary names, encoded using qCompress method"
	self qDecompress.! !

!CompiledMethodTrailer methodsFor: 'decoding' stamp: 'Igor.Stasenko 13/Dec/2009, 7:34:00 pm (UTC)'!
decodeUndefined
	self error: 'undefined method encoding'! !

!CompiledMethodTrailer methodsFor: 'decoding' stamp: 'Igor.Stasenko 13/Dec/2009, 10:34:00 pm (UTC)'!
decodeVarLengthSourcePointer

	| pos shift |
	
	pos := method size-1.
	shift := data := 0.
	
	[ | value | 
		value := method at: pos.
		data := (value bitAnd: 16r7F) << shift + data.
		pos := pos - 1.
		shift := shift + 7.
		value > 127 ] whileTrue.

	size := method size - pos.! !

!CompiledMethodTrailer methodsFor: 'decoding' stamp: 'Igor.Stasenko 21/Dec/2009, 12:33:00 am (UTC)'!
qDecompress 
	"Trailer is compressed string using qCompress method + length field + 1 byte
	
	Decompress strings compressed by qCompress:.
	Most common 11 chars get values 0-10 packed in one 4-bit nibble;
	next most common 52 get values 12-15 (2 bits) * 16 plus next nibble;
	escaped chars get three nibbles"
	| len str input |
	
	len := self decodeLengthField.
 	input := (ReadStream on: method from: method size - size+1 to: method size - size + len).
	
	str := String streamContents:
		[:strm | | nextNibble nibble peek charTable |
		charTable :=  "Character encoding table must match qCompress:"
		'ear tonsilcmbdfghjkpquvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ012345[]()'.
		peek := true.
		nextNibble := [peek
						ifTrue: [peek := false. input peek ifNil: [0] ifNotNil: [:b| b // 16]]
						ifFalse: [peek := true. input next ifNil: [0] ifNotNil: [:b| b \\ 16]]].
		[input atEnd] whileFalse:
			[(nibble := nextNibble value) = 0
				ifTrue: [input atEnd ifFalse:
						[strm nextPut: (Character value: nextNibble value * 16 + nextNibble value)]]
				ifFalse:
					[nibble <= 11
						ifTrue:
							[strm nextPut: (charTable at: nibble)]
						ifFalse:
							[strm nextPut: (charTable at: nibble-12 * 16 + nextNibble value)]]]].
			
	data := str convertFromEncoding: 'utf8'! !

!CompiledMethodTrailer methodsFor: 'encoding' stamp: 'Igor.Stasenko 13/Dec/2009, 5:30:00 pm (UTC)'!
decodeExtendedKind

	"reserved for future use"
	self shouldBeImplemented.
! !

!CompiledMethodTrailer methodsFor: 'encoding' stamp: 'Igor.Stasenko 13/Dec/2009, 9:40:00 pm (UTC)'!
encode

	encodedData := nil.
	
	"encode the trailer into byte array"
	self perform: ('encode' , kind) asSymbol.

	self assert: (encodedData notNil and: [encodedData size > 0 ]).
	
	"set the size"
	size := encodedData size.! !

!CompiledMethodTrailer methodsFor: 'encoding' stamp: 'Igor.Stasenko 13/Dec/2009, 6:16:00 pm (UTC)'!
encodeClearedTrailer

	"A cleared trailer is replaced by #NoTrailer, when used for encoding"
	self clear.
	kind := #NoTrailer.
	
	^ self encode! !

!CompiledMethodTrailer methodsFor: 'encoding' stamp: 'Igor.Stasenko 13/Dec/2009, 5:29:00 pm (UTC)'!
encodeEmbeddedSourceQCompress

	"data is string with method's source code, encode it using qCompress method"
	self encodeUsingQCompress
! !

!CompiledMethodTrailer methodsFor: 'encoding' stamp: 'Igor.Stasenko 13/Dec/2009, 6:02:00 pm (UTC)'!
encodeExtendedKind

	"reserved for future use"
	self error: 'Not yet implemented'.
! !

!CompiledMethodTrailer methodsFor: 'encoding' stamp: 'Igor.Stasenko 13/Dec/2009, 2:55:00 pm (UTC)'!
encodeNoTrailer

	encodedData := ByteArray with: self kindAsByte! !

!CompiledMethodTrailer methodsFor: 'encoding' stamp: 'Igor.Stasenko 13/Dec/2009, 5:23:00 pm (UTC)'!
encodeSourceBySelector

	"A method source is determined by a class + selector where it is installed to"
	encodedData := ByteArray with: self kindAsByte! !

!CompiledMethodTrailer methodsFor: 'encoding' stamp: 'nice 26/Dec/2009, 4:20:00 am (UTC)'!
encodeSourceByStringIdentifier

	"A method source is determined by a class + string identifier"
	
	self assert: (data isString).
	
	encodedData := ByteArray streamContents: [:str |
		| utf8str len |
		utf8str := (data convertToEncoding: 'utf8') asByteArray.
		str nextPutAll: utf8str.
		len := self encodeLengthField: utf8str size.
		str nextPutAll: len.
		str nextPut: self kindAsByte + (len size -1)
	]! !

!CompiledMethodTrailer methodsFor: 'encoding' stamp: 'Igor.Stasenko 13/Dec/2009, 2:43:00 pm (UTC)'!
encodeSourcePointer

	encodedData := ByteArray new: 4.
	encodedData at: 4 put: (data >> 24) + 251.

	1 to: 3 do: [:i |
		encodedData at: 4-i put: ((data bitShift: (i-3)*8) bitAnd: 16rFF)]! !

!CompiledMethodTrailer methodsFor: 'encoding' stamp: 'Igor.Stasenko 13/Dec/2009, 4:30:00 pm (UTC)'!
encodeTempsNamesQCompress

	"data is string with method's temporary names, encode it using qCompress method"
	self encodeUsingQCompress
! !

!CompiledMethodTrailer methodsFor: 'encoding' stamp: 'Igor.Stasenko 13/Dec/2009, 5:38:00 pm (UTC)'!
encodeUndefined

	self error: 'use of an undefined kind of trailer encoding'! !

!CompiledMethodTrailer methodsFor: 'encoding' stamp: 'Igor.Stasenko 13/Dec/2009, 4:26:00 pm (UTC)'!
encodeUsingQCompress

	"data is string, encode it using qCompress method"
	| str length encodedLength |

	self assert: data isString.
	str := self qCompress: data.
	length := str position.
	encodedLength := self encodeLengthField: length.

	str nextPutAll: encodedLength.
	"trailing byte"
	str nextPut: (self kindAsByte + encodedLength size - 1).
	
	encodedData := str contents
	! !

!CompiledMethodTrailer methodsFor: 'encoding' stamp: 'IgorStasenko 10/May/2011, 4:21:00 pm (UTC)'!
encodeVarLengthSourcePointer

	"source pointer must be >=0"
	[data >= 0] assert.
	
	encodedData := 
		data = 0 ifTrue: [ #[0] ] 
		ifFalse: [ ByteArray streamContents: [:str |
		| value |
		value := data.
		[value > 0] whileTrue: [
			value > 127 ifTrue: [ str nextPut: 128 + (value bitAnd: 16r7F) ]
				ifFalse: [ str nextPut: value. ].
			value := value >> 7.
			].
		]].
	encodedData := encodedData reversed copyWith: (self kindAsByte)! !

!CompiledMethodTrailer methodsFor: 'private' stamp: 'Igor.Stasenko 13/Dec/2009, 6:29:00 pm (UTC)'!
decodeLengthField

	"used in various encodings, where length field is preceeding the last trailer byte.
	Two least significant bits in last byte denoting the number of bytes for length field"
	
	| numBytes pos length |

	pos := method size.
	numBytes := ((method at: pos) bitAnd: 3) + 1.
	
	length := 0.
	1 to: numBytes do: [:i |
		length := length << 8 + (method at: pos - i ).
		].
	size := 1 + numBytes + length.
	
	^ length! !

!CompiledMethodTrailer methodsFor: 'private' stamp: 'Igor.Stasenko 13/Dec/2009, 4:28:00 pm (UTC)'!
encodeLengthField: integer

	| bytes value |
	self assert: (integer > 0).

	value := integer.
	
	bytes := ByteArray streamContents: [:str |
		[ value > 0 ] whileTrue: [
			str nextPut: (value bitAnd: 255).
			value := value >> 8 ]].

	"no more than 4 bytes for length field"
	self assert: (bytes size <=4).

	^ bytes! !

!CompiledMethodTrailer methodsFor: 'private' stamp: 'ul 15/Nov/2010, 1:11:00 pm (UTC)'!
kindAsByte
	| index |
	index := self class trailerKinds indexOf: kind.
	self assert: (index ~= 0).

	^ (index - 1) << 2! !

!CompiledMethodTrailer methodsFor: 'private' stamp: 'ul 27/Feb/2017, 3:24:00 am (UTC)'!
qCompress: string
	"A very simple text compression routine designed for method temp names.
	 Most common 11 chars get values 1-11 packed in one 4-bit nibble;
	 the next most common get values 12-15 (2 bits) * 16 plus next nibble;
	 unusual ones get three nibbles, the first being the escape nibble 0.

	Answer the write stream with compressed data inside"

	| utf8str stream oddNibble |

	string isEmpty ifTrue:
		[^self qCompress: ' '].
	utf8str := string convertToEncoding: 'utf8'.

	stream := WriteStream on: (ByteArray new: utf8str size).
	oddNibble := nil.

	utf8str do:	[:char | | ix |
		ix := 'ear tonsilcmbdfghjkpquvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ012345[]()'
			indexOf: char.
		(ix = 0
			ifTrue:
				[{ 0. char asInteger // 16. char asInteger \\ 16 }]
			ifFalse:
				[ix <= 11
					ifTrue: [{ ix }]
					ifFalse: [{ ix//16+12. ix\\16 }]])
				do: [:nibble |
					oddNibble
						ifNotNil: [stream nextPut: oddNibble*16 + nibble. oddNibble := nil]
						ifNil: [oddNibble := nibble]]].
	oddNibble ifNotNil: "4 = 'ear tonsil' indexOf: Character space"
		[stream nextPut: oddNibble * 16 + 4].
	^ stream
! !

!CompiledMethodTrailer methodsFor: 'accessing' stamp: 'Igor.Stasenko 13/Dec/2009, 6:50:00 pm (UTC)'!
endPC
	"Answer the index of the last bytecode."
	
	method ifNil: [ self error: 'Cannot determine the endPC without compiled method' ].
	
	"if method set, then size should be set as well"
	^ method size - size! !

!CompiledMethodTrailer methodsFor: 'accessing' stamp: 'Igor.Stasenko 13/Dec/2009, 10:15:00 pm (UTC)'!
kind
	"Answer a symbolic name of trailer kind.
	See #trailerKinds on class side and class comment for details"
	
	^ kind! !

!CompiledMethodTrailer methodsFor: 'accessing' stamp: 'Igor.Stasenko 14/Dec/2009, 12:49:00 am (UTC)'!
setSourceBySelector

	"Trailer is used to indicate that method's source code can be retrieved by 
	sending #getSourceCodeBySelector: message to method's class" 
	
	self clear.
	kind := #SourceBySelector! !

!CompiledMethodTrailer methodsFor: 'accessing' stamp: 'eem 9/Oct/2020, 10:31:00 pm (UTC)'!
size
	"Answer the size of method's trailer , in bytes"
	encodedData ifNil: [self encode].
	^size! !

!CompiledMethodTrailer methodsFor: 'accessing' stamp: 'Igor.Stasenko 14/Dec/2009, 12:47:00 am (UTC)'!
sourceCode
	"Answer the source code of compiled method.
	Note: it does not attempts to read from source files using sourcePointer,
	nor reconstruct the source code using temp names"
	
	(kind == #EmbeddedSourceQCompress or: [ kind == #EmbeddedSourceZip ]) ifTrue: [
		^ data ].
	
	kind == #SourceBySelector ifTrue: [
		^ method methodClass getSourceCodeBySelector: method selector ].
	
	kind == #SourceByStringIdentifier ifTrue: [
		^ method methodClass getSourceCodeByIdentifier: data ].

	^ nil! !

!CompiledMethodTrailer methodsFor: 'accessing' stamp: 'Igor.Stasenko 23/Dec/2009, 1:23:00 am (UTC)'!
sourceCode: aString
	"Embed the source code into compiled method trailer, 
	pick best compression method"
	| temp |
	self clear.
	kind := #EmbeddedSourceQCompress.
	data := aString asString. "add Text support in future?"
	
	self encode.
	temp := encodedData.

	kind := #EmbeddedSourceZip.
	self encode.
	encodedData size > temp size ifTrue: [
		encodedData := temp.
		kind := #EmbeddedSourceQCompress.
		size := encodedData size.
		]! !

!CompiledMethodTrailer methodsFor: 'accessing' stamp: 'Igor.Stasenko 14/Dec/2009, 12:03:00 am (UTC)'!
sourceIdentifier
	"Trailer is used to indicate that method's source code can be retrieved by 
	sending #getSourceCodeByIdentifier: message to method's class" 

	^ (kind == #SourceByStringIdentifier) ifTrue: [ data ] ifFalse: [ nil ].

! !

!CompiledMethodTrailer methodsFor: 'accessing' stamp: 'Igor.Stasenko 14/Dec/2009, 12:03:00 am (UTC)'!
sourceIdentifier: aString

	"Trailer is used to indicate that method's source code can be retrieved by 
	sending #getSourceCodeByIdentifier: message to method's class" 
	
	self clear.
	data := aString.
	kind := #SourceByStringIdentifier.
	self encode.
! !

!CompiledMethodTrailer methodsFor: 'accessing' stamp: 'Igor.Stasenko 13/Dec/2009, 2:27:00 pm (UTC)'!
sourcePointer

	^ (kind == #SourcePointer or: [ kind == #VarLengthSourcePointer ] )
		ifTrue: [ data ]
		ifFalse: [ 0 ]
! !

!CompiledMethodTrailer methodsFor: 'accessing' stamp: 'Igor.Stasenko 13/Dec/2009, 2:39:00 pm (UTC)'!
sourcePointer: ptr

	self clear.
	data := ptr.
	"see if we can encode pointer using 4-byte trailer"
	kind := (ptr between: 16r1000000 and: 16r4FFFFFF) 
		ifTrue: [ #SourcePointer ] ifFalse: [ #VarLengthSourcePointer ].
	! !

!CompiledMethodTrailer methodsFor: 'accessing' stamp: 'Igor.Stasenko 13/Dec/2009, 11:54:00 pm (UTC)'!
tempNames
	"Answer the string, containing the temps names or nil "
	^ (kind == #TempsNamesQCompress or: [ kind == #TempsNamesZip ]) 
		ifTrue: [ data ] ifFalse: [ nil ]! !

!CompiledMethodTrailer methodsFor: 'accessing' stamp: 'Igor.Stasenko 13/Dec/2009, 11:52:00 pm (UTC)'!
tempNames: aString
	"Embed the temp names string into compiled method trailer, 
	pick best compression method"
	| temp |
	self clear.
	kind := #TempsNamesQCompress.
	data := aString.
	
	self encode.
	temp := encodedData.

	kind := #TempsNamesZip.
	self encode.
	encodedData size > temp size ifTrue: [
		encodedData := temp.
		kind := #TempsNamesQCompress.
		size := encodedData size.
		]! !

!CompiledMethodTrailer methodsFor: 'testing' stamp: 'Igor.Stasenko 13/Dec/2009, 7:52:00 pm (UTC)'!
hasSourcePointer
	^  kind == #SourcePointer or: [ kind == #VarLengthSourcePointer ] ! !

!CompiledMethodTrailer methodsFor: 'testing' stamp: 'Igor.Stasenko 13/Dec/2009, 7:51:00 pm (UTC)'!
hasTempNames
	^ kind == #TempsNamesQCompress or: [ kind == #TempsNamesZip ]! !

!CompiledMethodTrailer methodsFor: 'testing' stamp: 'Igor.Stasenko 13/Dec/2009, 7:54:00 pm (UTC)'!
isEmpty
	^ kind == #NoTrailer or: [ kind == #ClearedTrailer ]! !

!CompiledMethodTrailer methodsFor: 'testing' stamp: 'Igor.Stasenko 13/Dec/2009, 11:12:00 pm (UTC)'!
testEncoding

	"Since we are using basic protocol (#at:, #at:put: , #size) for accessing compiled method data,
	we can pass the ByteArray instance into #method: accessor and check if encoding/decoding 
	operations	is symmetrical.
	Use this method only for unit-testing purposes"
	
	encodedData ifNil: [ self encode ].
	^ CompiledMethodTrailer new method: encodedData! !

!CompiledMethodTrailer methodsFor: '*Compression-Streams' stamp: 'Igor.Stasenko 13/Dec/2009, 7:33:00 pm (UTC)'!
decodeEmbeddedSourceZip

	"data is string with method's source code, compressed using zip compression"
	self decodeZip.! !

!CompiledMethodTrailer methodsFor: '*Compression-Streams' stamp: 'Igor.Stasenko 13/Dec/2009, 7:33:00 pm (UTC)'!
decodeTempsNamesZip

	"data is string with method's temporary names, compressed using zip compression"
	self decodeZip.! !

!CompiledMethodTrailer methodsFor: '*Compression-Streams' stamp: 'ul 22/Dec/2009, 11:10:00 pm (UTC)'!
decodeZip

	"data := <trailer> unzip utf8ToSqueak"
	| len bytes |
	len := self decodeLengthField.
	bytes := ByteArray new: len.
	1 to: len do: [ :i |
		bytes at: i put: (method at: method size - size + i) ].
	
	data := (ZipReadStream on: bytes) contents asString convertFromEncoding: 'utf8'! !

!CompiledMethodTrailer methodsFor: '*Compression-Streams' stamp: 'Igor.Stasenko 13/Dec/2009, 5:29:00 pm (UTC)'!
encodeEmbeddedSourceZip

	"data is string with method's source code, encode it using Zip compression method"
	self encodeUsingZip
! !

!CompiledMethodTrailer methodsFor: '*Compression-Streams' stamp: 'Igor.Stasenko 13/Dec/2009, 6:56:00 pm (UTC)'!
encodeTempsNamesZip

	"data is string with method's temporary names, encode it using zip compression"
	self encodeUsingZip
	
	"data is string with method's source code, encoded using qCompress method"


! !

!CompiledMethodTrailer methodsFor: '*Compression-Streams' stamp: 'Igor.Stasenko 21/Dec/2009, 12:32:00 am (UTC)'!
encodeUsingZip

	"data is string, encode it using gzip compression"
	| utf8str stream length encodedLength |

	self assert: (data isString).
	utf8str := data convertToEncoding: 'utf8'.
	
	stream := ((ZipWriteStream on: (ByteArray new: utf8str size))
		nextPutAll: utf8str asByteArray;
		close;
		encodedStream).
		
	length := stream position.
	encodedLength := self encodeLengthField: length.

	stream nextPutAll: encodedLength.
	"trailing byte"
	stream nextPut: (self kindAsByte + encodedLength size - 1).
	
	encodedData := stream contents
	! !

!CompiledMethodTrailer methodsFor: '*MethodMassage-raw data' stamp: 'eem 15/Mar/2013, 1:02:00 pm (UTC)'!
rawData
	^(ByteArray new: size)
		replaceFrom: 1
		to: size
		with: method
		startingAt: method size - size + 1! !


!CompiledMethodTrailer class methodsFor: 'as yet unclassified' stamp: 'Igor.Stasenko 14/Dec/2009, 1:08:00 pm (UTC)'!
empty
	"answer the empty trailer"
	^ self new! !

!CompiledMethodTrailer class methodsFor: 'as yet unclassified' stamp: 'ul 31/Dec/2009, 10:01:00 pm (UTC)'!
generateTrailerKindDecoders

	self class
		compile: (String streamContents: [ :stream |
			stream
				nextPutAll: 'trailerKindDecoders'; cr;
				cr;
				tab; nextPut: $^; print: (
					self trailerKinds collect: [ :each | 
						('decode', each) asSymbol ]) ])
		classified: 'generated'
		! !

!CompiledMethodTrailer class methodsFor: 'as yet unclassified' stamp: 'ul 21/Oct/2014, 3:33:00 pm (UTC)'!
sourcePointerInFile: fileIndex

	^self new
		sourcePointer: (SourceFiles
			sourcePointerFromFileIndex: fileIndex
			andPosition: (SourceFiles at: fileIndex) position);
		yourself
		! !

!CompiledMethodTrailer class methodsFor: 'as yet unclassified' stamp: 'ul 31/Dec/2009, 9:54:00 pm (UTC)'!
trailerKinds
	" see class comment for description. If you change this method, evaluate this:
	self generateTrailerKindDecoders"
	
	^#(
"000000" #NoTrailer
"000001" #ClearedTrailer
"000010" #TempsNamesQCompress
"000011" #TempsNamesZip
"000100" #SourceBySelector
"000101" #SourceByStringIdentifier
"000110" #EmbeddedSourceQCompress
"000111" #EmbeddedSourceZip
"001000" #VarLengthSourcePointer
"001001" #ExtendedKind
"001010" #Undefined
"001011" #Undefined
"001100" #Undefined
"001101" #Undefined
"001110" #Undefined
"001111" #Undefined
"010000" #Undefined
"010001" #Undefined
"010010" #Undefined
"010011" #Undefined
"010100" #Undefined
"010101" #Undefined
"010110" #Undefined
"010111" #Undefined
"011000" #Undefined
"011001" #Undefined
"011010" #Undefined
"011011" #Undefined
"011100" #Undefined
"011101" #Undefined
"011110" #Undefined
"011111" #Undefined
"100000" #Undefined
"100001" #Undefined
"100010" #Undefined
"100011" #Undefined
"100100" #Undefined
"100101" #Undefined
"100110" #Undefined
"100111" #Undefined
"101000" #Undefined
"101001" #Undefined
"101010" #Undefined
"101011" #Undefined
"101100" #Undefined
"101101" #Undefined
"101110" #Undefined
"101111" #Undefined
"110000" #Undefined
"110001" #Undefined
"110010" #Undefined
"110011" #Undefined
"110100" #Undefined
"110101" #Undefined
"110110" #Undefined
"110111" #Undefined
"111000" #Undefined
"111001" #Undefined
"111010" #Undefined
"111011" #Undefined
"111100" #Undefined
"111101" #Undefined
"111110" #Undefined
"111111" #SourcePointer
	)! !

!CompiledMethodTrailer class methodsFor: 'generated' stamp: 'ul 31/Dec/2009, 10:01:00 pm (UTC)'!
trailerKindDecoders

	^#(#decodeNoTrailer #decodeClearedTrailer #decodeTempsNamesQCompress #decodeTempsNamesZip #decodeSourceBySelector #decodeSourceByStringIdentifier #decodeEmbeddedSourceQCompress #decodeEmbeddedSourceZip #decodeVarLengthSourcePointer #decodeExtendedKind #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeUndefined #decodeSourcePointer)! !


!InstructionClient methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 3:07:03 pm (UTC)'!
pushFullClosure: aCompiledBlock numCopied: numCopied
	"Push Full Closure bytecode."! !

!InstructionClient methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 3:02:56 pm (UTC)'!
pushFullClosure: compiledBlockLiteralIndex numCopied: numCopied receiverOnStack: rcvrOnStack ignoreOuterContext: ignoreOuterContext
	"Creates and pushes a FullBlockClosure with variations."! !


!BlockStartLocator methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 3:05:32 pm (UTC)'!
pushFullClosure: aCompiledBlock numCopied: numCopied
	"Answer the block method"
	^aCompiledBlock! !


!ClosureExtractor methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 3:06:04 pm (UTC)'!
pushFullClosure: aCompiledBlock numCopied: numCopied
	"Create a BlockClosure corresponding to the closure bytecode
	 and execute the action block with it. The created BlockClosure is only a pseudo value,
	 it is not populated with meaningful context and argument information."
	self pushFullClosure: aCompiledBlock numCopied: numCopied receiverOnStack: false ignoreOuterContext: false! !

!ClosureExtractor methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 3:04:28 pm (UTC)'!
pushFullClosure: aCompiledBlock numCopied: numCopied receiverOnStack: rcvrOnStack ignoreOuterContext: ignoreOuterContext
	"Create a BlockClosure corresponding to the closure bytecode
	 and execute the action block with it. The created BlockClosure is only a pseudo value,
	 it is not populated with meaningful context and argument information."
	| block encoderClass endPC extractor subScanner |
	block := FullBlockClosure
				receiver: (rcvrOnStack ifTrue: [#onStackReceiver])
				outerContext: (ignoreOuterContext ifFalse: [currentContext])
				method: aCompiledBlock
				copiedValues: (Array new: numCopied).
	currentContext := block asContextWithSender: currentContext.
	action value: block.
	subScanner := aCompiledBlock scanner.
	extractor := self class withAction: action andScanner: subScanner.
	endPC := aCompiledBlock endPC.
	encoderClass := aCompiledBlock encoderClass.
	[subScanner pc <= endPC] whileTrue:
		[encoderClass interpretNextInstructionFor: extractor in: subScanner]! !


!InstructionPrinter methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 2:50:02 pm (UTC)'!
doPrintPC

	stream print: oldPC; space.! !

!InstructionPrinter methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 2:45:13 pm (UTC)'!
print: instruction withArguments: arguments

	^ self print: instruction withArguments: arguments comment: nil! !

!InstructionPrinter methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 3:16:40 pm (UTC)'!
print: instruction withArguments: arguments comment: commentOrNil
	"Append to the receiver a description of the bytecode, instruction." 

	stream tab: self indent.
	self shouldPrintPC ifTrue: [self doPrintPC].
	stream tab: (innerIndents at: oldPC).
	
	self shouldPrintBytes ifTrue:
		[self printBytes.
		stream space].
	
	stream nextPutAll: (instruction format: arguments).
		
	commentOrNil ifNotNil:
		[stream space.
		stream
			nextPut: $";
			nextPutAll: commentOrNil;
			nextPut: $"].
	
	stream newLine.
	
	oldPC := scanner pc.

	"(InstructionPrinter compiledMethodAt: #print:) symbolic."
	"(InstructionPrinter compiledMethodAt: #print:) symbolicText."! !

!InstructionPrinter methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 2:51:58 pm (UTC)'!
printBytes

	| code |
	stream nextPut: $<.
	oldPC to: scanner pc - 1 do: 
		[:i | 
		code := (method at: i) printStringBase: 16.
		stream nextPut: 
			(code size < 2
				ifTrue: [$0]
				ifFalse: [code at: 1]).
		stream nextPut: code last; space].
	stream skip: -1.
	stream nextPut: $>.! !

!InstructionPrinter methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 3:15:27 pm (UTC)'!
pushFullClosure: aCompiledBlock numCopied: numCopied
	| literalIndex |
	literalIndex := method literals identityIndexOf: aCompiledBlock.
	literalIndex = 0
		ifTrue:
			[self
				print: 'closureNumCopied: {1} numArgs: {2}'
				withArguments: {numCopied. aCompiledBlock numArgs}]
		ifFalse:
			[self
				print: 'pushFullClosure: (self literalAt: {1}) numCopied: {2}'
				withArguments: {literalIndex. numCopied}
				comment: 'numArgs: ' , aCompiledBlock numArgs printString].
	
	fullBlockRecursionSelector ifNotNil:
		[(self class on: aCompiledBlock)
			indent: self indent + 1;
			perform: fullBlockRecursionSelector with: stream]! !

!InstructionPrinter methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 3:02:33 pm (UTC)'!
pushFullClosure: compiledBlock numCopied: numCopied receiverOnStack: rcvrOnStack ignoreOuterContext: ignoreOuterContext
	self
		print: 'pushFullClosure: {1} numCopied: {2} receiverOnStack: {3} ignoreOuterContext: {4}'
		withArguments: {compiledBlock. numCopied. rcvrOnStack. ignoreOuterContext}.

	fullBlockRecursionSelector ifNotNil:
		[(self class on: compiledBlock)
			indent: indent + 1;
			perform: fullBlockRecursionSelector with: stream]! !

!InstructionPrinter methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 2:50:53 pm (UTC)'!
shouldPrintBytes

	^ true! !

!InstructionPrinter methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 2:47:51 pm (UTC)'!
shouldPrintPC

	^ self printPC! !


!RelativeInstructionPrinter methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 2:50:32 pm (UTC)'!
doPrintPC

	stream print: oldPC - method initialPC; space.! !

!RelativeInstructionPrinter methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 2:51:08 pm (UTC)'!
shouldPrintBytes

	^ self printCode! !

!RelativeInstructionPrinter methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 2:48:24 pm (UTC)'!
shouldPrintPC

	^ labelling! !


!MethodContext methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 8:35:25 pm (UTC)'!
pushFullClosure: aCompiledBlock numCopied: numCopied
	"Simulate the action of a 'closure copy' bytecode whose result is the
	 new FullBlockClosure for the supplied compiled block."
	| copiedValues |
	numCopied > 0
		ifTrue:
			[copiedValues := Array new: numCopied.
			 numCopied to: 1 by: -1 do:
				[:i|
				copiedValues at: i put: self pop]]
		ifFalse:
			[copiedValues := nil].
	self push: ((FullBlockClosure new: numCopied)
				receiver: receiver
				outerContext: self
				method: aCompiledBlock
				copiedValues: copiedValues)! !

!MethodContext methodsFor: 'as yet unclassified' stamp: 'HAW 5/Aug/2026, 8:41:19 pm (UTC)'!
setSender: s receiver: r closure: c startpc: startpc
	"Create the receiver's initial state."

	sender := s.
	receiver := r.
	closureOrNil := c.
	pc := startpc.
	stackp := 0! !


!Boolean methodsFor: 'bytecode generation' stamp: 'HAW 4/Aug/2026, 9:39:17 pm (UTC)'!
asBit

	self subclassResponsibility ! !


!False methodsFor: 'bytecode generation' stamp: 'HAW 4/Aug/2026, 9:39:28 pm (UTC)'!
asBit

	^0 ! !


!True methodsFor: 'bytecode generation' stamp: 'HAW 4/Aug/2026, 9:39:38 pm (UTC)'!
asBit

	^1 ! !


!EncoderForSistaV1 methodsFor: 'testing' stamp: 'HAW 3/Aug/2026, 8:22:00 pm (UTC)'!
supportsFullBlocks
	"Answer if the instruction set supports full closures (closure creation from
	 specfic methods instead of bytecodes embedded in an outer home method).

	N.B. While the Sista set *does* support full blocks we are not using them yet.
	So this implementation, unlike e.g. Squeak, answers false."

	^true! !


!BlockNode methodsFor: 'accessing' stamp: 'HAW 4/Aug/2026, 9:25:27 pm (UTC)'!
ensureClosureCreationNode: encoder
	closureCreationNode ifNil:
		[closureCreationNode := LiteralNode new
									key: #closureCreationNode
									code: (encoder supportsFullBlocks ifTrue: [LdLitType negated])].
	^closureCreationNode! !

!BlockNode methodsFor: 'code generation' stamp: 'HAW 4/Aug/2026, 9:28:09 pm (UTC)'!
sizeCodeForValue: encoder
	"Compute the size for the creation of the block and its code."
	copiedValues := self computeCopiedValues: encoder rootNode.
	self ensureClosureCreationNode: encoder.
	encoder supportsFullBlocks ifTrue:
		[^(copiedValues inject: 0 into: [:sum :node| sum + (node sizeCodeForValue: encoder)])
		 + (encoder
				sizePushFullClosure:
					(closureCreationNode
						key: (self createBlockLiteral: encoder);
						reserve: encoder;
						index)
				numCopied: copiedValues size)].
	"Remember size of body for emit time so we know the size of the jump around it."
	size := self sizeCodeForEvaluatedClosureValue: encoder.
	^(copiedValues inject: 0 into: [:sum :node| sum + (node sizeCodeForValue: encoder)])
	  + (encoder sizePushClosureCopyNumCopiedValues: copiedValues size numArgs: arguments size jumpSize: size)
	  + size! !

!BlockNode methodsFor: 'code generation (closures)' stamp: 'HAW 4/Aug/2026, 9:27:01 pm (UTC)'!
constructClosureCreationNode: encoder

	self flag: 'has no senders, remove?'.

	copiedValues := self computeCopiedValues: encoder rootNode.
	^self ensureClosureCreationNode: encoder! !

!BlockNode methodsFor: 'initialization' stamp: 'HAW 4/Aug/2026, 9:27:47 pm (UTC)'!
noteSourceRangeStart: start end: end encoder: encoder
	"Note two source ranges for this node.  One is for the debugger
	 and is of the last expression, the result of the block.  One is for
	 source analysis and is for the entire block."
	encoder
		noteSourceRange: (start to: end)
		forNode: (self ensureClosureCreationNode: encoder).
	startOfLastStatement
		ifNil:
			[encoder
				noteSourceRange: (start to: end)
				forNode: self]
		ifNotNil:
			[encoder
				noteSourceRange: (startOfLastStatement to: end - 1)
				forNode: self]! !


!MethodNode methodsFor: 'code generation' stamp: 'HAW 5/Aug/2026, 8:38:23 pm (UTC)'!
generate
	"The receiver is the root of a parse tree. Answer a CompiledMethod."

	^self generate: (encoder supportsFullBlocks 
		ifTrue: [ CompiledMethodTrailer sourcePointerInFile: 2]
		ifFalse: [ #(0 0 0 0) ])! !

!MethodNode methodsFor: 'code generation' stamp: 'HAW 4/Aug/2026, 10:13:12 pm (UTC)'!
generate: trailer using: aCompiledMethodClass
	"The receiver is the root of a parse tree. Answer an instance of aCompiledMethodClass.
	 The argument, trailer, is arbitrary but is typically the reference to the source code
	 that is stored with every CompiledMethod."

	| primErrNode blkSize nLits locals literals stack header method |
	self generate: trailer
		using: aCompiledMethodClass
		ifQuick:
			[:m |
			 encoder noteBlockExtent: (0 to: 2) hasLocals: arguments.
			 m	literalAt: 2 put: encoder associationForClass;
				properties: properties.
			 ^m].
	encoder supportsFullBlocks 
		ifTrue: [ method := encoder generateMethodOfClass: aCompiledMethodClass trailer: trailer from: self ]
		ifFalse: [
	primErrNode := self primitiveErrorVariableName ifNotNil:
						[encoder fixTemp: self primitiveErrorVariableName].
	self ensureClosureAnalysisDone.
	encoder rootNode: self. "this is for BlockNode>>sizeCodeForClosureValue:"
	blkSize := (block sizeCodeForEvaluatedValue: encoder)
				+ (primitive > 0
					ifTrue: [encoder sizeCallPrimitive: primitive]
					ifFalse: [0])
				+ (primErrNode
					ifNil: [0]
					ifNotNil:
						[primErrNode
							index: arguments size + temporaries size;
							sizeCodeForStore: encoder "The VM relies on storeIntoTemp: (129)"]).
	locals := arguments, temporaries, (primErrNode ifNil: [#()] ifNotNil: [{primErrNode}]).
	encoder noteBlockExtent: block blockExtent hasLocals: locals.
	header := encoder computeMethodHeaderForNumArgs: arguments size
					numTemps: locals size
					numLits: (nLits := (literals := encoder allLiterals) size)
					primitive: primitive.
	method := aCompiledMethodClass
					createMethod: blkSize
					trailer: trailer
					header: header.
	1 to: nLits do: [:lit | method literalAt: lit put: (literals at: lit)].
	encoder streamToMethod: method.
	stack := ParseStack new init.
	primitive > 0 ifTrue:
		[encoder genCallPrimitive: primitive.
		 primErrNode ifNotNil:
			[primErrNode emitCodeForStore: stack encoder: encoder]].
	stack position: method numTemps.
	[block emitCodeForEvaluatedValue: stack encoder: encoder]
		on: Error "If an attempt is made to write too much code the method will be asked"
		do: [:ex|  "to grow, and the grow attempt will fail in CompiledMethod class>>#new:"
			ex signalerContext sender method = (CompiledMethod class>>#new:)
				ifTrue: [^self error: 'Compiler code size discrepancy']
				ifFalse: [ex pass]].
	stack position ~= (method numTemps + 1) ifTrue:
		[^self error: 'Compiler stack discrepancy'].
	encoder methodStreamPosition ~= (method size - trailer size) ifTrue:
		[^self error: 'Compiler code size discrepancy'].
	method needsFrameSize: stack size - method numTemps.].

	method properties: properties.
	^method! !


!Behavior methodsFor: 'private' stamp: 'HAW 4/Aug/2026, 10:41:43 pm (UTC)'!
basicCompile: code notifying: requestor trailer: bytes ifFail: failBlock optimizeSpecialSends: doOptimizeSpecialSends
	"Compile code without logging the source in the changes file"

	| methodNode trailer |
	methodNode := self compilerClass new
				compile: code
				in: self
				notifying: requestor
				ifFail: failBlock
				optimizeSpecialSends: doOptimizeSpecialSends.
	methodNode encoder requestor: requestor.
	trailer := methodNode encoder supportsFullBlocks 
		ifTrue: [ self defaultMethodTrailerIfLogSource: bytes size = 4 ]
		ifFalse: [ bytes ].
	^ CompiledMethodWithNode generateMethodFromNode: methodNode trailer: trailer.! !


!CompiledMethod methodsFor: 'accessing' stamp: 'di 24/Oct/1999, 1:00:00 am (UTC)'!
frameSize
	"Answer the size of temporary frame needed to run the receiver."
	"NOTE:  Versions 2.7 and later use two sizes of contexts."

	(self header noMask: 16r20000)
		ifTrue: [^ SmallFrame]
		ifFalse: [^ LargeFrame]
! !

!CompiledMethod methodsFor: 'initialization' stamp: 'jmv 2/Mar/2011, 7:56:00 pm (UTC)'!
needsFrameSize: newFrameSize
	"Set the largeFrameBit to accomodate the newFrameSize"
	| largeFrameBit header |
	largeFrameBit := 16r20000.
	(self numTemps + newFrameSize) > LargeFrame ifTrue:
		[^ self error: 'Cannot compile -- stack including temps is too deep'].
	header := self objectAt: 1.
	(header bitAnd: largeFrameBit) ~= 0
		ifTrue: [header := header - largeFrameBit].
	self objectAt: 1 put: header
 			+ ( ((self numTemps + newFrameSize) > SmallFrame or: [ self primitive = 84 "perform:withArguments:"])
					ifTrue: [largeFrameBit]
					ifFalse: [0])! !


!CompiledMethod class methodsFor: 'class initialization' stamp: 'di 12/Jan/1999, 1:13:00 am (UTC)'!
fullFrameSize  "CompiledMethod fullFrameSize"
	^ LargeFrame! !

!CompiledMethod class methodsFor: 'class initialization' stamp: 'HAW 3/Aug/2026, 8:01:29 pm (UTC)'!
initialize    "CompiledMethod initialize"
	"Initialize class variables specifying the size of the temporary frame
	needed to run instances of me."

	! !

!CompiledMethod class methodsFor: 'instance creation' stamp: 'HAW 3/Aug/2026, 8:54:10 pm (UTC)'!
newBytes: numberOfBytes trailerBytes: trailer nArgs: nArgs nTemps: nTemps nStack: stackSize nLits: nLits primitive: primitiveIndex
	"Answer an instance of me. The header is specified by the message 
	 arguments. The remaining parts are not as yet determined."
	| method pc |
"15 | 63 | 32767"

	trailer class = CompiledMethodTrailer 
		ifTrue: [^super newBytes: numberOfBytes trailerBytes: trailer nArgs: nArgs nTemps: nTemps nStack: stackSize nLits: nLits primitive: primitiveIndex].

	nArgs > 15
		ifTrue: [^self error: 'Cannot compile -- too many arguments'].
	nTemps > 63
		ifTrue: [^self error: 'Cannot compile -- too many temporary variables'].	
	nLits > 32767
		ifTrue: [^self error: 'Cannot compile -- too many literals'].

	method := self
				createMethod: numberOfBytes
				trailer: trailer
				header:  (CompiledMethod headerFlagForEncoderClass: PreferredBytecodeSetEncoderClass)
						+ (nArgs bitShift: 24)
						+ (nTemps bitShift: 18)
						+ ((nTemps + stackSize) > SmallFrame ifTrue: [1 bitShift: 17] ifFalse: [0])
						+ nLits
						+ (primitiveIndex > 0 ifTrue: [1 bitShift: 16] ifFalse: [0]).
	primitiveIndex > 0 ifTrue: [
		pc := method initialPC.
		method
			at: pc + 0 put: method encoderClass callPrimitiveCode;
			at: pc + 1 put: (primitiveIndex bitAnd: 16rFF);
			at: pc + 2 put: (primitiveIndex bitShift: -8)].
	^method! !

!CompiledMethod class methodsFor: 'services' stamp: 'HAW 7/Aug/2026, 8:43:13 pm (UTC)'!
authorAndStamp: authorAndStamp partsDo: aBlock
	"Given a method time stamp string (see senders, see #authorAndStampAsSaved)
	evaluate a block on its parts: author initials[String] and timestamp[DateAndTime].
	Parts may be nil if not present.
	Support the various formats saved by Smalltalk-80, Squeak and Cuis over the years.
(Examples follow)
	CompiledMethod authorAndStamp: 'Squeak1.2 29/Jun/1997 10:40:55' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: ' 9/Jun/1997 00:00:00' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 5/20/2011 14:37' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 10/Jan/2014 22:53:00' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 17/Jun/2026, 11:02:25' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 17/Jun/2026, 11:02:25 am ' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 17/Jun/2026, 11:02:25 pm ' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 17/Jun/2026, 23:02:25' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 17/Jun/2026, 11:02:25 am (-03:00)' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 17/Jun/2026, 11:02:25Z' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 17/Jun/2026, 11:02:25 UTC' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 17/Jun/2026, 11:02:25 (UTC)' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 17/Jun/2026, 11:02:25UTC' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 17/Jun/2026, 11:02:25(UTC)' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 17/Jun/2026, 11:02:25 am UTC' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 17/Jun/2026, 11:02:25 am (UTC)' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 5/20/2011T14:37' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 5/20/2011X14:37' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 5/20/2011 14:37' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 5/20/2011T4:37' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 5/20/2011X4:37' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 5/20/2011 4:37' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
	CompiledMethod authorAndStamp: 'jmv 5-20-2011 4:37' partsDo: [ :initials :timestamp | {initials. timestamp} print ].
"
	| authorAndDateParts authorPart colonPosition authorDateSeparator timePart datePart utcOffsetPart utcOffset dateAndTime |
	authorAndStamp ifNil: [^aBlock value: nil value: nil].
	authorAndDateParts := authorAndStamp.

	"Look for a Time (perhaps with an UTC offset afterwards)"
	colonPosition := authorAndStamp indexOf: $:.
	colonPosition = 0 ifFalse: [ | dateEnd timeStart utcOffsetStart |
		timeStart := (authorAndStamp at: colonPosition-2) isDigit
			ifTrue: [colonPosition-2]
			ifFalse: [colonPosition-1].
		dateEnd := (authorAndStamp at: timeStart-2) isDigit
			ifTrue: [timeStart-2]
			ifFalse: [timeStart-3].
		"To support 'squeak 7/2/2022 at 10:04' for example"
		[ dateEnd > 0 and: [(authorAndStamp at: dateEnd) isDigit]] whileFalse: [ dateEnd := dateEnd - 1 ].
		timePart := authorAndStamp copyFrom: timeStart to: authorAndStamp size.
		authorAndDateParts := authorAndStamp copyFrom: 1 to: dateEnd.
		"Look for a final UTC offset"
		utcOffsetPart := nil.
		utcOffsetStart := timePart indexOf: $(.
		utcOffsetStart = 0
			ifFalse: [
				utcOffsetPart := timePart copyFrom: utcOffsetStart+1 to: timePart size-1.
				timePart := timePart copyFrom: 1 to: utcOffsetStart-1 ]
			ifTrue: [
				utcOffsetStart := timePart indexOf: $Z ifAbsent: [timePart indexOf: $U].
				utcOffsetStart = 0 ifFalse: [
					utcOffsetPart := timePart copyFrom: utcOffsetStart to: timePart size.
					timePart := timePart copyFrom: 1 to: utcOffsetStart-1 ]].
		utcOffset := utcOffsetPart ifNotNil: [
			(utcOffsetPart = 'UTC' or: [ utcOffsetPart = 'Z'])
				ifTrue: [Duration zero]
				ifFalse: [Duration fromString: utcOffsetPart ]]].

	"Look for a Date. Separate authorPart and datePart."
	authorDateSeparator := authorAndDateParts lastIndexOf: Character space.
	datePart := authorAndDateParts copyFrom: authorDateSeparator+1 to: authorAndDateParts size.
	((datePart occurrencesOf: $/) >=2 or: [ (datePart occurrencesOf: $-) >=2  ])
		ifTrue: [
			authorPart := authorDateSeparator > 0 ifTrue: [authorAndDateParts copyFrom: 1 to: authorDateSeparator] ifFalse: ['unknown']]
		ifFalse: [
			authorPart := authorAndDateParts.
			datePart := nil.].

	dateAndTime := datePart ifNotNil: [
		DateAndTime
			date: (Date fromString: datePart)
			time: (timePart ifNotNil: [Time fromString: timePart withBlanksTrimmed])
			offset: utcOffset ].
	^aBlock
		value: authorPart withBlanksTrimmed
		value: dateAndTime! !


!InstructionPrinter methodsFor: 'initialization' stamp: 'HAW 5/Aug/2026, 3:21:57 pm (UTC)'!
printInstructionsOn: aStream 
	"Append to the stream, aStream, a description of each bytecode in the
	 instruction stream."
	
	| end |
	stream := aStream.
	scanner := InstructionStream on: method.
	end := method endPC.
	oldPC := scanner pc.
	innerIndents := Array new: end withAll: 0.
	fullBlockRecursionSelector := #printInstructionsOn:.
	[scanner pc <= end] whileTrue:
		[scanner interpretNextInstructionFor: self]! !


!CompiledMethodInspector methodsFor: 'selecting' stamp: 'sqr 21/May/2020, 10:09:37 pm (UTC)'!
selectionMeta

	self selectionIndex = 0 ifTrue: [^ ''].
	self selectionIndex = 1 ifTrue: [^ object ].
	self selectionIndex = 2 ifTrue: [^ self safelyPrintWith: [object symbolic]].
	self selectionIndex = 3 ifTrue: [^ self safelyPrintWith: [object headerDescription]].
	^self selectionMetaUnknown! !

!methodRemoval: CompiledMethodTrailer class #m1 stamp: 'HAW 4/Aug/2026, 11:41:52 pm (UTC)'!
CompiledMethodTrailer class removeSelector: #m1!
!methodRemoval: CompiledMethod class #smallFrameSize stamp: 'HAW 3/Aug/2026, 8:06:32 pm (UTC)'!
CompiledMethod class removeSelector: #smallFrameSize!
!methodRemoval: CompiledMethod class #preferredBytecodeSetEncoderClass stamp: 'HAW 3/Aug/2026, 8:07:11 pm (UTC)'!
CompiledMethod class removeSelector: #preferredBytecodeSetEncoderClass!
!methodRemoval: CompiledMethod class #preferredBytecodeSetEncoderClass: stamp: 'HAW 3/Aug/2026, 8:08:54 pm (UTC)'!
CompiledMethod class removeSelector: #preferredBytecodeSetEncoderClass:!
!methodRemoval: CompiledBlock class #inspectorClass stamp: 'HAW 5/Aug/2026, 8:00:18 pm (UTC)'!
CompiledBlock class removeSelector: #inspectorClass!
!methodRemoval: BlockNode #closureCreationNode stamp: 'HAW 4/Aug/2026, 9:29:24 pm (UTC)'!
BlockNode removeSelector: #closureCreationNode!

!Object reorganize!
('accessing' addInstanceVarNamed:withValue: at: at:put: basicAt: basicAt:put: basicSize rawBasicAt: rawBasicAt:put: size yourself)
('literals' allLiteralsDo: allLiteralsDo:scanForSpecial: hasLiteral: hasLiteralSuchThat:)
('associating' ->)
('binding' bindingOf:)
('casing' caseOf: caseOf:otherwise:)
('class membership' class isKindOf: isMemberOf: respondsTo:)
('comparing' = ~= hash literalEqual:)
('converting' adaptToFloat:andSend: adaptToFraction:andSend: adaptToInteger:andSend: as: asString complexContents copyAs: mustBeBoolean mustBeBooleanIn: withoutListWrapper)
('copying' copy copyForClipboard copyFrom: copySameFrom: postCopy shallowCopy veryDeepCopy)
('error handling' assert: assert:description: caseError deny: doesNotUnderstand: error: handles: notYetImplemented notify: notify:at: primitiveFail primitiveFailed primitiveFailed: shouldBeImplemented shouldNotHappen shouldNotHappenBecause: shouldNotHappenBecauseErrorMessage shouldNotHappenErrorMessage shouldNotImplement subclassResponsibility)
('evaluating' value valueWithArguments: valueWithPossibleArgument:)
('dependency mechanism' addDependent: breakDependents changed: removeDependent:)
('events-accessing' actionForEvent: actionMap actionSequenceForEvent: actionsDo: hasActionForEvent: setActionSequence:forEvent: updateableActionMap)
('events-registering' when:evaluate: when:send:to: when:send:to:with: when:send:to:withArguments:)
('events-removing' releaseActionMap removeAction:forEvent: removeActionsForEvent: removeActionsSatisfying: removeActionsSatisfying:forEvent: removeActionsWithReceiver: removeActionsWithReceiver:forEvent: removeAllActions)
('events-triggering' triggerEvent: triggerEvent:with: triggerEvent:withArguments:)
('finalization' actAsExecutor finalizationRegistry finalize mourn retryWithGC:until: toFinalizeSend:to: toFinalizeSend:to:with:)
('inspecting' basicInspect copyToClipboard customizeExplorerContents explore hasContentsInExplorer inspect inspectWithLabel: inspectorClass)
('message handling' argumentName argumentNameSufix disableCode: executeMethod: perform: perform:with: perform:with:with: perform:with:with:with: perform:with:with:with:with: perform:withArguments: perform:withArguments:inSuperclass: perform:withPossiblyWrongSizedArguments: with:executeMethod: with:with:executeMethod: with:with:with:executeMethod: with:with:with:with:executeMethod: withArgs:executeMethod:)
('object serialization' comeFullyUpOnReload: convertToCurrentVersion:refStream: objectForDataStream: readDataFrom:size: releaseCachedState storeDataOn:)
('printing' displayStringOrText fullPrintString isLiteral longPrintOn: longPrintOn:limitedTo:indent: longPrintString longPrintStringLimitedTo: longPrintText longPrintTextLimitedTo: nominallyUnsent: print printAs:limitedTo: printOn: printString printStringLimitedTo: printText printTextLimitedTo: printWithClosureAnalysisOn: shortPrintString storeOn: storeString)
('system primitives' become: becomeForward: becomeForward:copyHash: className instVarAt: instVarAt:put: instVarAtPrim73: instVarAtPrim74:put: instVarNamed: instVarNamed:put: primitiveChangeClassTo: run:with:in: someObject)
('pinning' isPinned pin unpin)
('stepping' stepAt: wantsSteps)
('testing' is: isArray isBehavior isBlock isByteString isCharacter isClosure isCollection isCompiledCode isComplex isContext isFloat isFloatOrFloatComplex isFraction isInteger isInterval isNumber isObject isPoint isPseudoContext isString isSymbol isUnicodeString isVariableBinding name renameTo: shouldBePrintedAsLiteral shouldBePrintedAsLiteralVisiting:)
('translation support' inline: success: var:declareC:)
('user interface' browseClassHierarchy confirm: confirm:orCancel: inform: request:do: request:initialAnswer: request:initialAnswer:do: request:initialAnswer:do:orCancel: request:initialAnswer:orCancel: request:initialAnswer:verifying: request:initialAnswer:verifying:do: request:initialAnswer:verifying:do:orCancel: request:initialAnswer:verifying:orCancel:)
('user interface support' autoCompleterClassFor: editorClassFor: textStylerClassFor:)
('morphic' activeHand flash runningWorld)
('private' deprecatedMethod errorDescriptionForSubcriptBounds: errorImproperStore errorNonIntegerIndex errorNotIndexable errorSubscriptBounds: primitiveError:signalContext: setPinned: species storeAt:inTempFrame:)
('tracing' inboundPointers inboundPointersExcluding: outboundPointers outboundPointersDo:)
('profiler support' profilerFriendlyCall:)
('debugging-halt' clearHaltOnce halt halt: haltOnce haltOnceEnabled setHaltOnce toggleHaltOnce)
('updating' changed update:)
!

!classDefinition: #BytecodeEncoder category: #'Compiler-Kernel'!
Encoder subclass: #BytecodeEncoder
	instanceVariableNames: 'stream position rootNode blockExtentsToLocals blockMethod'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Compiler-Kernel'!
CompiledCode initialize!
!classDefinition: #CompiledMethod category: #'Kernel-Methods'!
CompiledCode variableByteSubclass: #CompiledMethod
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Kernel-Methods'!
CompiledMethod initialize!
FullBlockClosure initialize!
!classDefinition: #InstructionPrinter category: #'Kernel-Methods'!
InstructionClient subclass: #InstructionPrinter
	instanceVariableNames: 'method scanner stream oldPC innerIndents indent printPC indentSpanOfFollowingJump fullBlockRecursionSelector'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Kernel-Methods'!

!Boolean reorganize!
('logical operations' & | eqv: not xor:)
('controlling' and: and:and: and:and:and: and:and:and:and: ifFalse: ifFalse:ifTrue: ifTrue: ifTrue:ifFalse: or: or:or: or:or:or: or:or:or:or: orNot:)
('printing' isLiteral printAsLiteralOn: storeOn:)
('user interface support' asMenuItemTextPrefix)
('copying' shallowCopy)
('testing' is:)
('bytecode generation' asBit)
!


!False reorganize!
('logical operations' & | not xor:)
('controlling' and: and:and: and:and:and: and:and:and:and: ifFalse: ifFalse:ifTrue: ifTrue: ifTrue:ifFalse: or: or:or: or:or:or: or:or:or:or: orNot:)
('printing' printOn:)
('user interface support' asMenuItemTextPrefix)
('bytecode generation' asBit)
!


!True reorganize!
('logical operations' & | not xor:)
('controlling' and: and:and: and:and:and: and:and:and:and: ifFalse: ifFalse:ifTrue: ifTrue: ifTrue:ifFalse: or: or:or: or:or:or: or:or:or:or: orNot:)
('printing' printOn:)
('user interface support' asMenuItemTextPrefix)
('bytecode generation' asBit)
!

