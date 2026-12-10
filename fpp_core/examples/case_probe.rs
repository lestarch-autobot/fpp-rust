//! What `scripts/jdk-probe/CaseProbe.java` prints, from the Rust code: the
//! upper or lower case of each case on the standard input.

use fpp_core::{CaseLanguage, to_lower_case_in, to_upper_case_in};
use std::io::{BufRead, Write};

fn main() {
    let mut answers = String::new();
    for line in std::io::stdin().lock().lines() {
        let line = line.expect("a case");
        let fields: Vec<&str> = line.split(' ').collect();
        let text: String = fields[2]
            .split(',')
            .filter(|point| *point != "-")
            .map(|point| {
                let point = u32::from_str_radix(point, 16).expect("a code point");
                char::from_u32(point).expect("a character")
            })
            .collect();
        let language = CaseLanguage::of_code(fields[0]);
        let converted = match fields[1] {
            "upper" => to_upper_case_in(&text, language),
            _ => to_lower_case_in(&text, language),
        };
        let points: Vec<String> = converted
            .chars()
            .map(|c| format!("{:x}", c as u32))
            .collect();
        let points = if points.is_empty() {
            "-".to_string()
        } else {
            points.join(",")
        };
        answers.push_str(&format!("{line} {points}\n"));
    }
    std::io::stdout()
        .write_all(answers.as_bytes())
        .expect("standard output");
}
