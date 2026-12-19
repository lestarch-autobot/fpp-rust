import java.io.ByteArrayOutputStream;
import java.io.PrintStream;
import java.nio.charset.Charset;
import java.util.Locale;

/**
 * The character sets that the runtime starts with, for
 * `scripts/macos-streams.sh`: the system properties, the bytes that a
 * stream of the character set of the standard output writes for U+00E9,
 * U+3042 and U+FFFD, and the code units of each argument as the runtime
 * decoded it.
 */
public class StreamProbe {
    static String hex(byte[] bytes) {
        StringBuilder text = new StringBuilder();
        for (byte b : bytes) text.append(String.format("%02x", b & 0xFF));
        return text.toString();
    }

    public static void main(String[] arguments) throws Exception {
        StringBuilder line = new StringBuilder();
        for (String name : new String[] {"stdout.encoding", "stderr.encoding", "sun.jnu.encoding",
                "native.encoding", "file.encoding"})
            line.append(name).append('=').append(System.getProperty(name)).append(' ');
        line.append("default=").append(Locale.getDefault()).append(' ');
        Charset charset = System.out.charset();
        ByteArrayOutputStream bytes = new ByteArrayOutputStream();
        PrintStream stream = new PrintStream(bytes, true, charset);
        stream.print("\u00e9|\u3042|\ufffd");
        stream.flush();
        line.append("written=").append(hex(bytes.toByteArray()));
        // the character set of the stream, which the property may not name,
        // and characters that tell the character sets apart
        bytes.reset();
        stream.print("\u20ac|\u044f|\u4e2d|\ud55c|\u0131|\u03b1");
        stream.flush();
        line.append(" charset=").append(charset.name()).append(" sample=").append(hex(bytes.toByteArray()));
        for (String argument : arguments) {
            line.append(" argument=");
            for (char unit : argument.toCharArray()) line.append(String.format("%04x.", (int) unit));
        }
        System.out.println(line);
    }
}
