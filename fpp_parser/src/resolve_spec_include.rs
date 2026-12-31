use crate::error::{FileError, IncludeError};
use crate::{Parser, parse};
use fpp_ast::*;
use fpp_core::{File, FileReader, SourceFile, Span, Spanned};
use rustc_hash::FxHashMap;
use std::cell::RefCell;
use std::ops::ControlFlow;

/// The kind of member list that an included file is spliced into, which is
/// the entry point its text is parsed with
#[derive(Copy, Clone, Debug, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub enum IncludeParentKind {
    State,
    StateMachine,
    TlmPacketSet,
    TlmPacket,
    Topology,
    Module,
    Component,
}

/// The state of the transform: the kind of member list each included file is
/// spliced into
type State = FxHashMap<SourceFile, IncludeParentKind>;

/// Resolve include specifiers
pub struct ResolveIncludes<Reader: FileReader> {
    reader: Reader,
    /// The files that include the specifier being resolved
    including: RefCell<IncludingFiles>,
    /// If an included file is read with a name where one is missing
    /// ([`crate::parse_with_missing_name`]): the places of those names
    missing_names: Option<RefCell<Vec<fpp_core::Span>>>,
    /// The text that is not read as written ([`crate::parse_with_missing_name`]),
    /// and from each `include` whose file is not read to the end of its file
    unread: RefCell<crate::TextNotRead>,
}

/// A file and the files that include it, outermost first, with the path of
/// each. The reference walks the including locations of every include
/// specifier to find a cycle; with this, a chain of includes is not walked
/// again for each of its files.
#[derive(Default)]
struct IncludingFiles {
    files: Vec<(SourceFile, File)>,
    /// How many of the files have each path
    paths: FxHashMap<File, usize>,
}

impl IncludingFiles {
    /// Make this the chain that ends in the file of `including_loc`. The
    /// includes are resolved depth first, so that the chain is the one of the
    /// specifier before with files removed at its end, or one file added.
    fn enter(&mut self, including_loc: Span) {
        let file = including_loc.file();
        let parent = including_loc.including_span().map(|loc| loc.file());
        loop {
            match self.files.last() {
                Some((last, _)) if *last == file => return,
                Some((last, _)) if Some(*last) == parent => return self.push(file),
                Some(_) => self.pop(),
                None => break,
            }
        }
        let mut chain: Vec<SourceFile> =
            std::iter::successors(Some(including_loc), Span::including_span)
                .map(|loc| loc.file())
                .collect();
        chain.reverse();
        chain.into_iter().for_each(|file| self.push(file));
    }

    fn push(&mut self, file: SourceFile) {
        let path = File::from_string(&file.uri());
        *self.paths.entry(path.clone()).or_default() += 1;
        self.files.push((file, path));
    }

    fn pop(&mut self) {
        if let Some((_, path)) = self.files.pop()
            && let Some(count) = self.paths.get_mut(&path)
        {
            *count -= 1;
            if *count == 0 {
                self.paths.remove(&path);
            }
        }
    }
}

impl<Reader: FileReader> ResolveIncludes<Reader> {
    pub fn new(reader: Reader) -> ResolveIncludes<Reader> {
        ResolveIncludes {
            reader,
            including: RefCell::default(),
            missing_names: None,
            unread: RefCell::default(),
        }
    }

    /// Read the included files as texts that are being written
    /// ([`crate::parse_with_missing_name`])
    pub fn with_missing_names(mut self) -> ResolveIncludes<Reader> {
        self.missing_names = Some(RefCell::default());
        self
    }

    /// The text of the included files that is not read as written
    /// ([`crate::parse_with_missing_name`]), and the text from each `include`
    /// whose file is not read (it cannot be opened, or includes itself) to
    /// the end of the file with the `include`: what the file defines is
    /// missing there
    pub fn unread(&self) -> crate::TextNotRead {
        self.unread.borrow().clone()
    }

