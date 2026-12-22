				.macro	basicService selector, address, mapping
					.res	ServiceDescriptor { Id: selector, Target: address, Flags: mapping }
				.end

BASIC_SERVICES:
				basicService	Service::Workspace, GETWORKSPACEADDR, MAP_KEEP
				basicService	Service::RomGet, ROMGET, MAP_ROM
				basicService	Service::CallMain, CALLMAIN_SERVICE, MAP_KEEP
				basicService	Service::ListForEdit, LISTFOREDIT, MAP_KEEP
				basicService	Service::ProgramChanged, PROGRAMCHANGED, MAP_KEEP
BASIC_SERVICES_END:
				.assert	BASIC_SERVICES_END-BASIC_SERVICES == .size(ServiceDescriptor)*.size(Service)
