//! The C++ document model (`CppDoc.scala`): one `.hpp` file and one or more
//! `.cpp` files described by a single tree of members.
//!
//! Generators build a [`CppDoc`]; [`hpp_writer`] and [`cpp_writer`] turn it
//! into the lines of each file.

pub mod cpp_writer;
pub mod hpp_writer;
pub mod writer;

use fpp_codegen::Line;

/// A C++ document representing an `.hpp` file and one or more `.cpp` files.
pub struct CppDoc {
    /// The description, used in the file banner.
    pub description: String,
    /// The hpp file.
    pub hpp_file: HppFile,
    /// The name of the default cpp file.
    pub cpp_file_name: String,
    /// The members.
    pub members: Vec<Member>,
    /// The name of the tool that generates the document, if any.
    pub tool_name: Option<String>,
    /// The file banner; `None` selects the [`DefaultFileBanner`].
    pub file_banner: Option<Box<dyn FileBanner>>,
}

impl CppDoc {
    /// The title of the banner of `file_name`.
    pub(crate) fn banner_title(&self, file_name: &str) -> String {
        match &self.file_banner {
            Some(banner) => banner.title(file_name),
            None => self.default_banner().title(file_name),
        }
    }

    /// The author of the banner of `file_name`.
    pub(crate) fn banner_author(&self, file_name: &str) -> String {
        match &self.file_banner {
            Some(banner) => banner.author(file_name),
            None => self.default_banner().author(file_name),
        }
    }

    /// The description of the banner of `file_name`.
    pub(crate) fn banner_description(&self, file_name: &str, generic: &str) -> String {
        match &self.file_banner {
            Some(banner) => banner.description(file_name, generic),
            None => self.default_banner().description(file_name, generic),
        }
    }

    fn default_banner(&self) -> DefaultFileBanner {
        DefaultFileBanner {
            tool_name: self.tool_name.clone(),
        }
    }
}

/// An hpp file.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct HppFile {
    /// The file name.
    pub name: String,
    /// The include guard.
    pub include_guard: String,
}

/// A member of a document or of a namespace.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Member {
    /// A class.
    Class(Class),
    /// Uninterpreted lines.
    Lines(Lines),
    /// A free function.
    Function(Function),
    /// A namespace.
    Namespace(Namespace),
}

/// A C++ namespace.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Namespace {
    /// The name.
    pub name: String,
    /// The members.
    pub members: Vec<Member>,
}

/// A C++ class.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Class {
    /// An optional Doxygen comment.
    pub comment: Option<String>,
    /// The name of the class; may be qualified with `::`.
    pub name: String,
    /// The superclass declarations, if any, after the colon.
    pub superclass_decls: Option<String>,
    /// The class members.
    pub members: Vec<ClassMember>,
    /// Whether the class is `final`.
    pub is_final: bool,
}

/// A member of a class.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum ClassMember {
    /// A nested class.
    Class(Class),
    /// A constructor.
    Constructor(Constructor),
    /// A destructor.
    Destructor(Destructor),
    /// Uninterpreted lines.
    Lines(Lines),
    /// A member function.
    Function(Function),
}

/// A constructor of a class.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Constructor {
    /// An optional Doxygen comment.
    pub comment: Option<String>,
    /// The formal parameters.
    pub params: Vec<Param>,
    /// The member initializers.
    pub initializers: Vec<String>,
    /// The body.
    pub body: Vec<Line>,
    /// Whether the constructor is `explicit`.
    pub is_explicit: bool,
    /// The base name of the cpp file to write to, if not the default one.
    pub cpp_file_name_base: Option<String>,
}

/// A destructor of a class.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Destructor {
    /// An optional Doxygen comment.
    pub comment: Option<String>,
    /// The body.
    pub body: Vec<Line>,
    /// Whether the destructor is `virtual`.
    pub is_virtual: bool,
    /// The base name of the cpp file to write to, if not the default one.
    pub cpp_file_name_base: Option<String>,
}