    /// The file of the `include` at `loc` is not read
    fn not_read(&self, loc: Span) {
        let file = loc.file();
        let (from, end) = (loc.start().pos(), file.len() as fpp_core::BytePos);
        let rest = Span::new(file, from, end.saturating_sub(from), loc.including_span());
        self.unread.borrow_mut().from.push(rest);
    }

    /// The places of the names that were missing in the included files
    pub fn missing_names(&self) -> Vec<fpp_core::Span> {
        (self.missing_names.as_ref()).map_or_else(Vec::new, |names| names.borrow().clone())
    }

    /// Resolve the include specifiers of a list of translation units
    pub fn trans_unit_list(&self, a: &mut State, tul: &mut [TransUnit]) -> ControlFlow<()> {
        for tu in tul {
            self.visit_trans_unit(a, tu)?;
        }
        ControlFlow::Continue(())
    }

    fn component_member(
        &self,
        a: &mut State,
        mut member: ComponentMember,
        out: &mut Vec<ComponentMember>,
    ) {
        match &member {
            ComponentMember::SpecInclude(spec_include) => self.resolve_spec_include(
                a,
                IncludeParentKind::Component,
                spec_include,
                |p| p.component_members(),
                Self::component_member,
                out,
            ),
            _ => {
                let _ = member.visit_mut(a, self);
                out.push(member)
            }
        }
    }

    fn module_member(&self, a: &mut State, mut member: ModuleMember, out: &mut Vec<ModuleMember>) {
        fpp_core::stack::grow(|| match &mut member {
            ModuleMember::SpecInclude(spec_include) => {
                self.resolve_spec_include(
                    a,
                    IncludeParentKind::Module,
                    spec_include,
                    |p| p.module_members(),
                    Self::module_member,
                    out,
                );
            }
            _ => {
                let _ = member.visit_mut(a, self);
                out.push(member)
            }
        })
    }

    /// All include specifiers are resolved, even ones that occur inside or
    /// transitively inside a template definition.
    fn module_template_member(
        &self,
        a: &mut State,
        member: ModuleMember,
        out: &mut Vec<ModuleMember>,
    ) {
        self.module_member(a, member, out)
    }

    fn state_machine_member(
        &self,
        a: &mut State,
        mut member: StateMachineMember,
        out: &mut Vec<StateMachineMember>,
    ) {
        match &mut member {
            StateMachineMember::SpecInclude(spec_include) => {
                self.resolve_spec_include(
                    a,
                    IncludeParentKind::StateMachine,
                    spec_include,
                    |p| p.state_machine_members(),
                    Self::state_machine_member,
                    out,
                );
            }
            _ => {
                let _ = member.visit_mut(a, self);
                out.push(member)
            }
        }
    }

    fn state_member(&self, a: &mut State, mut member: StateMember, out: &mut Vec<StateMember>) {
        fpp_core::stack::grow(|| match &mut member {
            StateMember::SpecInclude(spec_include) => {
                self.resolve_spec_include(
                    a,
                    IncludeParentKind::State,
                    spec_include,
                    |p| p.state_members(),
                    Self::state_member,
                    out,
                );
            }
            _ => {
                let _ = member.visit_mut(a, self);
                out.push(member)
            }
        })
    }

    fn tlm_packet_member(
        &self,
        a: &mut State,
        mut member: TlmPacketMember,
        out: &mut Vec<TlmPacketMember>,
    ) {
        match &mut member {
            TlmPacketMember::SpecInclude(spec_include) => {
                self.resolve_spec_include(
                    a,
                    IncludeParentKind::TlmPacket,
                    spec_include,
                    |p| p.tlm_packet_members(),
                    Self::tlm_packet_member,
                    out,
                );
            }
            _ => {
                let _ = member.visit_mut(a, self);
                out.push(member)
            }
        }
    }

    fn tlm_packet_set_member(
        &self,
        a: &mut State,
        mut member: TlmPacketSetMember,
        out: &mut Vec<TlmPacketSetMember>,
    ) {
        match &mut member {
            TlmPacketSetMember::SpecInclude(spec_include) => {
                self.resolve_spec_include(
                    a,
                    IncludeParentKind::TlmPacketSet,
                    spec_include,
                    |p| p.tlm_packet_set_members(),
                    Self::tlm_packet_set_member,
                    out,
                );
            }
            _ => {
                let _ = member.visit_mut(a, self);
                out.push(member)
            }
        }
    }

