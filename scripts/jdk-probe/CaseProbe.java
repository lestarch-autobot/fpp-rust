import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.Locale;

/**
 * The upper and lower case of strings in the locale of a language.
 *
 * A case on the standard input is the language (`root` for the root
 * locale), `upper` or `lower`, and the code points of the string in
 * hexadecimal separated by commas, or `-` for the empty string. The answer
 * is the case, then the code points of the result.
 */
public class CaseProbe {
    public static void main(String[] args) throws Exception {
        BufferedReader cases = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.US_ASCII));
        StringBuilder answers = new StringBuilder();
        for (String line = cases.readLine(); line != null; line = cases.readLine()) {
            String[] fields = line.split(" ");
            Locale locale = fields[0].equals("root") ? Locale.ROOT : Locale.of(fields[0]);
            String text = CollateProbe.text(fields[2]);
            String converted = fields[1].equals("upper") ? text.toUpperCase(locale) : text.toLowerCase(locale);
            answers.append(line).append(' ').append(points(converted)).append('\n');
        }
        System.out.print(answers);
    }

    static String points(String text) {
        if (text.isEmpty()) return "-";
        StringBuilder points = new StringBuilder();
        text.codePoints().forEach(point -> points.append(points.isEmpty() ? "" : ",").append(Integer.toHexString(point)));
        return points.toString();
    }
}
