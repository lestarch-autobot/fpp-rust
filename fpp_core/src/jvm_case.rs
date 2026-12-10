//! Upper and lower case as `java.lang.String` of the reference tools has
//! them.
//!
//! The reference calls `toUpperCase()` and `toLowerCase()` without a locale,
//! so the Java runtime converts in its default locale. That changes the
//! result in three languages (`java.lang.ConditionalSpecialCasing`, the
//! conditions of `SpecialCasing.txt` of Unicode):
//!
//! - Turkish and Azerbaijani (`tr`, `az`): the upper case of `i` is `İ`
//!   (U+0130) and the lower case of `I` is `ı` (U+0131), so a port `pin` has
//!   the constant `NUM_PİN_İNPUT_PORTS`;
//! - Lithuanian (`lt`): a dot above (U+0307) after a letter with a soft dot
//!   goes away in upper case, and `I`, `J` and `Į` keep a dot in lower case
//!   before an accent above.
//!
//! In any other language the result is that of the root locale, which is
//! what [`str::to_uppercase`] and [`str::to_lowercase`] give, with two
//! limits. A letter that Unicode has given a case since the version of the
//! Java runtime (Unicode 16) is converted here and not there. A capital
//! sigma (U+03A3) at the end of a word has the lower case `ς`, and the
//! runtime finds the end of the word with a `java.text.BreakIterator`, the
//! standard library with the definition of Unicode; the two differ around
//! characters such as `_`. The reference converts to lower case only the
//! names of system headers, which have no sigma.
//!
//! The compiler tools install how the language of the locale is found
//! ([`set_case_language`]); the developer tools, which have no reference to
//! agree with, convert in the root locale. The locale is asked for only when
//! a text has a character that the three languages convert differently.
//!
//! Every conversion that the reference does with the default locale goes
//! through [`to_upper_case`] or [`to_lower_case`]. `capitalize` of Scala
//! does not: it converts the first character with `Character.toUpperCase`,
//! which has no locale.
//!
//! Provenance: written from the documented behaviour of
//! `java.lang.String.toUpperCase` and `toLowerCase` and the file
//! `SpecialCasing.txt` of Unicode, and compared with a running JVM
//! (`scripts/jdk-probe/CaseProbe.java`, recorded in `tests/case-probe`).

use std::sync::OnceLock;
use unicode_normalization::char::canonical_combining_class;

/// The languages in which the Java runtime converts case by other rules.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum CaseLanguage {
    /// Any language without rules of its own
    Root,
    /// Turkish and Azerbaijani
    Turkic,
    /// Lithuanian
    Lithuanian,
}

impl CaseLanguage {
    /// The rules for the language code `language` of a locale (`tr` of
    /// `tr_TR.UTF-8`).
    pub fn of_code(language: &str) -> CaseLanguage {
        match language {
            "tr" | "az" => CaseLanguage::Turkic,
            "lt" => CaseLanguage::Lithuanian,
            _ => CaseLanguage::Root,
        }
    }
}

static PROVIDER: OnceLock<fn() -> CaseLanguage> = OnceLock::new();

/// Convert case in the language that `provider` finds from now on. Only the
/// first call counts; the provider is called at most once.
pub fn set_case_language(provider: fn() -> CaseLanguage) {
    let _ = PROVIDER.set(provider);
}

/// The language of the default locale of the Java runtime.
fn language() -> CaseLanguage {
    static LANGUAGE: OnceLock<CaseLanguage> = OnceLock::new();
    *LANGUAGE.get_or_init(|| {
        PROVIDER
            .get()
            .map_or(CaseLanguage::Root, |provider| provider())
    })
}

/// `text.toUpperCase()` of the reference.
pub fn to_upper_case(text: &str) -> String {
    // only `i` among the characters of ASCII has another upper case
    if text.is_ascii() && !text.contains('i') {
        return text.to_ascii_uppercase();
    }
    to_upper_case_in(text, language())
}

/// `text.toLowerCase()` of the reference.
pub fn to_lower_case(text: &str) -> String {
    // only `I` among the characters of ASCII has another lower case
    if text.is_ascii() && !text.contains('I') {
        return text.to_ascii_lowercase();
    }
    to_lower_case_in(text, language())
}

