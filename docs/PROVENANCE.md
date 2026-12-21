# Where the behaviour of the Java runtime comes from

fpp-from-xml reads a document as the reference does: with Xerces on a Java
runtime. Two kinds of source are involved, and they are kept apart:

- **Apache Xerces-J, in the copy that the JDK ships, is ported.** The JDK
  distributes Xerces 2.12.2 with changes by Oracle as the package
  `com.sun.org.apache.xerces.internal` of the module `java.xml`. Each file
  that was a source of the port carries the Apache License 2.0 header
  (some with an added Oracle copyright line), so the changes by Oracle in
  those files are under that licence too. The files are listed below.
- **No file under the GNU General Public License is ported, copied or
  translated**: not the rest of the Java runtime (OpenJDK: `java.*`,
  `sun.*`, `jdk.*`), and not the 13 files of
  `com.sun.org.apache.xerces.internal` and the files of `jdk.xml.internal`
  (`XMLLimitAnalyzer`, `XMLSecurityManager`, ...) that carry the GPL header
  with the Classpath exception.

This is an engineering precaution, not legal advice.

## The port of Xerces

Checked in `lib/src.zip` of Temurin 25.0.5.1+2 (the JDK of the reference
tools); paths are below `java.xml/com/sun/org/apache/xerces/internal/`.
"Apache + Oracle" is the Apache License 2.0 header with a line
`Copyright (c) ..., Oracle and/or its affiliates`; none of these files has
a GPL header.

| File of the JDK | Header | Ported to (`fpp_xml_fpp_writer/src/xml/`) |
| --- | --- | --- |
| `util/XMLChar.java`, `util/XML11Char.java` | Apache | `chars.rs`, `chars/names.rs` |
| `impl/XMLEntityManager.java` | Apache + Oracle | `entity.rs`, `readers.rs`, `stream.rs` |
| `impl/XMLEntityScanner.java` | Apache + Oracle | `entity.rs`, `entity/scan.rs`, `declaration.rs` |
| `impl/XML11EntityScanner.java` | Apache + Oracle | `entity.rs`, `entity_11.rs` |
| `impl/XMLVersionDetector.java` | Apache + Oracle | `entity.rs`, `declaration.rs` |
| `impl/XMLScanner.java` | Apache + Oracle | `declaration.rs`, `reader.rs`, `reader/content.rs` |
| `impl/XMLDocumentScannerImpl.java` (with `XMLDeclDriver`), `impl/XMLDocumentFragmentScannerImpl.java` | Apache + Oracle | `reader.rs`, `reader/content.rs`, `reader/tags.rs` |
| `impl/io/UTF8Reader.java`, `UTF16Reader.java`, `UCSReader.java`, `ASCIIReader.java` | Apache | `readers.rs` |
| `impl/msg/XMLMessages.properties` (the message texts, among them `JAXP00010001` to `JAXP00010007`; not in `src.zip`, read in openjdk/jdk25u) | Apache + Oracle | the messages in the files above |

The limits of the JDK on a document (depth of elements, attributes of an
element, length of a name, entity references) are checked where the files
above check them. Their values are the documented defaults of the module
`java.xml`; the classes of `jdk.xml.internal` that hold them in the JDK
are under the GPL and are not a source.

## The rule

Code that has to behave as the Java runtime is written from

- public specifications: the Unicode Standard, RFC 1922 (ISO-2022-CN),
  IS 13194 (ISCII), the mapping tables of the Unicode Consortium and of the
  vendors;
- the API documentation of Java (what a class promises, not how it does it);
- what a running Java runtime answers when a program calls its public API.

The programs that ask the runtime are in `scripts/jdk-probe` and
`fpp_xml_fpp_writer/tools`. They run in CI, on the runtime of the reference
tools, and compare the answers with those of the Rust code. Do not read the
sources of the runtime (`java.*`, `sun.*`, `jdk.*`, or any file with a GPL
header, from a JDK, a repository or a search result) to change these
modules; write a probe.

## What is where

