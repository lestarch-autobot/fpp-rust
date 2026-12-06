import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.Reader;
import java.nio.charset.StandardCharsets;

/**
 * Black-box probe of the readers of the Java runtime that Xerces puts on a
 * document: `InputStreamReader`, alone or in a `BufferedReader`.
 *
 * It only calls the public API. Each line of the standard input is a case:
 *
 *     charset plain|buffered hex-bytes chunks zero|real reads
 *
 * `chunks` and `reads` are comma-separated lengths, used in turn and then
 * again from the first: the most bytes that a read of the stream returns,
 * and the lengths of the reads of the reader. `zero` makes `available()` of
 * the stream answer 0, `real` the number of bytes left. For each case the
 * probe prints what it observes, in order:
 *
 *     S asked got        a read of the stream (got -1: the end)
 *     A                  a call of available()
 *     R asked got units  a read of the reader and the UTF-16 units in hex
 *     .                  the end of the case (after a read that returns -1)
 */
public class ReaderProbe {
    /** A stream over bytes that returns them in chunks and logs its calls. */
    static final class Chunked extends InputStream {
        final byte[] bytes;
        final int[] chunks;
        final boolean real;
        final StringBuilder log;
        int at = 0;
        int turn = 0;

        Chunked(byte[] bytes, int[] chunks, boolean real, StringBuilder log) {
            this.bytes = bytes;
            this.chunks = chunks;
            this.real = real;
            this.log = log;
        }

        @Override
        public int read() throws IOException {
            byte[] one = new byte[1];
            return read(one, 0, 1) < 0 ? -1 : one[0] & 0xFF;
        }

        @Override
        public int read(byte[] buffer, int offset, int length) {
            int got;
            if (at == bytes.length) {
                got = -1;
            } else {
                got = Math.min(length, Math.min(chunks[turn++ % chunks.length], bytes.length - at));
                System.arraycopy(bytes, at, buffer, offset, got);
                at += got;
            }
            log.append("S ").append(length).append(' ').append(got).append('\n');
            return got;
        }

        @Override
        public int available() {
            log.append("A\n");
            return real ? bytes.length - at : 0;
        }
    }

    static int[] lengths(String list) {
        String[] parts = list.split(",");
        int[] lengths = new int[parts.length];
        for (int i = 0; i < parts.length; i++) {
            lengths[i] = Integer.parseInt(parts[i]);
        }
        return lengths;
    }

    static byte[] bytes(String hex) {
        if (hex.equals("-")) {
            return new byte[0];
        }
        byte[] bytes = new byte[hex.length() / 2];
        for (int i = 0; i < bytes.length; i++) {
            bytes[i] = (byte) Integer.parseInt(hex.substring(2 * i, 2 * i + 2), 16);
        }
        return bytes;
    }

    public static void main(String[] args) throws IOException {
        BufferedReader cases = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.US_ASCII));
        StringBuilder log = new StringBuilder();
        for (String line = cases.readLine(); line != null; line = cases.readLine()) {
            String[] fields = line.trim().split(" ");
            if (fields.length != 6) {
                continue;
            }
            log.setLength(0);
            InputStream stream = new Chunked(bytes(fields[2]), lengths(fields[3]), fields[4].equals("real"), log);
            Reader reader = new InputStreamReader(stream, fields[0]);
            if (fields[1].equals("buffered")) {
                reader = new BufferedReader(reader);
            }
            int[] reads = lengths(fields[5]);
            char[] units = new char[65536];
            int ends = 0;
            for (int turn = 0; ends < 2; turn++) {
                int asked = reads[turn % reads.length];
                int got = reader.read(units, 0, asked);
                log.append("R ").append(asked).append(' ').append(got).append(' ');
                if (got > 16) {
                    int hash = 0;
                    for (int i = 0; i < got; i++) {
                        hash = hash * 31 + units[i];
                    }
                    log.append('#').append(String.format("%08X", hash));
                }
                for (int i = 0; i < got && got <= 16; i++) {
                    log.append(String.format("%04X", (int) units[i]));
                }
                log.append('\n');
                if (got < 0) {
                    ends++;
                }
            }
            log.append(".\n");
            System.out.print(log);
        }
        System.out.flush();
    }
}
