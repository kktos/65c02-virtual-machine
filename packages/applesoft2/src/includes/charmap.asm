/* Shared by every assembly unit: the high-bit encoding. Each unit sets `.option charmap coutChar` itself, as an option
   does not outlive the file that sets it (nor does a macro's text take the charmap of its caller). */
HIGHBIT			.equ	$80
PAGE_SIZE		.equ	$100

				.fn		coutChar(c) = c | HIGHBIT

/**
@parameter	char The char to encode
@returns		The char with the high bit reset
*/
				.fn		asciiChar(c) = c & (HIGHBIT-1)

				.fn		encodeAscii(text) = .map(text, asciiChar)
