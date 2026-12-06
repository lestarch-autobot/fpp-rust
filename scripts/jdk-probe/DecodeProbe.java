import java.io.BufferedReader;
import java.io.ByteArrayInputStream;
import java.io.InputStreamReader;
import java.io.PrintStream;
import java.io.Reader;
import java.nio.charset.Charset;
import java.nio.charset.StandardCharsets;
import java.util.HexFormat;
import java.util.TreeSet;

/**
 * What the character sets of the runtime decode byte strings to.
 *
 * A case on the standard input is the name of a character set and the bytes
 * in hexadecimal. The answer is the case, then the UTF-16 code units that an
 * `InputStreamReader` of the character set reads from the bytes, in
 * hexadecimal. With the argument `list`, the answer is instead a line for
 * each character set of the runtime: its name, then its aliases.
 */
public class DecodeProbe {
    public static void main(String[] args) throws Exception {
        PrintStream out = new PrintStream(System.out, false, StandardCharsets.US_ASCII);
        if (args.length > 0 && args[0].equals("list")) {
            for (Charset charset : Charset.availableCharsets().values()) {
                out.println(charset.name() + " " + String.join(" ", new TreeSet<>(charset.aliases())));
            }
            out.flush();
            return;
        }
        BufferedReader cases = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.US_ASCII));
        char[] units = new char[256];
        String name = null;
        Charset charset = null;
        for (String line = cases.readLine(); line != null; line = cases.readLine()) {
            int space = line.indexOf(' ');
            if (!line.substring(0, space).equals(name)) {
                name = line.substring(0, space);
                charset = Charset.forName(name);
            }
            byte[] bytes = HexFormat.of().parseHex(line.substring(space + 1));
            Reader reader = new InputStreamReader(new ByteArrayInputStream(bytes), charset);
            StringBuilder answer = new StringBuilder(line).append(' ');
            for (int got = reader.read(units); got >= 0; got = reader.read(units)) {
                for (int at = 0; at < got; at++) answer.append(String.format("%04X", (int) units[at]));
            }
            out.println(answer);
        }
        out.flush();
    }
}
