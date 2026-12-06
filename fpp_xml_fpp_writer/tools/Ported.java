import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.InputStreamReader;
import java.io.Reader;
import java.lang.reflect.Field;
import java.nio.ByteBuffer;
import java.nio.charset.Charset;
import java.nio.charset.CharsetDecoder;
import java.nio.charset.CodingErrorAction;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Random;
import java.util.TreeMap;
import java.util.TreeSet;

/**
 * Writes to the standard output what a decoder of this Java runtime has that
 * its port in `src/xml` needs: the names, the table and samples for the
 * tests of the port. The argument says which:
 *
 *   iscii91     `src/xml/iscii91.bin`: x-ISCII91, whose table is
 *               `directMapTable` of `sun.nio.cs.ext.ISCII91`
 *   iso2022cn   `src/xml/iso2022cn.bin`: ISO-2022-CN, x-ISO-2022-CN-CNS and
 *               x-ISO-2022-CN-GB, which have one decoder; its table is four
 *               tables of 94 x 94 characters, for the bytes 0x21 to 0x7E
 *               twice: GB 2312, then the planes 1 to 3 of CNS 11643, U+FFFD
 *               where there is no character
 *
 * The format, all integers little-endian:
 *
 *   u8            the number of names; each is u8, bytes: a name in upper
 *                 case (those of the encoding map of Xerces for the
 *                 character sets, then the names and the aliases of the
 *                 runtime that the map leaves)
 *   u32, u16...   the table
 *   u16           the number of samples; each is
 *     u16, bytes    a byte string
 *     u16, u16...   the code units that an `InputStreamReader` reads from it
 *                   (it does not flush the decoder)
 *
 * Run by `scripts/check-charsets.sh`.
 */
public class Ported {
    static final int SAMPLES = 2000;
    static final ByteArrayOutputStream out = new ByteArrayOutputStream();

    public static void main(String[] args) throws Exception {
        if (args[0].equals("iscii91")) {
            iscii91();
        } else {
            iso2022cn();
        }
        System.out.write(out.toByteArray());
        System.out.flush();
    }

    static void iscii91() throws Exception {
        Charset charset = Charset.forName("x-ISCII91");
        Field field = charset.getClass().getDeclaredField("directMapTable");
        field.setAccessible(true);
        char[] table = (char[]) field.get(null);
        if (table.length != 255) throw new IllegalStateException("a table of " + table.length);
        names(List.of(charset));
        u32(table.length);
        for (char c : table) u16(c);
        u16(SAMPLES);
        Random random = new Random(91);
        for (int i = 0; i < SAMPLES; i++) {
            byte[] sample = new byte[1 + random.nextInt(12)];
            for (int j = 0; j < sample.length; j++) {
                // mostly the bytes of the Indic letters and signs
                sample[j] = (byte) (random.nextInt(4) == 0 ? random.nextInt(256) : 0xA0 + random.nextInt(0x60));
            }
            sample(sample, read(sample, charset));
        }
    }

    static final byte ESC = 0x1B, SO = 0x0E, SI = 0x0F, SS2 = 0x4E, SS3 = 0x4F;
    /** What comes before the two bytes of a character of each table. */
    static final byte[][] PREFIXES = {
        {SO}, {ESC, '$', ')', 'G', SO}, {ESC, SS2}, {ESC, SS3},
    };