    fn topology_member(
        &self,
        a: &mut State,
        mut member: TopologyMember,
        out: &mut Vec<TopologyMember>,
    ) {
        match &mut member {
            TopologyMember::SpecInclude(spec_include) => {
                self.resolve_spec_include(
                    a,
                    IncludeParentKind::Topology,
                    spec_include,
                    |p| p.topology_members(),
                    Self::topology_member,
                    out,
                );
            }
            _ => {
                let _ = member.visit_mut(a, self);
                out.push(member)
            }
        }
    }

    fn tu_member(&self, a: &mut State, tum: ModuleMember, out: &mut Vec<ModuleMember>) {
        self.module_member(a, tum, out)
    }

    /// Check that including the file at `included_path` from the location
    /// `including_loc` does not close a cycle of includes
    fn check_for_cycle(
        &self,
        including_loc: Span,
        included_path: &str,
    ) -> Result<(), IncludeError> {
        if including_loc.file().uri() == "<stdin>" {
            return Ok(());
        }
        let included_file = File::from_string(included_path);
        let mut including = self.including.borrow_mut();
        including.enter(including_loc);
        if !including.paths.contains_key(&included_file) {
            return Ok(());
        }
        // The files from the included one down to the including one
        let first = including
            .files
            .iter()
            .rposition(|(_, path)| *path == included_file)
            .unwrap_or(0);
        let mut paths: Vec<String> = including.files[first..]
            .iter()
            .map(|(file, _)| file.uri())
            .collect();
        paths.push(included_path.to_string());
        Err(IncludeError::Cycle {
            loc: including_loc,
            paths,
        })
    }

    /// Parse the file that the include specifier `node` names with `parser`,
    /// and splice its members, transformed by `transformer`, into `out`
    fn resolve_spec_include<T>(
        &self,
        a: &mut State,
        kind: IncludeParentKind,
        node: &SpecInclude,
        parser: fn(&mut Parser) -> Vec<T>,
        transformer: fn(&ResolveIncludes<Reader>, &mut State, T, &mut Vec<T>),
        out: &mut Vec<T>,
    ) {
        let spec = node;
        let including_loc = spec.file.span();
        let path = match self.reader.resolve(including_loc.file(), &spec.file.data) {
            Ok(path) => path,
            Err(_) => {
                fpp_core::Diagnostic::from(FileError::CannotResolvePath {
                    loc: including_loc,
                    name: spec.file.data.clone(),
                })
                .emit();
                self.not_read(including_loc);
                return;
            }
        };

        if let Err(err) = self.check_for_cycle(including_loc, &path) {
            fpp_core::Diagnostic::from(err).emit();
            self.not_read(including_loc);
            return;
        }

        // Read the file
        let content = match self.reader.read(&path) {
            Ok(content) => content,
            Err(_) => {
                fpp_core::Diagnostic::from(FileError::CannotOpen {
                    loc: including_loc,
                    name: path,
                })
                .emit();
                self.not_read(including_loc);
                return;
            }
        };

        let included_file = SourceFile::new_with_parent(&path, content, including_loc.file());
        a.insert(included_file, kind);

        // Parse the file
        let members = match &self.missing_names {
            Some(self_names) => {
                let (members, names, unread) =
                    crate::parse_with_missing_name(included_file, parser, Some(including_loc));
                self_names.borrow_mut().extend(names);
                let mut all = self.unread.borrow_mut();
                all.from.extend(unread.from);
                all.error_left |= unread.error_left;
                all.goes_on |= unread.goes_on;
                all.errors.extend(unread.errors);
                all.elements.extend(unread.elements);
                members
            }
            None => parse(included_file, parser, Some(including_loc)),
        };
        fpp_core::stack::grow(|| {
            for member in members {
                transformer(self, a, member, out);
            }
        })
    }
}

