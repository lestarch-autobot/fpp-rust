import java.io.ByteArrayOutputStream;
import java.text.CollationElementIterator;
import java.text.Collator;
import java.text.RuleBasedCollator;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Random;

/**
 * Writes `src/collation.bin` to the standard output: the collation elements
 * of the collator of the root locale of this Java runtime
 * (`Collator.getInstance(Locale.ROOT)`, whose rules are those of English
 * too), for `src/collator.rs`. All integers are little-endian.
 *
 *   u32     the number of characters that the rules name; each is
 *     u16       the character
 *     u8, u32...  its collation elements
 *   u16     the number of contractions: two characters of the rules that
 *           together have other elements than one after the other; each is
 *     u16, u16    the characters
 *     u8, u32...  their collation elements
 *   u16     the number of samples; each is
 *     u16, u16...   a string in UTF-16
 *     u16, u16...   another
 *     u8            how the collator compares them: 0 less, 1 equal, 2 greater
 *
 * A code point that the rules do not name has the elements 0x7FFF0000 and
 * then its UTF-16 code units, each shifted left by 16. A code point of the
 * planes 4, 8, 12 and 16 has the elements of the character of its low 16
 * bits, if the rules name that (the lookup of the runtime). The generator
 * fails unless that holds for every code point, and unless the elements of
 * random strings are those of their contractions and code points one after
 * the other (a contraction is looked for before a character; the rules have
 * none of three characters).
 *
 * Run by `scripts/check-charsets.sh`.
 */
public class Collation {
    static final int UNMAPPED = 0x7FFF0000;
    static final int SAMPLES = 3000;
    static final ByteArrayOutputStream out = new ByteArrayOutputStream();
    static final RuleBasedCollator collator = (RuleBasedCollator) Collator.getInstance(Locale.ROOT);

    public static void main(String[] args) throws Exception {
        if (!collator.getRules().equals(((RuleBasedCollator) Collator.getInstance(Locale.ENGLISH)).getRules())
            || collator.getStrength() != Collator.TERTIARY
            || collator.getDecomposition() != Collator.NO_DECOMPOSITION) {
            throw new IllegalStateException("another collator than the port expects");
        }
        List<int[]> named = new ArrayList<>();
        int[][] ofUnit = new int[0x10000][];
        for (int c = 0; c < 0x10000; c++) {
            int[] elements = elements(String.valueOf((char) c));
            ofUnit[c] = elements;
            if (elements.length != 2 || elements[0] != UNMAPPED || elements[1] != c << 16) {
                named.add(new int[] {c});
            }
        }
        u32(named.size());
        for (int[] name : named) {
            u16(name[0]);
            out.write(ofUnit[name[0]].length);
            for (int element : ofUnit[name[0]]) u32(element);
        }
        boolean[] isNamed = new boolean[0x10000];
        for (int[] name : named) isNamed[name[0]] = true;
        for (int point = 0x10000; point < 0x110000; point++) {
            if (!java.util.Arrays.equals(elements(Character.toString(point)), expected(point, ofUnit, isNamed))) {
                throw new IllegalStateException("the code point " + Integer.toHexString(point));
            }
        }
        String rules = collator.getRules();
        int[] inRules = rules.chars().distinct().sorted().toArray();
        java.util.Map<Integer, int[]> contractions = new java.util.TreeMap<>();
        for (int first : inRules) {
            for (int second : inRules) {
                int[] together = elements("" + (char) first + (char) second);
                int[] apart = java.util.stream.IntStream.concat(
                    java.util.Arrays.stream(ofUnit[first]), java.util.Arrays.stream(ofUnit[second])).toArray();
                if (!java.util.Arrays.equals(together, apart)) {
                    contractions.put(first << 16 | second, together);
                    pool.appendCodePoint(first).appendCodePoint(second);
                }
            }
        }
        u16(contractions.size());
        for (var contraction : contractions.entrySet()) {
            u16(contraction.getKey() >>> 16);
            u16(contraction.getKey() & 0xFFFF);
            out.write(contraction.getValue().length);
            for (int element : contraction.getValue()) u32(element);
        }
        Random random = new Random(1);
        for (int i = 0; i < 2_000_000; i++) {
            String text = text(random);
            List<Integer> expected = new ArrayList<>();
            int[] points = text.codePoints().toArray();
            for (int j = 0; j < points.length; j++) {
                int[] together = j + 1 < points.length && points[j] < 0x10000 && points[j + 1] < 0x10000
                    ? contractions.get(points[j] << 16 | points[j + 1]) : null;
                if (together != null) j++;
                for (int element : together != null ? together : expected(points[j], ofUnit, isNamed)) {
                    expected.add(element);
                }
            }
            if (!java.util.Arrays.equals(elements(text), expected.stream().mapToInt(Integer::intValue).toArray())) {
                throw new IllegalStateException("context: "
                    + java.util.Arrays.toString(text.codePoints().mapToObj(Integer::toHexString).toArray()));
            }
        }
        u16(SAMPLES);
        for (int i = 0; i < SAMPLES; i++) {
            String first = text(random);
            // often the same string but for one character
            String second = random.nextBoolean() ? text(random) : vary(first, random);
            string(first);
            string(second);
            out.write(Integer.signum(collator.compare(first, second)) + 1);
        }
        System.out.write(out.toByteArray());
        System.out.flush();
    }

