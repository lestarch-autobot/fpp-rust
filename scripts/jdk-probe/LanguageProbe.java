import java.util.Locale;

/**
 * The default locale of the runtime and the upper case that follows from it:
 * what `scripts/macos-languages.sh` records for each setting of the
 * languages of a user of macOS.
 */
public class LanguageProbe {
    public static void main(String[] args) {
        System.out.println("default=" + Locale.getDefault()
            + " display=" + Locale.getDefault(Locale.Category.DISPLAY)
            + " format=" + Locale.getDefault(Locale.Category.FORMAT)
            + " user.language=" + System.getProperty("user.language")
            + " user.region=" + System.getProperty("user.region")
            + " user.country=" + System.getProperty("user.country")
            + " user.script=" + System.getProperty("user.script")
            + " upper(pin)=" + "pin".toUpperCase().codePoints()
                .mapToObj(Integer::toHexString).reduce((a, b) -> a + "," + b).get());
    }
}