/// `text.toUpperCase(locale)` for a locale of the language `language`.
///
/// The runtime copies the characters before the first that it may have to
/// convert, and applies the rules of the language
/// from there on: the dot above of `ⁱ̇` (U+2071, U+0307) stays if nothing
/// before it changes.
pub fn to_upper_case_in(text: &str, language: CaseLanguage) -> String {
    let chars: Vec<char> = text.chars().collect();
    let copied = chars
        .iter()
        .take_while(|c| is_copied_by_upper_case(**c))
        .count();
    let mut converted: String = chars[..copied].iter().collect();
    for (index, &c) in chars.iter().enumerate().skip(copied) {
        match (language, c) {
            (CaseLanguage::Turkic, 'i') => converted.push(DOTTED_CAPITAL_I),
            (CaseLanguage::Lithuanian, DOT_ABOVE) if is_after_soft_dotted(&chars[..index]) => {}
            _ => converted.push(c),
        }
    }
    converted.to_uppercase()
}

/// `text.toLowerCase(locale)` for a locale of the language `language`.
pub fn to_lower_case_in(text: &str, language: CaseLanguage) -> String {
    let chars: Vec<char> = text.chars().collect();
    let mut converted = String::with_capacity(text.len());
    for (index, &c) in chars.iter().enumerate() {
        let (before, after) = (&chars[..index], &chars[index + 1..]);
        match (language, c) {
            (CaseLanguage::Turkic, DOTTED_CAPITAL_I) => converted.push('i'),
            (CaseLanguage::Turkic, DOT_ABOVE) if is_after(before, |c| c == 'I') => {}
            (CaseLanguage::Turkic, 'I') if !is_before(after, |c| c == DOT_ABOVE) => {
                converted.push(DOTLESS_SMALL_I)
            }
            (CaseLanguage::Lithuanian, 'I' | 'J' | '\u{12e}') if is_more_above(after) => {
                converted.extend(c.to_lowercase());
                converted.push(DOT_ABOVE);
            }
            (CaseLanguage::Lithuanian, '\u{cc}') => converted.push_str("i\u{307}\u{300}"),
            (CaseLanguage::Lithuanian, '\u{cd}') => converted.push_str("i\u{307}\u{301}"),
            (CaseLanguage::Lithuanian, '\u{128}') => converted.push_str("i\u{307}\u{303}"),
            _ => converted.push(c),
        }
    }
    // what is converted above is in lower case and stays as it is
    converted.to_lowercase()
}

const DOT_ABOVE: char = '\u{307}';
const DOTTED_CAPITAL_I: char = '\u{130}';
const DOTLESS_SMALL_I: char = '\u{131}';

/// The combining class of the marks above a letter.
const ABOVE: u8 = 230;

/// The letters with a soft dot that the Java runtime knows
/// (`ConditionalSpecialCasing.isSoftDotted`).
const SOFT_DOTTED: [char; 10] = [
    'i', 'j', '\u{12f}', '\u{268}', '\u{456}', '\u{458}', '\u{1d62}', '\u{1e2d}', '\u{1ecb}',
    '\u{2071}',
];

/// Whether `java.lang.String.toUpperCase` copies `c` while it looks for the
/// first character to convert: `c` is its own upper case in the root
/// locale, is in the basic plane (the scan stops at a surrogate) and is not
/// `İ` (which has a special casing).
fn is_copied_by_upper_case(c: char) -> bool {
    c.to_uppercase().eq([c]) && (c as u32) < 0x1_0000 && c != DOTTED_CAPITAL_I
}

/// Whether a character that `found` accepts is the first of `chars` that
/// counts: before it are only marks that are not above the letter.
fn first_that_counts(mut chars: impl Iterator<Item = char>, found: impl Fn(char) -> bool) -> bool {
    chars
        .find_map(|c| {
            let class = canonical_combining_class(c);
            if found(c) {
                Some(true)
            } else {
                (class == 0 || class == ABOVE).then_some(false)
            }
        })
        .unwrap_or(false)
}

/// The condition `After_I` and its like: a character that `found` accepts
/// precedes, with only marks that are not above in between.
fn is_after(before: &[char], found: impl Fn(char) -> bool) -> bool {
    first_that_counts(before.iter().rev().copied(), found)
}

/// The condition `Before_Dot` and its like, for what follows.
fn is_before(after: &[char], found: impl Fn(char) -> bool) -> bool {
    first_that_counts(after.iter().copied(), found)
}

/// The condition `After_Soft_Dotted`.
fn is_after_soft_dotted(before: &[char]) -> bool {
    is_after(before, |c| SOFT_DOTTED.contains(&c))
}

