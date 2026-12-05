// Generates src/xml/multibyte.bin from the Java runtime of the reference: the
// decoders of its multi-byte character sets, each as the states of the
// decoder with a trie over the bytes of a character for each state, and byte
// strings with what the runtime decodes them to, which the tests of
// multibyte.rs replay. scripts/check-charsets.sh runs it and compares the
// result.
//
// The tries are found by probing: a decoder that reports errors is given
// every prefix that the shorter prefixes left undecided. A sequence that
// produces no character (an escape sequence, a shift) leads to a state, which
// is probed in the same way. The result is then compared with the runtime on
// random input; a character set whose decoder does not agree with it (it
// looks ahead, delays output, or changes state where the probes do not see
// it) is left out and named on standard error.
//
// Format (integers little-endian): u16 number of sets; per set: u8 number of
// names, the names (u8 length, upper-case ASCII); u32 number of nodes, u16
// number of states of the decoder, the first the state at the start; per
// state: u32 the node of the first byte of a character; per node: u16 number of
// ranges; per range: u8 first byte, u8 last byte, u8 kind, u32 value:
//   0: the code point of the first byte less the base of the node, one more
//      for each next byte
//   1: malformed input of `value` bytes
//   2: unmappable input of `value` bytes
//   3: the node of the next byte, then i32 its base less the base of this
//      node for the first byte, i32 what each next byte adds to it
//   4: two code units, low half first
//   5: the place in the pool of the code unit of the first byte less the base
//      of the node, those of the next bytes after it
//   6: no character (an escape sequence, a shift): the state from here on
// then u16 number of samples; per sample: u16 number of bytes, the bytes, u16
// number of code units, the code units. After the sets: u32 number of code
// units of the pool, the code units. The base of the first node is 0.
import java.io.ByteArrayOutputStream;
import java.io.DataOutputStream;
import java.lang.reflect.Field;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.CharBuffer;
import java.nio.charset.Charset;
import java.nio.charset.CharsetDecoder;
import java.nio.charset.CoderResult;
import java.nio.charset.CodingErrorAction;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Random;
import java.util.TreeMap;
import java.util.TreeSet;

public class Multibyte {
  static final int CHARS = 0, MALFORMED = 1, UNMAPPABLE = 2, CHILD = 3, PAIR = 4, TABLE = 5, SWITCH = 6;
  static final int MAX_LENGTH = 4;

  /** The code units of the ranges of kind TABLE, of all sets. */
  static final StringBuilder POOL = new StringBuilder();
  static final Map<String, Integer> POOLED = new HashMap<>();

  /** The place in the pool of the code units `value[first..=last]`. */
  static int pool(int[] value, int first, int last) {
    StringBuilder units = new StringBuilder();
    for (int b = first; b <= last; b++) units.append((char) value[b]);
    return POOLED.computeIfAbsent(units.toString(), text -> {
      POOL.append(text);
      return POOL.length() - text.length();
    });
  }

  /**
   * One node: the ranges of bytes with their kind and value. Code points are
   * relative to the base of the node, which the range that leads to the node
   * gives, so that nodes that differ in their base only are one node.
   */
  static final class Node {
    final int count;
    final byte[] last = new byte[256];
    final byte[] kinds = new byte[256];
    final int[] values = new int[256];
    final int[] bases = new int[256];
    final int[] strides = new int[256];

    /** The ranges of the kinds, values and bases of children of the 256 bytes. */
    Node(int[] kind, int[] value, int[] base) {
      int count = 0;
      for (int first = 0; first < 256; count++) {
        int end = first;
        boolean run = true;
        if (kind[first] == CHARS && value[first] < 0x10000) {
          while (end < 255 && kind[end + 1] == CHARS && value[end + 1] < 0x10000) {
            end++;
            run &= value[end] == value[end - 1] + 1;
          }
        } else if (kind[first] == CHARS) {
          while (end < 255 && kind[end + 1] == CHARS && value[end + 1] == value[end] + 1) end++;
        } else if (kind[first] == CHILD) {
          int stride = first < 255 ? base[first + 1] - base[first] : 0;
          while (end < 255 && kind[end + 1] == CHILD && value[end + 1] == value[first]
              && base[end + 1] == base[end] + stride) end++;
          strides[count] = end == first ? 0 : stride;
          bases[count] = base[first];
        } else if (kind[first] != PAIR && kind[first] != SWITCH) {
          while (end < 255 && kind[end + 1] == kind[first] && value[end + 1] == value[first]) end++;
        }
        last[count] = (byte) end;
        kinds[count] = (byte) (run ? kind[first] : TABLE);
        values[count] = run ? value[first] : pool(value, first, end);
        first = end + 1;
      }
      this.count = count;
    }

