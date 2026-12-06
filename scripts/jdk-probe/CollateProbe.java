import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.text.Collator;
import java.util.Locale;

/**
 * How the collator of the root locale orders pairs of strings.
 *
 * A case on the standard input is two strings separated by a space, each the
 * code points of the string in hexadecimal separated by commas, or `-` for
 * the empty string. The answer is the case, then `<`, `=` or `>`.
 */
public class CollateProbe {
    public static void main(String[] args) throws Exception {
        Collator collator = Collator.getInstance(Locale.ROOT);
        BufferedReader cases = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.US_ASCII));
        StringBuilder answers = new StringBuilder();
        for (String line = cases.readLine(); line != null; line = cases.readLine()) {
            String[] pair = line.split(" ");
            int order = Integer.signum(collator.compare(text(pair[0]), text(pair[1])));
            answers.append(line).append(' ').append("<=>".charAt(order + 1)).append('\n');
        }
        System.out.print(answers);
    }

    static String text(String points) {
        StringBuilder text = new StringBuilder();
        if (!points.equals("-")) {
            for (String point : points.split(",")) text.appendCodePoint(Integer.parseInt(point, 16));
        }
        return text.toString();
    }
}