/// The condition `More_Above`: a mark above follows.
fn is_more_above(after: &[char]) -> bool {
    is_before(after, |c| canonical_combining_class(c) == ABOVE)
}

#[cfg(test)]
mod tests {
    use super::*;
    use CaseLanguage::{Lithuanian, Root, Turkic};

    #[test]
    fn the_language_is_that_of_the_code_of_a_locale() {
        assert_eq!(CaseLanguage::of_code("tr"), Turkic);
        assert_eq!(CaseLanguage::of_code("az"), Turkic);
        assert_eq!(CaseLanguage::of_code("lt"), Lithuanian);
        assert_eq!(CaseLanguage::of_code("en"), Root);
        assert_eq!(CaseLanguage::of_code("TR"), Root);
    }

    #[test]
    fn a_turkic_i_keeps_its_dot_in_upper_case() {
        assert_eq!(
            to_upper_case_in("NUM_pin_input_PORTS", Turkic),
            "NUM_PİN_İNPUT_PORTS"
        );
        assert_eq!(
            to_upper_case_in("NUM_pin_input_PORTS", Root),
            "NUM_PIN_INPUT_PORTS"
        );
        assert_eq!(to_upper_case_in("ı", Turkic), "I");
    }

    #[test]
    fn a_turkic_capital_i_has_no_dot_in_lower_case() {
        assert_eq!(to_lower_case_in("PIN İ", Turkic), "pın i");
        assert_eq!(to_lower_case_in("PIN İ", Root), "pin i\u{307}");
        // the dot above makes the I a dotted one
        assert_eq!(to_lower_case_in("I\u{307}", Turkic), "i");
        assert_eq!(to_lower_case_in("I\u{323}\u{307}", Turkic), "i\u{323}");
        assert_eq!(
            to_lower_case_in("I\u{301}\u{307}", Turkic),
            "ı\u{301}\u{307}"
        );
    }

    #[test]
    fn a_lithuanian_soft_dot_goes_away_in_upper_case() {
        assert_eq!(
            to_upper_case_in("i\u{307}j\u{323}\u{307}", Lithuanian),
            "IJ\u{323}"
        );
        assert_eq!(
            to_upper_case_in("a\u{307}i\u{301}\u{307}", Lithuanian),
            "A\u{307}I\u{301}\u{307}"
        );
        assert_eq!(to_upper_case_in("pin", Lithuanian), "PIN");
        // nothing changes before the dot: the text is copied
        assert_eq!(
            to_upper_case_in("\u{2071}\u{307}", Lithuanian),
            "\u{2071}\u{307}"
        );
        assert_eq!(
            to_upper_case_in("a\u{2071}\u{307}", Lithuanian),
            "A\u{2071}"
        );
    }

    #[test]
    fn a_lithuanian_capital_keeps_a_dot_before_an_accent_above() {
        assert_eq!(
            to_lower_case_in("I\u{301}J\u{323}\u{300}Į", Lithuanian),
            "i\u{307}\u{301}j\u{307}\u{323}\u{300}į"
        );
        assert_eq!(
            to_lower_case_in("ÌÍĨ", Lithuanian),
            "i\u{307}\u{300}i\u{307}\u{301}i\u{307}\u{303}"
        );
        assert_eq!(to_lower_case_in("PIN", Lithuanian), "pin");
    }

    #[test]
    fn text_of_ascii_without_i_needs_no_locale() {
        assert_eq!(to_upper_case("opcode_x9"), "OPCODE_X9");
        assert_eq!(to_lower_case("<ATOMc>"), "<atomc>");
    }

    /// The runs of the Java runtime that `scripts/check-jdk-probes.sh`
    /// records: language, conversion, code points, code points of the result.
    #[test]
    fn the_conversions_are_those_of_the_java_runtime() {
        let text = |points: &str| -> String {
            points
                .split(',')
                .filter(|point| *point != "-")
                .map(|point| char::from_u32(u32::from_str_radix(point, 16).unwrap()).unwrap())
                .collect()
        };
        let trace = include_str!("../tests/case-probe/trace.txt");
        assert!(trace.lines().count() > 1000);
        for line in trace.lines() {
            let fields: Vec<&str> = line.split(' ').collect();
            let language = CaseLanguage::of_code(fields[0]);
            let converted = match fields[1] {
                "upper" => to_upper_case_in(&text(fields[2]), language),
                _ => to_lower_case_in(&text(fields[2]), language),
            };
            assert_eq!(converted, text(fields[3]), "{line}");
        }
    }
}