    static void iso2022cn() throws Exception {
        List<Charset> charsets = new ArrayList<>();
        for (String name : new String[] {"ISO-2022-CN", "x-ISO-2022-CN-CNS", "x-ISO-2022-CN-GB"}) {
            charsets.add(Charset.forName(name));
        }
        Charset charset = charsets.get(0);
        names(charsets);
        u32(PREFIXES.length * 94 * 94);
        for (byte[] prefix : PREFIXES) {
            byte[] input = java.util.Arrays.copyOf(prefix, prefix.length + 2);
            for (int first = 0; first < 0x80; first++) {
                // after a shift these are not the first byte of a character
                if (prefix[prefix.length - 1] == SO && (first == ESC || first == SO || first == SI)) continue;
                for (int second = 0; second < 0x80; second++) {
                    input[prefix.length] = (byte) first;
                    input[prefix.length + 1] = (byte) second;
                    char c = character(charset, input);
                    if (first >= 0x21 && first <= 0x7E && second >= 0x21 && second <= 0x7E) {
                        u16(c);
                    } else if (c != 0xFFFD) {
                        throw new IllegalStateException("a character outside the tables");
                    }
                }
            }
        }
        u16(SAMPLES);
        Random random = new Random(2022);
        byte[][] pieces = {
            {ESC, '$', ')', 'A'}, {ESC, '$', ')', 'G'}, {ESC, '$', '*', 'H'}, {ESC, '$', '+', 'I'},
            {ESC, '$', 'A'}, {ESC, SS2}, {ESC, SS3}, {SO}, {SI}, {ESC}, {ESC, '$'}, {ESC, '$', ')'},
        };
        for (int i = 0; i < SAMPLES; i++) {
            ByteArrayOutputStream bytes = new ByteArrayOutputStream();
            for (int j = random.nextInt(8); j >= 0; j--) {
                switch (random.nextInt(5)) {
                    case 0 -> bytes.write(random.nextInt(256));
                    case 1 -> bytes.writeBytes(pieces[random.nextInt(pieces.length)]);
                    default -> {
                        bytes.write(0x21 + random.nextInt(0x5E));
                        bytes.write(0x21 + random.nextInt(0x5E));
                    }
                }
            }
            byte[] sample = bytes.toByteArray();
            String decoded = read(sample, charset);
            for (Charset other : charsets) {
                if (!read(sample, other).equals(decoded)) {
                    throw new IllegalStateException(other + " has another decoder");
                }
            }
            sample(sample, decoded);
        }
    }

    /** The one character of `input`, U+FFFD if it has none. */
    static char character(Charset charset, byte[] input) throws Exception {
        CharsetDecoder decoder = charset.newDecoder()
            .onMalformedInput(CodingErrorAction.REPORT)
            .onUnmappableCharacter(CodingErrorAction.REPORT);
        try {
            String decoded = decoder.decode(ByteBuffer.wrap(input)).toString();
            if (decoded.length() != 1) throw new IllegalStateException("not one character");
            return decoded.charAt(0);
        } catch (java.nio.charset.UnmappableCharacterException e) {
            return 0xFFFD;
        }
    }

    /** The names of the character sets, as Xerces finds them. */
    static void names(List<Charset> charsets) throws Exception {
        Class<?> map = Class.forName("com.sun.org.apache.xerces.internal.util.EncodingMap");
        Field iana = map.getDeclaredField("fIANA2JavaMap");
        iana.setAccessible(true);
        @SuppressWarnings("unchecked")
        Map<String, String> xerces = new TreeMap<>((Map<String, String>) iana.get(null));
        TreeSet<String> names = new TreeSet<>();
        for (Charset charset : charsets) {
            names.add(charset.name().toUpperCase(Locale.ROOT));
            for (String alias : charset.aliases()) names.add(alias.toUpperCase(Locale.ROOT));
        }
        // Xerces looks in its map before it asks the runtime
        names.removeAll(xerces.keySet());
        for (var entry : xerces.entrySet()) {
            if (Charset.isSupported(entry.getValue())
                && charsets.contains(Charset.forName(entry.getValue()))) names.add(entry.getKey());
        }
        out.write(names.size());
        for (String name : names) {
            out.write(name.length());
            out.write(name.getBytes("US-ASCII"));
        }
    }

    static String read(byte[] sample, Charset charset) throws Exception {
        StringBuilder decoded = new StringBuilder();
        Reader reader = new InputStreamReader(new ByteArrayInputStream(sample), charset);
        for (int c = reader.read(); c >= 0; c = reader.read()) decoded.append((char) c);
        return decoded.toString();
    }

    static void sample(byte[] sample, String decoded) throws Exception {
        u16(sample.length);
        out.write(sample);
        u16(decoded.length());
        for (int j = 0; j < decoded.length(); j++) u16(decoded.charAt(j));
    }

    static void u16(int value) {
        out.write(value & 0xFF);
        out.write(value >> 8 & 0xFF);
    }

    static void u32(int value) {
        u16(value & 0xFFFF);
        u16(value >>> 16);
    }
}
