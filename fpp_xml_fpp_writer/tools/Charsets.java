// Generates the rows of src/xml/charsets.rs from the Java runtime: one line
// per single-byte character set that extends US-ASCII, with its names and
// the characters of the bytes 0x80 to 0xFF.
//
//   java --add-opens java.xml/com.sun.org.apache.xerces.internal.util=ALL-UNNAMED \
//     tools/Charsets.java
import java.nio.charset.*; import java.util.*; import java.lang.reflect.*;
public class Charsets { public static void main(String[] a) throws Exception {
  Class<?> c = Class.forName("com.sun.org.apache.xerces.internal.util.EncodingMap");
  Field f = c.getDeclaredField("fIANA2JavaMap"); f.setAccessible(true);
  @SuppressWarnings("unchecked") Map<String,String> m = (Map<String,String>) f.get(null);
  for (Charset cs : Charset.availableCharsets().values()) {
    try { if (cs.newDecoder().maxCharsPerByte() != 1.0f || cs.newEncoder().maxBytesPerChar() != 1.0f) continue; } catch (Exception x) { continue; }
    StringBuilder sb = new StringBuilder(); boolean ok = true;
    for (int b = 0; b < 256 && ok; b++) { String s = new String(new byte[]{(byte) b}, cs);
      if (s.length() != 1 || (b < 128 && s.charAt(0) != b)) ok = false;
      else if (b >= 128) sb.append(String.format("\\u{%04X}", (int) s.charAt(0))); }
    if (!ok) continue;
    TreeSet<String> names = new TreeSet<>(); names.add(cs.name().toUpperCase(Locale.ROOT));
    for (String n : cs.aliases()) names.add(n.toUpperCase(Locale.ROOT));
    for (var e : m.entrySet()) { try { if (Charset.forName(e.getValue()).equals(cs)) names.add(e.getKey()); } catch (Exception x) {} }
    System.out.println(cs.name() + "\t" + String.join(" ", names) + "\t" + sb);
  } } }
