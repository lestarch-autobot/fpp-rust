import java.io.BufferedReader;
import java.io.ByteArrayOutputStream;
import java.io.InputStreamReader;
import java.io.PrintStream;
import java.nio.CharBuffer;
import java.nio.charset.Charset;
import java.nio.charset.CharsetEncoder;
import java.nio.charset.StandardCharsets;

/**
 * What the Java runtime does with a character set where it stands for the
 * locale. For each line `charset first last` of the standard input (code
 * points in hexadecimal): a hash over the lines `code-point name stream` of
 * the characters of the range, where `name` is the bytes of the character as
 * an encoder that reports errors writes them (a file name; `-` if it cannot)
 * and `stream` the bytes that a PrintStream of the character set writes. For
 * each line `charset hex-bytes`: the code units of `new String(bytes,
 * charset)`, which is how the runtime decodes an argument of the process.
 * `?` for a character set that the runtime does not have.
 */
public class NativeProbe {
    static String hex(byte[] bytes, int length) {
        StringBuilder text = new StringBuilder();
        for (int at = 0; at < length; at++) text.append(String.format("%02X", bytes[at] & 0xFF));
        return text.toString();
    }

    public static void main(String[] arguments) throws Exception {
        BufferedReader input = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.US_ASCII));
        for (String line; (line = input.readLine()) != null; ) {
            String[] fields = line.split(" ");
            if (!Charset.isSupported(fields[0])) {
                System.out.println(line + " ?");
                continue;
            }
            Charset charset = Charset.forName(fields[0]);
            if (fields.length == 2) {
                byte[] bytes = new byte[fields[1].length() / 2];
                for (int at = 0; at < bytes.length; at++)
                    bytes[at] = (byte) Integer.parseInt(fields[1].substring(2 * at, 2 * at + 2), 16);
                StringBuilder units = new StringBuilder();
                for (char unit : new String(bytes, charset).toCharArray()) units.append(String.format("%04X", (int) unit));
                System.out.println(line + " " + units);
                continue;
            }
            int hash = 0;
            ByteArrayOutputStream sink = new ByteArrayOutputStream();
            PrintStream stream = new PrintStream(sink, true, charset);
            for (int point = Integer.parseInt(fields[1], 16); point <= Integer.parseInt(fields[2], 16); point++) {
                if (point >= 0xD800 && point <= 0xDFFF) continue;
                String text = new String(Character.toChars(point));
                String name;
                try {
                    CharsetEncoder encoder = charset.newEncoder();
                    java.nio.ByteBuffer bytes = encoder.encode(CharBuffer.wrap(text));
                    name = hex(bytes.array(), bytes.limit());
                } catch (java.nio.charset.CharacterCodingException e) {
                    name = "-";
                }
                sink.reset();
                stream.print(text);
                stream.flush();
                String row = String.format("%X %s %s", point, name, hex(sink.toByteArray(), sink.size()));
                if (System.getenv("FPP_PROBE_ROWS") != null) System.out.println(row);
                for (int at = 0; at < row.length(); at++) hash = hash * 31 + row.charAt(at);
            }
            System.out.println(line + " " + String.format("%08X", hash));
        }
    }
}
