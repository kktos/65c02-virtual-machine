; The service table lives in STUBDATA, where it stays visible through language-card switches.
				.struct	ServiceEntry {
					Target			.word
					Flags			.byte
				}

MAP_RAM			.equ	%0000_0000
MAP_ROM			.equ	%1000_0000
MAP_LC1			.equ	%0100_0000
MAP_LC2			.equ	%1100_0000
RETURN_LC2		.equ	%0000_0010
				.macro	service selector, address, mapping
					.assert	.pc-DISPATCHTABLE == .size(ServiceEntry)*selector
					.res	ServiceEntry { Target: address, Flags: mapping }
				.end

				.assert	.size(ServiceEntry) == 3, "the dispatcher scales selectors by three"
DISPATCHTABLE:
				service	Service::HGR1, sys::HGR1, MAP_ROM
				service	Service::HGR2, sys::HGR2, MAP_ROM
				service	Service::HPOSN, sys::HPOSN, MAP_ROM
				service	Service::HPLOT0, sys::HPLOT0, MAP_ROM
				service	Service::HGLIN, sys::HGLIN, MAP_ROM
				service	Service::DRAW0, sys::DRAW0, MAP_ROM
				service	Service::XDRAW0, sys::XDRAW0, MAP_ROM
				service	Service::LOG, sys::LOG, MAP_ROM
				service	Service::SQR, sys::SQR, MAP_ROM
				service	Service::EXP, sys::EXP, MAP_ROM
				service	Service::RND, sys::RND, MAP_ROM
				service	Service::COS, sys::COS, MAP_ROM
				service	Service::SIN, sys::SIN, MAP_ROM
				service	Service::TAN, sys::TAN, MAP_ROM
				service	Service::ATN, sys::ATN, MAP_ROM
				service	Service::FOUT, sys::FOUT, MAP_ROM
				service	Service::ListFout, sys::FOUT, MAP_ROM | RETURN_LC2
				service	Service::List, lister::LISTSTMT, MAP_LC2
				service	Service::Workspace, resident::GETWORKSPACEADDR, MAP_RAM
				service	Service::RomGet, ROMGET, MAP_ROM

				.const	SERVICE_COUNT = .size(Service)

				.assert	.pc-DISPATCHTABLE == .size(ServiceEntry)*.size(Service)
				.assert	.pc-DISPATCHTABLE <= $100, "service offsets must fit in X"
