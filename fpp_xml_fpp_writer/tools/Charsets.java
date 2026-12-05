// Generates src/xml/charsets.rs from the Java runtime of the reference: the
// single-byte character sets with their names and characters, and the names
// that Xerces maps to a character set that the runtime does not have.
// scripts/check-charsets.sh runs it and compares the result.
import java.lang.reflect.Field;
import java.nio.charset.Charset;
import java.util.Locale;
import java.util.Map;
import java.util.TreeMap;
import java.util.TreeSet;

public class Charsets {
  static String chars(Charset charset, int from, int to) {
    StringBuilder text = new StringBuilder();
    for (int b = from; b < to; b++) {
      String s = new String(new byte[] {(byte) b}, charset);
      if (s.length() != 1) return null;
      text.append(String.format("\\u{%04X}", (int) s.charAt(0)));
    }
    return text.toString();
  }

  static String list(Iterable<String> names) {
    StringBuilder text = new StringBuilder();
    for (String name : names) text.append('"').append(name).append("\", ");
    return text.toString();
  }

  public static void main(String[] args) throws Exception {
    Class<?> map = Class.forName("com.sun.org.apache.xerces.internal.util.EncodingMap");
    Field field = map.getDeclaredField("fIANA2JavaMap");
    field.setAccessible(true);
    @SuppressWarnings("unchecked")
    Map<String, String> xerces = new TreeMap<>((Map<String, String>) field.get(null));
    StringBuilder out = new StringBuilder();
    out.append("//! The single-byte character sets of the Java runtime.\n//!\n");
    out.append("//! Generated from the runtime of the reference by `tools/Charsets.java`\n");
    out.append("//! (`scripts/check-charsets.sh`); do not edit.\n\n");
    out.append("/// A character set: its names in upper case (the names of the encoding map\n");
    out.append("/// of Xerces, then the name and aliases of the Java runtime) and its\n");
    out.append("/// characters, U+FFFD for a byte that has no character.\n");
    out.append("#[derive(Debug, PartialEq, Eq)]\npub struct Charset {\n");
    out.append("    /// The names in upper case\n    pub names: &'static [&'static str],\n");
    out.append("    /// The 128 characters of the bytes 0x00 to 0x7F, unless they are those\n");
    out.append("    /// of US-ASCII\n    pub low: Option<&'static str>,\n");
    out.append("    /// The 128 characters of the bytes 0x80 to 0xFF\n    pub high: &'static str,\n}\n\n");
    out.append("/// The character sets, in the order of the names of the Java runtime.\n");
    out.append("pub const CHARSETS: &[Charset] = &[\n");
    for (Charset charset : Charset.availableCharsets().values()) {
      try {
        if (charset.newDecoder().maxCharsPerByte() != 1.0f
            || charset.newEncoder().maxBytesPerChar() != 1.0f) continue;
      } catch (Exception e) {
        continue;
      }
      String low = chars(charset, 0, 128), high = chars(charset, 128, 256);
      if (low == null || high == null) continue;
      StringBuilder ascii = new StringBuilder();
      for (int b = 0; b < 128; b++) ascii.append(String.format("\\u{%04X}", b));
      TreeSet<String> names = new TreeSet<>();
      names.add(charset.name().toUpperCase(Locale.ROOT));
      for (String alias : charset.aliases()) names.add(alias.toUpperCase(Locale.ROOT));
      // Xerces looks in its map before it asks the runtime
      names.removeAll(xerces.keySet());
      for (var entry : xerces.entrySet()) {
        if (Charset.isSupported(entry.getValue())
            && Charset.forName(entry.getValue()).equals(charset)) names.add(entry.getKey());
      }
      out.append("    // ").append(charset.name()).append("\n    Charset {\n");
      out.append("        names: &[").append(list(names)).append("],\n");
      out.append("        low: ");
      out.append(low.contentEquals(ascii) ? "None" : "Some(\"" + low + "\")").append(",\n");
      out.append("        high: \"").append(high).append("\",\n    },\n");
    }
    out.append("];\n\n");
    out.append("/// The names that Xerces maps to a character set that the Java runtime does\n");
    out.append("/// not have, each with the name of that set.\n");
    out.append("pub const MISSING: &[(&str, &str)] = &[\n");
    for (var entry : xerces.entrySet()) {
      if (!Charset.isSupported(entry.getValue())) {
        out.append("    (\"").append(entry.getKey()).append("\", \"");
        out.append(entry.getValue()).append("\"),\n");
      }
    }
    out.append("];\n\n");
    out.append("/// The names of the encoding map of Xerces, sorted: the only ones that a\n");
    out.append("/// document of XML 1.1 may declare.\n");
    out.append("pub const XERCES_NAMES: &[&str] = &[\n");
    for (String name : xerces.keySet()) out.append("    \"").append(name).append("\",\n");
    out.append("];\n");
    System.out.print(out);
  }
}
