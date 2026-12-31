/* The system's VM memory map region names in auxiliary language-card bank 2. */

				.segment	MAPNAMES
				.namespace	regions

				.if		VM_MEMORY_MAP
MAP_PREFIX:			.cstr	"Asoft2 "	; what every name below starts with: the VM deletes the regions by prefix
MAP_REGIONS:		.cstr	"Asoft2 Regions"
MAP_SHELL:			.cstr	"Asoft2 Shell"
MAP_KERNEL:			.cstr	"Asoft2 Kernel"
MAP_STUBHELPERS:	.cstr	"Asoft2 Stub Helpers"
MAP_STUB:			.cstr	"Asoft2 Stub"
MAP_STUBDATA:		.cstr	"Asoft2 Stub Data"
MAP_SHELLARGS:		.cstr	"Asoft2 Shell Arguments"
MAP_DIRBUF:			.cstr	"Asoft2 Directory and String Scratch Buf"
MAP_IOBUF:			.cstr	"Asoft2 ProDOS I/O Buf"
MAP_MONITOR:		.cstr	"Asoft2 Aux Monitor"
				.end
REGIONSEND:
				.assert	REGIONSEND <= .segment("MAPNAMES").start+PAGE_SIZE, "the region names exceed their page"
				.end	namespace
