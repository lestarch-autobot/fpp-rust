use quote::{quote, quote_spanned};
use syn::spanned::Spanned;

pub(super) fn replicate_derive(mut s: synstructure::Structure<'_>) -> proc_macro2::TokenStream {
    if let syn::Data::Union(_) = s.ast().data {
        panic!("cannot derive on union")
    }

    s.add_bounds(synstructure::AddBounds::Generics);
    s.bind_with(|_| synstructure::BindStyle::RefMut);

    // Every field is replicated, including the ones a visitor skips: a copy of a
    // subtree must not share any node identity with the original, and
    // `#[visitable(ignore)]` fields can carry node identities too.
    // The node of a syntax element is replicated after its parts, which is the
    // order in which `ExpandTemplates.scala` clones them: the identifiers of
    // the copies must be those of the reference (`Node::reference_id`).
    let body = s.variants().iter().map(|variant| {
        let pat = variant.pat();
        let (node, parts): (Vec<_>, Vec<_>) = variant
            .bindings()
            .iter()
            .partition(|bind| bind.ast().ident.as_ref().is_some_and(|i| i == "node_id"));
        let replicate = parts.iter().chain(&node).map(|bind| {
            let span = bind.ast().span();
            quote_spanned! { span => crate::replicate::Replicate::replicate(#bind, __r); }
        });
        quote! { #pat => { #(#replicate)* } }
    });

    s.gen_impl(quote! {
        gen impl crate::replicate::Replicate for @Self {
            fn replicate(&mut self, __r: &crate::replicate::Replicator) {
                match *self { #(#body)* }
            }
        }
    })
}