| File (`fpp_xml_fpp_writer/`) | Behaves as | Written from | Compared with the runtime by |
| --- | --- | --- | --- |
| `src/xml/jvm_reader.rs` | `InputStreamReader`, `BufferedReader`: which reads of the stream they make, how many characters a read returns | API documentation (buffers of 8,192), observation | `scripts/check-jdk-probes.sh` (`ReaderProbe.java`): 700 recorded cases in the unit tests; 20,000 random cases and 155,262 enumerated ones in CI |
| `src/xml/decode.rs` (UTF-8, CESU-8, UTF-16, UTF-32 decoders) | the decoders of the runtime, malformed input included | the Unicode Standard (table 3-7), observation | the same; `scripts/charset-provenance.py` |
| `src/xml/iso2022cn.rs` | ISO-2022-CN, x-ISO-2022-CN-GB, x-ISO-2022-CN-CNS | RFC 1922, observation of escape sequences that the RFC does not define | the same (41,890 enumerated cases) |
| `src/xml/iscii91.rs` | x-ISCII91 | IS 13194:1991 (the Devanagari table and the rules for nukta, halant and the attribute byte), observation | the same (11,280 enumerated cases) |
| `src/xml/jis_auto_detect.rs` | x-JISAutoDetect: which of Shift_JIS, EUC-JP and ISO-2022-JP it decodes as, and when it decides | observation alone: what `CharsetDecoder.decode` and `InputStreamReader` give for byte strings, compared with what the three character sets give | the same (152,898 enumerated and random cases, and 60,000 other random ones for each run) |
| `src/xml/native_charset.rs`, `src/xml/native_deltas.txt` | the character set of the locale, as the runtime uses it for the arguments of the process, file names and the standard streams: the bytes of each character (`String.getBytes`, a file name that cannot be encoded) and what bytes decode to | the decoders of this table, inverted; `native_deltas.txt` is generated: the characters for which the runtime answers otherwise (`scripts/jdk-probe/NativeProbe.java`, through `String.getBytes`, `CharsetEncoder.canEncode` and `new String(bytes, charset)`) | `scripts/check-native-encodings.sh`: every character of Unicode under 46 character sets (200,192 rows) and 920,000 random byte strings, in CI |
| `src/collator.rs` | `Collator.getInstance(Locale.ROOT).compare` | API documentation of `Collator` and `CollationElementIterator`, observation | `CollateProbe.java`: 800,000 random pairs in CI; 3,000 recorded pairs in the unit tests |
| `src/collation.bin` | the collation elements that `CollationElementIterator` gives out for each character | generated by `tools/Collation.java` through that API | `scripts/check-charsets.sh` regenerates it |
| `src/xml/charsets.rs` | the single-byte character sets: name, aliases, the character of each byte | generated by `tools/Charsets.java` (`new String(bytes, charset)`) | `scripts/check-charsets.sh` regenerates it; `scripts/charset-provenance.py` |
| `src/xml/multibyte.bin`, `src/xml/multibyte.rs` | the multi-byte character sets: what each byte sequence decodes to, and how many bytes a malformed one takes | generated by `tools/Multibyte.java` (`CharsetDecoder.decode` on every prefix); the format and its reader are of this project | the same |

`tools/Charsets.java` and `tools/Multibyte.java` also read one private
field by reflection: the encoding map of Xerces (names of encodings), which
is under the Apache License.

## The tables

`charsets.rs`, `multibyte.bin` and `collation.bin` are tables of observed
answers: this byte sequence is that character. They are not a translation of
source code, and their layout is of this project. The mappings themselves
are facts that public tables state as well; `scripts/charset-provenance.py`
shows how far, for each of the 173 character sets of the runtime:

