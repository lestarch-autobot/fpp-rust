//! See [`Output`]

use crate::SyntaxKind;

/// Output of the parser -- a DFS traversal of a concrete syntax tree.
///
/// Use the [`Output::iter`] method to iterate over traversal steps and consume
/// a syntax tree.
///
/// In a sense, this is just a sequence of [`SyntaxKind`]-colored parenthesis
/// interspersed into the tokens of the grammar; `n_input_tokens` counts those.
#[derive(Default)]
pub struct Output {
    /// 32-bit encoding of events, with data encoded as
    ///
    /// ```text
    /// |16 bit kind|8 bit n_input_tokens|4 bit tag|4 bit leftover|
    /// ``````
    event: Vec<u32>,
}

#[derive(Debug)]
pub enum Step {
    Token {
        kind: SyntaxKind,
        n_input_tokens: u8,
    },
    Enter {
        kind: SyntaxKind,
    },
    Exit,
    /// The innermost open node ends before the next token: an error stopped
    /// its production there
    Cut,
}

impl Output {
    const EVENT_MASK: u32 = 0b1;
    const TAG_MASK: u32 = 0x0000_00F0;
    const N_INPUT_TOKEN_MASK: u32 = 0x0000_FF00;
    const KIND_MASK: u32 = 0xFFFF_0000;

    const TAG_SHIFT: u32 = Self::TAG_MASK.trailing_zeros();
    const N_INPUT_TOKEN_SHIFT: u32 = Self::N_INPUT_TOKEN_MASK.trailing_zeros();
    const KIND_SHIFT: u32 = Self::KIND_MASK.trailing_zeros();

    const TOKEN_EVENT: u8 = 0;
    const ENTER_EVENT: u8 = 1;
    const EXIT_EVENT: u8 = 2;
    const CUT_EVENT: u8 = 3;

    pub fn iter(&self) -> impl Iterator<Item = Step> {
        self.event.iter().map(|&event| {
            let tag = ((event & Self::TAG_MASK) >> Self::TAG_SHIFT) as u8;
            match tag {
                Self::TOKEN_EVENT => {
                    let kind: SyntaxKind =
                        (((event & Self::KIND_MASK) >> Self::KIND_SHIFT) as u16).into();
                    let n_input_tokens =
                        ((event & Self::N_INPUT_TOKEN_MASK) >> Self::N_INPUT_TOKEN_SHIFT) as u8;
                    Step::Token {
                        kind,
                        n_input_tokens,
                    }
                }
                Self::ENTER_EVENT => {
                    let kind: SyntaxKind =
                        (((event & Self::KIND_MASK) >> Self::KIND_SHIFT) as u16).into();
                    Step::Enter { kind }
                }
                Self::EXIT_EVENT => Step::Exit,
                Self::CUT_EVENT => Step::Cut,
                _ => unreachable!(),
            }
        })
    }

    pub(crate) fn token(&mut self, kind: SyntaxKind, n_tokens: u8) {
        let e = ((kind as u16 as u32) << Self::KIND_SHIFT)
            | ((n_tokens as u32) << Self::N_INPUT_TOKEN_SHIFT)
            | Self::EVENT_MASK;
        self.event.push(e)
    }

    pub(crate) fn enter_node(&mut self, kind: SyntaxKind) {
        let e = ((kind as u16 as u32) << Self::KIND_SHIFT)
            | ((Self::ENTER_EVENT as u32) << Self::TAG_SHIFT)
            | Self::EVENT_MASK;
        self.event.push(e)
    }

    pub(crate) fn leave_node(&mut self) {
        let e = ((Self::EXIT_EVENT as u32) << Self::TAG_SHIFT) | Self::EVENT_MASK;
        self.event.push(e)
    }

    /// End the innermost open node where an error stopped its production:
    /// the blanks before the error are in the node, so that the node is
    /// what surrounds a cursor after its last token
    pub(crate) fn cut_node(&mut self) {
        let e = ((Self::CUT_EVENT as u32) << Self::TAG_SHIFT) | Self::EVENT_MASK;
        self.event.push(e);
        self.leave_node();
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A token is read back with the kind and the number of input tokens
    /// that it was written with, whatever the other is.
    #[test]
    fn a_token_is_read_as_it_was_written() {
        let mut output = Output::default();
        let written = [(0u16, 0u8), (1, 1), (271, 2), (7, 255)];
        for (kind, n_tokens) in written {
            output.token(kind.into(), n_tokens);
        }
        let read: Vec<(u16, u8)> = output
            .iter()
            .map(|step| match step {
                Step::Token {
                    kind,
                    n_input_tokens,
                } => (kind as u16, n_input_tokens),
                other => panic!("{other:?}"),
            })
            .collect();
        assert_eq!(read, written);
    }
}
