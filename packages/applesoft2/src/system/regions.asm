/* The VM memory map's region names, in aux language card bank 2 (the MAPNAMES segment): the system file puts them there,
   BASIC's relocator names its own regions from them, and the stub reads them back when it deletes the regions on quit.
   They are not in the lister's image so that the shell can run, and quit, before BASIC ever has. */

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
MAP_RUNTIME:		.cstr	"Asoft2 Runtime (LC Bank 1)"
MAP_LISTER:			.cstr	"Asoft2 Lister (LC Bank 2)"
MAP_MONITOR:		.cstr	"Asoft2 Aux Monitor"
				.end
REGIONSEND:
				.assert	REGIONSEND <= MAPNAMES_ORG+PAGE_SIZE, "the region names exceed their page"
				.end	namespace