- 80 have a codec in the Python standard library, which is generated from
  the mapping tables of the Unicode Consortium and of the vendors (Python
  Software Foundation License). The runtime agrees with it except on the
  byte strings listed in `tests/charset-deltas.txt` (10,226 for the 80 sets,
  most of them in a few East Asian sets, where the runtime follows a newer
  or a vendor's version of the table).
- For the others (most are EBCDIC and other IBM code pages, whose tables IBM
  and ICU publish) the script has no public table to compare with, and the
  table here rests on observation alone.
- On every one of these byte strings (every byte and every two bytes of
  each character set, and the longer sequences of the public tables) the
  Rust code decodes what the runtime decodes.

A table that is built from a public mapping table and a list of deltas would
have the same content, byte for byte, because the content is fixed by what
the reference does. Program decision (an engineering precaution, not legal
advice): a mapping obtained by calling a public API is observed data, the
tables stay, and no character set is dropped.

## Elsewhere in the repository

| File | Origin | Licence | Status |
| --- | --- | --- | --- |
| `fpp_scala` | port of `MurmurHash3` and the immutable hashed collections of the Scala library | Apache-2.0 | attributed in `NOTICE` |
| `fpp_scala/src/hash.rs` (`string_hash`, `boolean_hash`, `big_int_hash` for an `Int` or `Long`) | `hashCode` as the API documentation of Java defines it | specification | no action |
| `fpp_scala/src/hash.rs` (`big_integer_hash`) | `BigInteger.hashCode`, which the API documentation does not define; rewritten without reading the old body from the answers of a running runtime (`scripts/scala-oracle/Hashes.java`: 1,852 integers hashed as `BigInteger` and the same as `scala.math.BigInt`, around every power of 2^32 up to 2^384, single digits, powers of ten, random ones of up to 1,280 bits) | observation | replaced; `fpp_scala/tests/hashes.{cases,expected}`, generated again from the runtime by the `node-ids` part of the Differential check |
| `fpp_layout_writer/src/java_files.rs` | was described as a step by step port of `java.nio.file.Files.createDirectories`; rewritten without reading the old body from the API documentation of `Paths.get` and `Files.createDirectories` and the answers of a running runtime to `scripts/jdk-probe/FilesProbe.java` (123 cases: joined paths, existing directories, files in the way, symbolic links, permissions, long names; exception text and what was created) | specification and observation | replaced; `fpp_layout_writer/tests/files-probe`, checked against the runtime by `scripts/check-jdk-probes.sh` |
| `fpp/src/native_encoding.rs`, `fpp/src/native_codesets.txt`, `fpp_core/src/native_path.rs` | which character set the runtime takes for a locale, and where it uses it: arguments, file names (`java.nio.file.Path` refuses a name that cannot be encoded, `java.io.File` writes `?`), standard output and error | observation alone: the reference tools and `NativeProbe.java` run in locales made with `localedef`; `native_codesets.txt` records the canonical name of the character set that the runtime reports for each codeset of the C library | written from observation; `scripts/differential-locales.py` (every tool in ISO-8859-1, EUC-JP and `C`), `scripts/check-native-encodings.sh` |
| `fpp_xml_fpp_writer/src/java.rs` | `String.split`, `String.trim`, `String.replaceAll` for the patterns of the reference, and the integers that `BigInt(String)` accepts | API documentation of `String`, `Pattern` and `BigInteger`, observation of the reference tool on edge cases (supplemental tests) | written from documented behaviour |
| `fpp_core/src/file.rs` (`normalize_path`) | `java.nio.file.Path.normalize` | API documentation of `Path.normalize`, observation (`..` at the root, `..` first in a relative path) | written from documented behaviour |
| `fpp_fpp_writer/src/locate_defs_writer.rs` (`relativize`) | `java.nio.file.Path.relativize` for two absolute, normalized paths | API documentation of `Path.relativize`, observation through `fpp-locate-defs -d` | written from documented behaviour |
| `fpp/src/tools/from_xml.rs` (`system_id`, `directory_listing`) | `java.io.File.toURI` (which characters are escaped, the `/` after a directory) and what the runtime reads from a directory given as a file | API documentation of `File.toURI` and RFC 2396, observation through the system identifier in the messages of the reference | written from documented behaviour |
| `fpp_layout_writer/src/layout.rs` (`delete_layout_directory`) | `java.io.File.listFiles`, `isFile`, `delete` as the reference calls them: failures are results, not exceptions; a link to a directory is deleted, not its target | API documentation of `java.io.File`, observation (supplemental tests of `fpp-to-layout`) | written from documented behaviour |
| `fpp_dict_writer/src/java_string_builder.rs` (`MAX_LATIN1_LENGTH`, `MAX_UTF16_LENGTH`, `OutOfMemoryError`) | the largest string that the runtime builds, and the message of its `OutOfMemoryError` | observation: the reference tool on dictionaries around the limits; the two numbers are also the documented limits of a Java array and of a string of two-byte characters. The names in the comments (`ArraysSupport.SOFT_MAX_ARRAY_LENGTH`, `StringUTF16.MAX_LENGTH`) only say where the runtime states them | written from observation |
| `fpp/src/output.rs` | the standard streams of the runtime: a write error (closed pipe, full device) is ignored, and the text is encoded in the character set of the locale | documented behaviour (`java.io.PrintStream` does not throw on a write error) and the reference tools in the locales of `scripts/differential-locales.py` | written from documented and observed behaviour; `scripts/differential-locales.py` |
| `fpp_analysis/src/semantics/value/numeric.rs` | the numeric conversions and shifts of the JVM as the reference evaluates constants: an integer wraps to its width, a floating-point value goes to an integer through the range of `Int` (NaN is 0), an integer beyond the range of a double is infinite | the Java Language Specification (5.1.2, 5.1.3, 15.19) and the results of the reference tools | written from the specification; the reference and supplemental tests of `fpp-check` |
| `fpp/src/scopt.rs` | scopt 4.1.0: option syntax, usage text, error messages | the documentation and observable output of scopt; written with its source at hand, message texts reproduced (Apache-2.0) | derived work, attributed in `NOTICE` (item 5) |
| `fpp_xml_fpp_writer/src/xml/node.rs` | the tree and `toString` of scala-xml | the API documentation and the serialization rules of scala-xml (Apache-2.0) | derived work, attributed in `NOTICE` (item 6) |
| `fpp_dict_writer/src/json.rs` (`Json`) | `io.circe.Json`: field order, `deepMerge`, `Printer.spaces2` | documented and observed behaviour of circe (Apache-2.0); no source translated | written from documented behaviour, named in `NOTICE` (item 7) |
| `fpp_analysis/src/semantics/java_double.rs` | `Double.toString` as its API documentation specifies it | specification | no action |
| `scripts/scala-oracle/*.java`, `scripts/scala-audit/*.java` | programs of this project that call the Scala library and the reference tools | Apache-2.0 | no action |
| `fpp_xml_fpp_writer/src/xml/{entity,entity_11,reader,readers,stream,chars,declaration}.rs`, `xml/entity/scan.rs`, `xml/chars/names.rs`, `xml/reader/{content,tags}.rs` | port of Apache Xerces-J in the copy of the JDK (table "The port of Xerces") | Apache-2.0 | attributed in `NOTICE` (item 4) |