impl<Reader: FileReader> MutVisitor for ResolveIncludes<Reader> {
    type Break = ();
    type State = State;

    fn visit_trans_unit(
        &self,
        a: &mut Self::State,
        node: &mut TransUnit,
    ) -> ControlFlow<Self::Break> {
        let old_members = std::mem::take(&mut node.0);
        for member in old_members.into_iter() {
            self.tu_member(a, member, &mut node.0)
        }

        ControlFlow::Continue(())
    }

    fn visit_def_component(
        &self,
        a: &mut Self::State,
        node: &mut DefComponent,
    ) -> ControlFlow<Self::Break> {
        let old_members = std::mem::take(&mut node.members);
        for member in old_members.into_iter() {
            self.component_member(a, member, &mut node.members)
        }

        ControlFlow::Continue(())
    }

    fn visit_def_module(
        &self,
        a: &mut Self::State,
        node: &mut DefModule,
    ) -> ControlFlow<Self::Break> {
        let old_members = std::mem::take(&mut node.members);
        for member in old_members.into_iter() {
            self.module_member(a, member, &mut node.members)
        }

        ControlFlow::Continue(())
    }

    fn visit_def_module_template(
        &self,
        a: &mut Self::State,
        node: &mut DefModuleTemplate,
    ) -> ControlFlow<Self::Break> {
        let old_members = std::mem::take(&mut node.members);
        for member in old_members.into_iter() {
            self.module_template_member(a, member, &mut node.members)
        }

        ControlFlow::Continue(())
    }

    /// An unexpanded template has no members to resolve
    fn visit_spec_template_expand(
        &self,
        a: &mut Self::State,
        node: &mut SpecTemplateExpand,
    ) -> ControlFlow<Self::Break> {
        if let Some(members) = &mut node.members {
            let old_members = std::mem::take(members);
            for member in old_members.into_iter() {
                self.module_member(a, member, members)
            }
        }

        ControlFlow::Continue(())
    }

    fn visit_def_state(
        &self,
        a: &mut Self::State,
        node: &mut DefState,
    ) -> ControlFlow<Self::Break> {
        let old_members = std::mem::take(std::sync::Arc::make_mut(&mut node.members));
        let mut members = Vec::with_capacity(old_members.len());
        for member in old_members.into_iter() {
            self.state_member(a, member, &mut members)
        }
        node.members = members.into();

        ControlFlow::Continue(())
    }

    /// An external state machine has no members to resolve
    fn visit_def_state_machine(
        &self,
        a: &mut Self::State,
        node: &mut DefStateMachine,
    ) -> ControlFlow<Self::Break> {
        if let Some(members) = &mut node.members {
            let old_members = std::mem::take(members);
            for member in old_members.into_iter() {
                self.state_machine_member(a, member, members)
            }
        }

        ControlFlow::Continue(())
    }

    fn visit_spec_tlm_packet(
        &self,
        a: &mut Self::State,
        node: &mut SpecTlmPacket,
    ) -> ControlFlow<Self::Break> {
        let old_members = std::mem::take(&mut node.members);
        for member in old_members.into_iter() {
            self.tlm_packet_member(a, member, &mut node.members)
        }

        ControlFlow::Continue(())
    }

    fn visit_spec_tlm_packet_set(
        &self,
        a: &mut Self::State,
        node: &mut SpecTlmPacketSet,
    ) -> ControlFlow<Self::Break> {
        let old_members = std::mem::take(&mut node.members);
        for member in old_members.into_iter() {
            self.tlm_packet_set_member(a, member, &mut node.members)
        }

        ControlFlow::Continue(())
    }

    fn visit_def_topology(
        &self,
        a: &mut Self::State,
        node: &mut DefTopology,
    ) -> ControlFlow<Self::Break> {
        let old_members = std::mem::take(&mut node.members);
        for member in old_members.into_iter() {
            self.topology_member(a, member, &mut node.members)
        }

        ControlFlow::Continue(())
    }
}
