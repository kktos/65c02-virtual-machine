; The CLI keeps this table visible through language-card switches.
				.macro	service selector, target, flags
					.assert	.pc-DISPATCHTABLE == SERVICE_SIZE*selector
					.dw		target
					.db		flags
				.end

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
				service	Service::Workspace, cli::GETWORKSPACEADDR, MAP_RAM
				.assert	.pc-DISPATCHTABLE == SERVICE_SIZE*Service::End
