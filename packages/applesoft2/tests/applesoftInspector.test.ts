import { describe, expect, it } from "vitest";
import { compileApplesoft } from "../tools/applesoft-compiler.ts";
import { inspectApplesoft2 } from "../tools/applesoft-inspector.ts";
import { tokenizeApplesoft } from "../tools/applesoft-tokenizer.ts";

function fastForm(source: string) {
	const program = tokenizeApplesoft(source);
	return compileApplesoft(program.bytes, program.address, 0x4000).bytes;
}

describe("Applesoft2 Markdown inspector", () => {
	it("reports declarations, binary operands and typed DATA at their file offsets and addresses", () => {
		const bytes = fastForm('10 A%=256:A$="a|`b"\n20 DATA "x:y",,42:PRINT 1.5,A%\n30 END');
		const markdown = inspectApplesoft2(bytes);

		expect(markdown).toContain("Load address ` $4000 `");
		expect(markdown).toContain("| ` $0000 ` | ` $4000 ` | ` A2 08 ` | Magic / version");
		expect(markdown).toContain("` 01 41 00 00 ` | INT | ` A% `, slot 0");
		expect(markdown).toContain("` EE 00 01 ` | 16-bit integer | 256");
		expect(markdown).toContain('String literal | 4 bytes, `` "a\\|`b" ``');
		expect(markdown).toContain('DATA item | ` "x:y" `');
		expect(markdown).toContain("` EB 2A ` | DATA item | 42");
		expect(markdown).toContain("` F0 81 40 00 00 00 ` | Applesoft real | 1.5");
		expect(markdown).toContain("### Line 30");
	});

	it("shows the radix of hex operands", () => {
		const markdown = inspectApplesoft2(fastForm("10 PRINT $a;$C030;49200"));
		expect(markdown).toContain("` ED 0A ` | 8-bit integer | ` $A `");
		expect(markdown).toContain("` EF 30 C0 ` | 16-bit integer | ` $C030 `");
		expect(markdown).toContain("` EE 30 C0 ` | 16-bit integer | 49200");
	});

	it("follows linked lines and reads branch operands that contain zero bytes", () => {
		const bytes = fastForm('10 RUN:PRINT ""\n20 ON I GOTO 10,256,999\n256 IF I THEN 20\n300 RUN 256');
		const markdown = inspectApplesoft2(bytes, 0x4000);

		expect(markdown).toContain("4 lines · 0 DATA statements");
		expect(markdown).toContain("` F1 00 ` | String literal");
		expect(markdown).toContain("Line 10 → ` $40");
		expect(markdown.match(/Line 256 →/g)).toHaveLength(2);
		expect(markdown).toContain("Line 999 → ` $0000 ` (unresolved)");
		expect(markdown).toContain("Line 20 → ` $40");
	});

	it("shows DEFINT as one fast-form keyword", () => {
		const markdown = inspectApplesoft2(fastForm("10 DEFINT A-C: A=1"));
		expect(markdown).toContain("` B4 ` | Keyword | ` DEFINT `");
		expect(markdown).toContain("INT slot 0 (` A% `)");
	});

	it("shows a REM's text as one comment, not as tokens", () => {
		const markdown = inspectApplesoft2(fastForm('10 A=1: REM X: PRINT "Y"'));
		expect(markdown).toContain("| Keyword | ` REM ` |");
		expect(markdown).toContain('| Comment text | ` " X: PRINT \\"Y\\"" ` |');
		expect(markdown).not.toContain("PRINT ` |");
		expect(markdown).not.toContain("Comment line");
		expect(inspectApplesoft2(fastForm("10 REM X"))).toContain("| Comment line (the runtime skips it) | ` $00 ` |");
	});

	it("handles an empty program and rejects malformed files", () => {
		const bytes = fastForm("");
		expect(inspectApplesoft2(bytes)).toContain("No program lines.");
		expect(() => inspectApplesoft2(bytes, 0x5000)).toThrow("program end does not match");
		expect(() => inspectApplesoft2(bytes.subarray(0, -1))).toThrow("invalid section addresses");
		const old = fastForm("10 END");
		for (const version of [5, 6, 7]) {
			old[1] = version;
			expect(() => inspectApplesoft2(old)).toThrow("expected Applesoft2 fast-form magic/version A2 08");
		}
		const broken = fastForm("10 END");
		broken[broken.length - 1] = 1;
		expect(() => inspectApplesoft2(broken)).toThrow("missing terminator on line 10");
	});
});