/// A C++ function, either standalone or inside a class.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Function {
    /// An optional Doxygen comment.
    pub comment: Option<String>,
    /// The function name.
    pub name: String,
    /// The formal parameters.
    pub params: Vec<Param>,
    /// The return type.
    pub ret_type: Type,
    /// The function body.
    pub body: Vec<Line>,
    /// The static or virtual qualifier.
    pub sv_qualifier: SvQualifier,
    /// Whether the function is `const`.
    pub is_const: bool,
    /// The base name of the cpp file to write to, if not the default one.
    pub cpp_file_name_base: Option<String>,
}

/// A formal parameter of a function or constructor.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Param {
    /// The type.
    pub t: Type,
    /// The name.
    pub name: String,
    /// An optional Doxygen comment, written after the parameter.
    pub comment: Option<String>,
    /// An optional default value, written in the hpp file only.
    pub default: Option<String>,
}

impl Param {
    /// A parameter without a comment or a default value.
    pub fn new(t: Type, name: impl Into<String>) -> Param {
        Param {
            t,
            name: name.into(),
            comment: None,
            default: None,
        }
    }

    /// Add a comment.
    #[must_use]
    pub fn with_comment(mut self, comment: impl Into<String>) -> Param {
        self.comment = Some(comment.into());
        self
    }
}

/// The static or virtual qualifier of a function.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum SvQualifier {
    /// `final`
    Final,
    /// No qualifier.
    #[default]
    NonSv,
    /// `override`
    Override,
    /// `virtual ... = 0`
    PureVirtual,
    /// `static`
    Static,
    /// `virtual`
    Virtual,
}

/// A C++ type. The spelling in the cpp file can differ from the one in the
/// hpp file, for example when it needs more qualifiers.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Type {
    /// The spelling in the hpp file.
    pub hpp_type: String,
    /// The spelling in the cpp file, if different.
    pub cpp_type: Option<String>,
}

impl Type {
    /// A type spelled the same way in the hpp and cpp files.
    pub fn new(hpp_type: impl Into<String>) -> Type {
        Type {
            hpp_type: hpp_type.into(),
            cpp_type: None,
        }
    }

    /// A type with a separate spelling in the cpp file.
    pub fn with_cpp_type(hpp_type: impl Into<String>, cpp_type: impl Into<String>) -> Type {
        Type {
            hpp_type: hpp_type.into(),
            cpp_type: Some(cpp_type.into()),
        }
    }

    /// The spelling in the cpp file.
    pub fn cpp_type(&self) -> &str {
        self.cpp_type.as_deref().unwrap_or(&self.hpp_type)
    }
}

/// A list of uninterpreted lines of C++ code.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Lines {
    /// The lines.
    pub content: Vec<Line>,
    /// The files the lines go to.
    pub output: LinesOutput,
    /// The base name of the cpp file to write to, if not the default one.
    pub cpp_file_name_base: Option<String>,
}

/// The files that [`Lines`] are written to.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum LinesOutput {
    /// The hpp file and the cpp file.
    Both,
    /// The cpp file only.
    Cpp,
    /// The hpp file only.
    #[default]
    Hpp,
}

/// The text of the banner at the top of a generated file.
pub trait FileBanner {
    /// The title.
    fn title(&self, file_name: &str) -> String;
    /// The author.
    fn author(&self, file_name: &str) -> String;
    /// The description, given the generic one of the document.
    fn description(&self, file_name: &str, generic_description: &str) -> String;
}

/// The default file banner: the file name, the tool and the generic
/// description.
#[derive(Clone, Debug, Default)]
pub struct DefaultFileBanner {
    /// The name of the generating tool, if any.
    pub tool_name: Option<String>,
}

impl FileBanner for DefaultFileBanner {
    fn title(&self, file_name: &str) -> String {
        file_name.to_string()
    }

    fn author(&self, _file_name: &str) -> String {
        format!(
            "Generated by {}",
            self.tool_name.as_deref().unwrap_or("fpp tools")
        )
    }

    fn description(&self, _file_name: &str, generic_description: &str) -> String {
        generic_description.to_string()
    }
}
