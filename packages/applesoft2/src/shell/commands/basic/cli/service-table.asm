				.macro	basicService selector, address, mapping
					.assert	.pc-BASIC_SERVICES == .size(ServiceDescriptor)*selector
					.res	ServiceDescriptor { Target: address, Flags: mapping }
				.end

BASIC_SERVICES:
				basicService	Service::HGR1, sys::HGR1, MAP_ROM
				basicService	Service::HGR2, sys::HGR2, MAP_ROM
				basicService	Service::HPOSN, sys::HPOSN, MAP_ROM
				basicService	Service::HPLOT0, sys::HPLOT0, MAP_ROM
				basicService	Service::HGLIN, sys::HGLIN, MAP_ROM
				basicService	Service::DRAW0, sys::DRAW0, MAP_ROM
				basicService	Service::XDRAW0, sys::XDRAW0, MAP_ROM
				basicService	Service::LOG, sys::LOG, MAP_ROM
				basicService	Service::SQR, sys::SQR, MAP_ROM
				basicService	Service::EXP, sys::EXP, MAP_ROM
				basicService	Service::RND, sys::RND, MAP_ROM
				basicService	Service::COS, sys::COS, MAP_ROM
				basicService	Service::SIN, sys::SIN, MAP_ROM
				basicService	Service::TAN, sys::TAN, MAP_ROM
				basicService	Service::ATN, sys::ATN, MAP_ROM
				basicService	Service::FOUT, sys::FOUT, MAP_ROM
				basicService	Service::ListFout, sys::FOUT, MAP_ROM | RETURN_LC2
				basicService	Service::List, lister::LISTSTMT, MAP_LC2
				basicService	Service::Workspace, GETWORKSPACEADDR, MAP_KEEP
				basicService	Service::RomGet, ROMGET, MAP_ROM
				basicService	Service::ListCout, sys::COUT, MAP_KEEP | RETURN_LC2
				basicService	Service::ListSyntax, runtime::E_SYNTAX, MAP_LC1 | RETURN_LC2
BASIC_SERVICES_END:
				.assert	BASIC_SERVICES_END-BASIC_SERVICES == .size(ServiceDescriptor)*.size(Service)
