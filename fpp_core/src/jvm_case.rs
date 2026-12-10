//! Upper case as `java.lang.String` of the reference tools has it.
//!
//! The reference calls `toUpperCase()` without a locale, so the Java
//! runtime converts in its default locale. What it converts is ASCII: an
//! identifier of a model (the lexer has no other) or the name of a
//! severity. For such a text the language of the locale changes the result
//! in one case: in Turkish and Azerbaijani (`tr`, `az`) the upper case of
//! `i` is `İ` (U+0130), so a port `pin` has the constant
//! `NUM_PİN_İNPUT_PORTS`.
//!
//! Nothing else is here, because no tool can reach it:
//!
//! - Lithuanian (`lt`), the third language with rules of its own in the
//!   runtime, changes only texts with a combining mark, so nothing in
//!   ASCII: it is the root locale here. The supplemental tests
//!   `locale_case_lt_*` and the recorded conversions hold that it changes
//!   nothing.
//! - Lower case: the reference converts to lower case only the names of
//!   system headers, which are fixed and have no `I`.
//!
//! So the recorded conversions (`tests/case-probe`) are of upper case
//! only, and in Lithuanian of ASCII only: the lines of lower case and of
//! Lithuanian with combining marks that an earlier, wider version of this
//! module replayed are not recorded any more, as no tool can reach what
//! they held.
//!
//! A text outside ASCII is converted as in the root locale, apart from `i`
//! ([`str::to_uppercase`]); that agrees with the runtime in the root
//! locale, Turkish and Azerbaijani on the recorded conversions, and no tool
//! depends on it.
//!
//! The compiler tools install how the language of the locale is found
//! ([`set_case_language`]); the developer tools, which have no reference to
//! agree with, convert in the root locale. The locale is asked for only
//! when a text has an `i`.
//!
//! Every conversion that the reference does with the default locale goes
//! through [`to_upper_case`]. `capitalize` of Scala does not: it converts
//! the first character with `Character.toUpperCase`, which has no locale.
//!
//! Provenance: written from the documented behaviour of
//! `java.lang.String.toUpperCase`, and compared with a running JVM
//! (`scripts/jdk-probe/CaseProbe.java`, recorded in `tests/case-probe`).

use std::sync::OnceLock;

/// The languages in which the Java runtime converts ASCII to upper case by
/// other rules.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum CaseLanguage {
    /// Any language without rules of its own for ASCII
    Root,
    /// Turkish and Azerbaijani
    Turkic,
}

impl CaseLanguage {
    /// The rules for the language code `language` of a locale (`tr` of
    /// `tr_TR.UTF-8`).
    pub fn of_code(language: &str) -> CaseLanguage {
        match language {
            "tr" | "az" => CaseLanguage::Turkic,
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

/// Whether a provider of the language is installed.
pub fn has_case_language() -> bool {
    PROVIDER.get().is_some()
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

/// `text.toUpperCase(locale)` for a locale of the language `language`.
pub fn to_upper_case_in(text: &str, language: CaseLanguage) -> String {
    match language {
        CaseLanguage::Root => text.to_uppercase(),
        CaseLanguage::Turkic => text.replace('i', "\u{130}").to_uppercase(),
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use CaseLanguage::{Root, Turkic};

    #[test]
    fn the_language_is_that_of_the_code_of_a_locale() {
        assert_eq!(CaseLanguage::of_code("tr"), Turkic);
        assert_eq!(CaseLanguage::of_code("az"), Turkic);
        assert_eq!(CaseLanguage::of_code("lt"), Root);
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
    fn lithuanian_changes_nothing_in_ascii() {
        let lithuanian = CaseLanguage::of_code("lt");
        assert_eq!(to_upper_case_in("pin", lithuanian), "PIN");
        assert_eq!(
            to_upper_case_in("NUM_pin_input_PORTS_j9", lithuanian),
            "NUM_PIN_INPUT_PORTS_J9"
        );
    }

    #[test]
    fn text_of_ascii_without_i_needs_no_locale() {
        assert_eq!(to_upper_case("opcode_x9"), "OPCODE_X9");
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
        let mut lithuanian = 0;
        for line in trace.lines() {
            let fields: Vec<&str> = line.split(' ').collect();
            assert_eq!(fields[1], "upper", "{line}");
            let input = text(fields[2]);
            lithuanian += usize::from(fields[0] == "lt" && !input.is_empty());
            assert!(fields[0] != "lt" || input.is_ascii(), "{line}");
            let converted = to_upper_case_in(&input, CaseLanguage::of_code(fields[0]));
            assert_eq!(converted, text(fields[3]), "{line}");
        }
        assert!(lithuanian > 100, "{lithuanian}");
    }
}