    String key() {
      return Arrays.toString(last) + Arrays.toString(kinds) + Arrays.toString(values)
          + Arrays.toString(bases) + Arrays.toString(strides);
    }

    int range(int b) {
      int range = 0;
      while ((last[range] & 0xFF) < b) range++;
      return range;
    }

    int first(int range) {
      return range == 0 ? 0 : (last[range - 1] & 0xFF) + 1;
    }

    int kind(int b) {
      int kind = kinds[range(b)];
      return kind == TABLE ? CHARS : kind;
    }

    /** The value of a byte: a code point less the base of the node, or as the kind says. */
    int value(int b) {
      int range = range(b);
      if (kinds[range] == TABLE) return POOL.charAt(values[range] + b - first(range));
      return values[range] + (kinds[range] == CHARS ? b - first(range) : 0);
    }

    /** The base of the node of the next byte, less the base of this node. */
    int base(int b) {
      int range = range(b);
      return bases[range] + strides[range] * (b - first(range));
    }
  }

  static final class Unsuitable extends Exception {
    Unsuitable(String why) {
      super(why);
    }
  }

  final Charset charset;
  final List<Node> nodes = new ArrayList<>();
  final Map<String, Integer> known = new HashMap<>();
  /** The states of the decoder: bytes that put a new decoder in the state. */
  final List<byte[]> states = new ArrayList<>();
  /** The state of each fingerprint. */
  final Map<String, Integer> fingerprints = new HashMap<>();
  /** The node of the first byte of a character, in each state. */
  final List<Integer> roots = new ArrayList<>();
  /** The base of the node that `build` returned last. */
  int built;

  Multibyte(Charset charset) throws Unsuitable {
    this.charset = charset;
    state(new byte[0]);
    for (int state = 0; state < states.size(); state++) roots.add(build(state, new byte[0]));
  }

  /** What the decoder in a state makes of `input`: the result, the bytes read, the output. */
  record Probe(CoderResult result, int read, String out) {}

  Probe probe(byte[] state, byte[] input) {
    CharsetDecoder decoder = charset.newDecoder()
        .onMalformedInput(CodingErrorAction.REPORT)
        .onUnmappableCharacter(CodingErrorAction.REPORT);
    ByteBuffer before = ByteBuffer.wrap(state);
    CoderResult result = decoder.decode(before, CharBuffer.allocate(2 * state.length + 8), false);
    if (result.isError() || before.hasRemaining()) throw new IllegalStateException();
    ByteBuffer in = ByteBuffer.wrap(input);
    CharBuffer out = CharBuffer.allocate(8);
    result = decoder.decode(in, out, false);
    return new Probe(result, in.position(), out.flip().toString());
  }

  /** Leads of the sequences that tell the states apart: none, shifts and single shifts. */
  static final byte[][] LEADS = {{}, {0x0E}, {0x0F}, {0x1B, 0x4E}, {0x1B, 0x4F}};

  /**
   * The state that a new decoder is in after `bytes`. Two states are the same
   * if the decoder makes the same of every byte and of some longer sequences
   * in both; `agrees` finds out if that told too few apart.
   */
  int state(byte[] bytes) throws Unsuitable {
    StringBuilder print = new StringBuilder();
    for (int b = 0; b < 256; b++) print.append(probe(bytes, new byte[] {(byte) b}));
    for (byte[] lead : LEADS) {
      for (int b = 0x21; b < 0xFF; b++) {
        for (int second : new int[] {b, 0x21 + (b * 7) % 94, 0xA1 + (b * 11) % 94}) {
          byte[] input = Arrays.copyOf(lead, lead.length + 2);
          input[lead.length] = (byte) b;
          input[lead.length + 1] = (byte) second;
          print.append(probe(bytes, input));
        }
      }
    }
    Integer known = fingerprints.putIfAbsent(print.toString(), states.size());
    if (known != null) return known;
    if (states.size() == 64) throw new Unsuitable("too many states");
    states.add(bytes);
    return states.size() - 1;
  }

  static byte[] concat(byte[] a, byte[] b) {
    byte[] both = Arrays.copyOf(a, a.length + b.length);
    System.arraycopy(b, 0, both, a.length, b.length);
    return both;
  }