    /** The elements of a code point by the rule of the port. */
    static int[] expected(int point, int[][] ofUnit, boolean[] isNamed) {
        int low = point & 0xFFFF;
        if (point < 0x10000 || (point >> 16) % 4 == 0 && isNamed[low]) return ofUnit[low];
        char[] units = Character.toChars(point);
        return new int[] {UNMAPPED, units[0] << 16, units[1] << 16};
    }

    /** Characters that the samples often have: these, and those of the contractions. */
    static final StringBuilder pool = new StringBuilder(alphabet());

    static String alphabet() {
        return
        "aAbBeEéÉèsSßzZæÆœþÞ 	_-,;:!?<>='\"01289\u00ad\u0301\u0300\u0308\u2010\u4e00\u3042\u00a0\u0000";
    }

    static int character(Random random) {
        return switch (random.nextInt(12)) {
            case 0 -> random.nextInt(0x10000);
            case 1 -> 0x10000 + random.nextInt(0x100000);
            case 3 -> 0x40000 * (1 + random.nextInt(4)) + pool.charAt(random.nextInt(pool.length()));
            case 2 -> random.nextInt(0x250);
            default -> pool.charAt(random.nextInt(pool.length()));
        };
    }

    static String text(Random random) {
        StringBuilder text = new StringBuilder();
        for (int j = random.nextInt(7); j > 0; j--) text.appendCodePoint(character(random));
        return text.toString();
    }

    static String vary(String text, Random random) {
        int[] points = text.codePoints().toArray();
        if (points.length == 0) return text;
        int place = random.nextInt(points.length);
        StringBuilder varied = new StringBuilder();
        for (int j = 0; j < points.length; j++) {
            if (j != place || random.nextBoolean()) varied.appendCodePoint(points[j]);
            if (j == place) varied.appendCodePoint(character(random));
        }
        return varied.toString();
    }

    static int[] elements(String text) {
        CollationElementIterator iterator = collator.getCollationElementIterator(text);
        List<Integer> elements = new ArrayList<>();
        for (int order = iterator.next(); order != CollationElementIterator.NULLORDER; order = iterator.next()) {
            elements.add(order);
        }
        return elements.stream().mapToInt(Integer::intValue).toArray();
    }

    static void string(String text) {
        u16(text.length());
        for (int j = 0; j < text.length(); j++) u16(text.charAt(j));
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
