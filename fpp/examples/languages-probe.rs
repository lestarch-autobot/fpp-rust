//! For `scripts/macos-languages.sh`: the preferred languages of the user
//! of macOS as the tools read them from the file of settings that is the
//! argument (`file=`), and as the utility `defaults` prints them
//! (`defaults=`), on a line each; `-` where there is no answer.

// A test or an example reports what it measured; the lints are for what a
// tool links.
#![allow(clippy::print_stdout, clippy::print_stderr)]

use fpp::locale::{Preferred, ask_settings, read_setting};

fn main() {
    let path = std::env::args().nth(1).expect("the file of settings");
    let show = |answer: Option<Preferred>| match answer {
        None => "-".to_string(),
        Some(Preferred::None | Preferred::NoList) => "()".to_string(),
        Some(Preferred::Language(name)) => name,
    };
    println!("file={}", show(read_setting(std::path::Path::new(&path))));
    println!(
        "defaults={}",
        show(ask_settings("/usr/bin/defaults", false))
    );
}