  /** Probe, in a state, the prefixes that extend `prefix`; return the index of their node. */
  int build(int state, byte[] prefix) throws Unsuitable {
    if (prefix.length == MAX_LENGTH) throw new Unsuitable("a character of more than 4 bytes");
    int[] kind = new int[256], value = new int[256], base = new int[256];
    byte[] input = Arrays.copyOf(prefix, prefix.length + 1);
    for (int b = 0; b < 256; b++) {
      input[prefix.length] = (byte) b;
      Probe probe = probe(states.get(state), input);
      CoderResult result = probe.result();
      String out = probe.out();
      if (result.isError()) {
        if (probe.read() != 0 || out.length() != 0) throw new Unsuitable("an error after output");
        kind[b] = result.isMalformed() ? MALFORMED : UNMAPPABLE;
        value[b] = result.length();
      } else if (probe.read() == 0 && out.length() == 0) {
        kind[b] = CHILD;
        value[b] = build(state, input);
        base[b] = built;
      } else if (probe.read() != input.length || out.length() > 2) {
        throw new Unsuitable("a step that is not one character");
      } else if (out.length() == 0) {
        // an escape sequence or a shift
        kind[b] = SWITCH;
        value[b] = state(concat(states.get(state), input));
      } else if (out.length() == 2 && !Character.isHighSurrogate(out.charAt(0))) {
        kind[b] = PAIR;
        value[b] = out.charAt(0) | out.charAt(1) << 16;
      } else {
        if (prefix.length == 0 && state(concat(states.get(state), input)) != state) {
          throw new Unsuitable("a character that changes the state");
        }
        kind[b] = CHARS;
        value[b] = out.codePointAt(0);
      }
    }
    // the base of the node: its least code point; the root has none
    built = Integer.MAX_VALUE;
    for (int b = 0; b < 256 && prefix.length > 0; b++) {
      if (kind[b] == CHARS) built = Math.min(built, value[b]);
      if (kind[b] == CHILD) built = Math.min(built, base[b]);
    }
    if (built == Integer.MAX_VALUE) built = 0;
    for (int b = 0; b < 256; b++) {
      if (kind[b] == CHARS) value[b] -= built;
      if (kind[b] == CHILD) base[b] -= built;
    }
    Node node = new Node(kind, value, base);
    // the same node as an earlier one: the prefixes share it
    Integer same = known.putIfAbsent(node.key(), nodes.size());
    if (same != null) return same;
    nodes.add(node);
    return nodes.size() - 1;
  }

  /** What a reader that replaces errors makes of `input`, by the tries. */
  String decode(byte[] input) {
    StringBuilder text = new StringBuilder();
    int at = 0, state = 0;
    while (at < input.length) {
      int node = roots.get(state), next = at, base = 0;
      while (true) {
        if (next == input.length) {
          // the runtime reports the rest as one malformed sequence
          text.append('\uFFFD');
          at = input.length;
          break;
        }
        int b = input[next++] & 0xFF;
        int kind = nodes.get(node).kind(b), value = nodes.get(node).value(b);
        if (kind == CHILD) {
          base += nodes.get(node).base(b);
          node = value;
          continue;
        }
        if (kind == CHARS) {
          text.appendCodePoint(base + value);
          at = next;
        } else if (kind == PAIR) {
          text.append((char) (value & 0xFFFF)).append((char) (value >>> 16));
          at = next;
        } else if (kind == SWITCH) {
          state = value;
          at = next;
        } else {
          text.append('\uFFFD');
          at += value;
        }
        break;
      }
    }
    return text.toString();
  }

  /** Random input: sequences that the tries know, from any state, and any bytes. */
  byte[] sample(Random random, int length) {
    ByteArrayOutputStream bytes = new ByteArrayOutputStream();
    while (bytes.size() < length) {
      if (random.nextInt(4) == 0) {
        bytes.write(random.nextInt(256));
        continue;
      }
      int node = roots.get(random.nextInt(roots.size()));
      while (true) {
        // a byte of any range half of the time: a range may be one byte
        Node ranges = nodes.get(node);
        int range = random.nextInt(ranges.count);
        int first = ranges.first(range), last = ranges.last[range] & 0xFF;
        int b = random.nextBoolean() ? first + random.nextInt(last - first + 1)
            : random.nextInt(256);
        bytes.write(b);
        if (ranges.kind(b) != CHILD) break;
        node = ranges.value(b);
      }
    }
    return bytes.toByteArray();
  }

  /** Whether the runtime decodes random input as the trie does. */
  boolean agrees(Random random) {
    // a decoder with states has more to get wrong
    int rounds = states.size() > 1 ? 300000 : 20000;
    for (int round = 0; round < rounds; round++) {
      byte[] input = sample(random, 1 + random.nextInt(40));
      if (!new String(input, charset).equals(decode(input))) return false;
    }
    return true;
  }

  void write(DataOutputStream out, TreeSet<String> names, Random random) throws Exception {
    out.writeByte(names.size());
    for (String name : names) {
      out.writeByte(name.length());
      out.write(name.getBytes(StandardCharsets.US_ASCII));
    }
    out.writeInt(Integer.reverseBytes(nodes.size()));
    out.writeShort(Short.reverseBytes((short) roots.size()));
    for (int root : roots) out.writeInt(Integer.reverseBytes(root));
    for (Node node : nodes) {
      out.writeShort(Short.reverseBytes((short) node.count));
      for (int range = 0; range < node.count; range++) {
        out.writeByte(node.first(range));
        out.writeByte(node.last[range]);
        out.writeByte(node.kinds[range]);
        out.writeInt(Integer.reverseBytes(node.values[range]));
        if (node.kinds[range] == CHILD) {
          out.writeInt(Integer.reverseBytes(node.bases[range]));
          out.writeInt(Integer.reverseBytes(node.strides[range]));
        }
      }
    }
    int samples = 32;
    out.writeShort(Short.reverseBytes((short) samples));
    for (int i = 0; i < samples; i++) {
      byte[] input = sample(random, 1 + random.nextInt(60));
      String text = new String(input, charset);
      out.writeShort(Short.reverseBytes((short) input.length));
      out.write(input);
      out.writeShort(Short.reverseBytes((short) text.length()));
      for (char c : text.toCharArray()) out.writeShort(Short.reverseBytes((short) c));
    }
  }

  public static void main(String[] args) throws Exception {
    Class<?> map = Class.forName("com.sun.org.apache.xerces.internal.util.EncodingMap");
    Field field = map.getDeclaredField("fIANA2JavaMap");
    field.setAccessible(true);
    @SuppressWarnings("unchecked")
    Map<String, String> xerces = new TreeMap<>((Map<String, String>) field.get(null));
    ByteArrayOutputStream sets = new ByteArrayOutputStream();
    DataOutputStream out = new DataOutputStream(sets);
    int count = 0;
    for (Charset charset : Charset.availableCharsets().values()) {
      CharsetDecoder decoder;
      try {
        decoder = charset.newDecoder();
      } catch (Exception e) {
        continue;
      }
      boolean singleByte = false;
      try {
        singleByte = decoder.maxCharsPerByte() == 1.0f
            && charset.newEncoder().maxBytesPerChar() == 1.0f;
      } catch (Exception e) {
        // a character set that cannot encode is not one of the single-byte table
      }
      String name = charset.name();
      // these have readers of their own (xml/readers.rs, xml/java_io.rs)
      if (singleByte || name.toUpperCase(Locale.ROOT).contains("UTF-")
          || name.equals("CESU-8")) continue;
      Random random = new Random(name.hashCode());
      Multibyte trie;
      try {
        trie = new Multibyte(charset);
        if (!trie.agrees(random)) throw new Unsuitable("random input is not decoded as the tries say");
      } catch (Unsuitable e) {
        System.err.println(name + ": " + e.getMessage());
        continue;
      }
      TreeSet<String> names = new TreeSet<>();
      names.add(name.toUpperCase(Locale.ROOT));
      for (String alias : charset.aliases()) names.add(alias.toUpperCase(Locale.ROOT));
      // Xerces looks in its map before it asks the runtime
      names.removeAll(xerces.keySet());
      for (var entry : xerces.entrySet()) {
        if (Charset.isSupported(entry.getValue())
            && Charset.forName(entry.getValue()).equals(charset)) names.add(entry.getKey());
      }
      trie.write(out, names, random);
      count++;
    }
    System.out.write(new byte[] {(byte) count, (byte) (count >> 8)});
    System.out.write(sets.toByteArray());
    ByteBuffer pool = ByteBuffer.allocate(4 + 2 * POOL.length()).order(ByteOrder.LITTLE_ENDIAN);
    pool.putInt(POOL.length());
    for (int i = 0; i < POOL.length(); i++) pool.putChar(POOL.charAt(i));
    System.out.write(pool.array());
    System.out.flush();
  }
}
