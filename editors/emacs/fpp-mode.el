;;; fpp-mode.el --- Major mode and LSP support for F Prime Prime (FPP) -*- lexical-binding: t; -*-

;; Author: Andrei Tumbar <andrei.tumbar@jpl.nasa.gov>
;; Keywords: languages, fpp, fprime
;; Package-Requires: ((emacs "29.1"))
;; URL: https://github.com/fprime-community/fpp-tools

;;; Commentary:

;; Provides a major mode for F Prime Prime (FPP) modeling files and connects
;; them to the FPP language server (`fpp_lsp_server') via the built-in `eglot'
;; client.
;;
;; Point `fpp-lsp-server-path' at the `fpp_lsp_server' executable
;; of fpp-rust (README.md, "Requirements"), e.g. "/home/me/.cargo/bin/fpp_lsp_server".

;;; Code:

(require 'eglot)

(defgroup fpp nil
  "Support for the F Prime Prime (FPP) modeling language."
  :group 'languages
  :prefix "fpp-")

(defcustom fpp-lsp-server-path "fpp_lsp_server"
  "Path to the `fpp_lsp_server' executable.
The default assumes it is resolvable on `exec-path'/$PATH; set this to the
absolute path, e.g.
\"/home/me/.cargo/bin/fpp_lsp_server\"."
  :type 'string
  :group 'fpp)

(defcustom fpp-lsp-log-level "error"
  "Logging level passed to the FPP language server."
  :type '(choice (const "debug")
                 (const "info")
                 (const "warn")
                 (const "error")
                 (const "off"))
  :group 'fpp)

(defvar eglot-lsp-context)

(defun fpp--project (dir)
  "The project of DIR: the nearest directory at or above it with `.fpp-lsp'.
The server reads `.fpp-lsp' at the root that eglot names, which is otherwise
the root of the project that Emacs finds (the repository), or DIR.  Eglot
finds its server by the project, so the project of a root is one value
whatever tells the root: with another one, a `.fpp-lsp' that is written while
the server runs would leave the buffers without it after `eglot-reconnect'.
The root is named without symbolic links, so a file reached through a link
and by its true name (where `xref' goes) is in one project, with one server."
  (let ((root (or (locate-dominating-file dir ".fpp-lsp")
                  ;; Other commands keep the project that Emacs finds
                  (and (bound-and-true-p eglot-lsp-context)
                       (let* ((project-find-functions
                               (remq #'fpp--project project-find-functions))
                              (found (project-current nil dir)))
                         (if found (project-root found) dir))))))
    (and root (cons 'transient (file-name-as-directory (file-truename root))))))

;; What is highlighted without the server: Eglot has semantic tokens from
;; Emacs 31 only.  The words are those of the TextMate grammar of the VS Code
;; extension (../code/syntaxes); a test holds the two equal.
(defconst fpp--keywords
  '("action" "always" "array" "assert" "at" "base" "block" "bool" "change"
    "choice" "command" "component" "connections" "constant" "container"
    "cpu" "default" "do" "drop" "else" "enter" "entry" "enum" "event"
    "exit" "expand" "format" "get" "group" "guard" "health" "hook" "id"
    "if" "import" "in" "include" "initial" "input" "instance" "interface"
    "internal" "locate" "machine" "match" "module" "omit" "on" "opcode"
    "orange" "output" "packet" "packets" "param" "phase" "port" "priority"
    "private" "product" "queue" "record" "recv" "red" "ref" "reg"
    "request" "resp" "save" "send" "serial" "set" "severity" "signal"
    "size" "sizeof" "stack" "state" "string" "struct" "telemetry"
    "template" "text" "throttle" "time" "topology" "type" "unmatched"
    "update" "with" "yellow")
  "The keywords of FPP that are not in another of these lists.")

(defconst fpp--modifiers
  '("active" "async" "deployment" "dictionary" "sync" "system" "passive"
    "queued" "guarded")
  "The keywords of FPP that qualify a definition.")

(defconst fpp--severities
  '("activity" "diagnostic" "low" "fatal" "high" "warning")
  "The keywords of FPP that are severities of an event.")

(defconst fpp--types
  '("U8" "I8" "U16" "I16" "U32" "I32" "U64" "I64" "F32" "F64" "string"
    "bool")
  "The types that FPP names by a keyword.")

(defconst fpp--constants
  '("true" "false")
  "The literals of FPP that are words.")

(defconst fpp-mode-font-lock-keywords
  `((,(regexp-opt fpp--types 'symbols) . font-lock-type-face)
    (,(regexp-opt fpp--constants 'symbols) . font-lock-constant-face)
    (,(regexp-opt (append fpp--modifiers fpp--severities) 'symbols)
     . font-lock-builtin-face)
    (,(regexp-opt fpp--keywords 'symbols) . font-lock-keyword-face)
    ;; A name, except in a definition
    ("\\_<\\(vector\\)\\_>[ \t]+\\$?[A-Za-z_][A-Za-z0-9_]*[ \t]*="
     (1 font-lock-keyword-face)))
  "What `font-lock-mode' highlights in `fpp-mode', apart from strings and comments.")

(defvar fpp-mode-syntax-table
  (let ((table (make-syntax-table)))
    ;; Comments and annotations, both to the end of the line
    (modify-syntax-entry ?# "<" table)
    (modify-syntax-entry ?@ "<" table)
    (modify-syntax-entry ?\n ">" table)
    (modify-syntax-entry ?\" "\"" table)
    ;; Part of a name: `$module' is a name and no keyword
    (modify-syntax-entry ?_ "_" table)
    (modify-syntax-entry ?$ "_" table)
    table)
  "The syntax table of `fpp-mode'.")

(defun fpp--syntax-triple-quote ()
  "Make the string in the three quotes just matched one string.
The outer quotes delimit it, so that a quote inside does not end it."
  (let* ((start (match-beginning 0))
         (state (save-excursion (syntax-ppss start)))
         (delimiter (string-to-syntax "|")))
    (cond ((nth 4 state))               ; in a comment
          ((nth 5 state)                ; the first of them is escaped
           (goto-char (1+ start)))
          ((null (nth 3 state))
           (put-text-property start (1+ start) 'syntax-table delimiter))
          ((eq (nth 3 state) t)
           (put-text-property (1- (point)) (point) 'syntax-table delimiter)))))

(defconst fpp--syntax-propertize
  (syntax-propertize-rules
   ("\"\"\"" (0 (ignore (fpp--syntax-triple-quote)))))
  "Finds the strings in three quotes.")

(defun fpp--syntactic-face (state)
  "The face of the string or comment of STATE: `@' starts documentation."
  (cond ((nth 3 state) font-lock-string-face)
        ((eq (char-after (nth 8 state)) ?@) font-lock-doc-face)
        (t font-lock-comment-face)))

;;;###autoload
(define-derived-mode fpp-mode prog-mode "FPP"
  "Major mode for editing F Prime Prime (FPP) files."
  (setq-local comment-start "# ")
  (setq-local comment-end "")
  (setq-local comment-start-skip "\\(?:#+\\|@<?\\)[ \t]*")
  (setq-local syntax-propertize-function fpp--syntax-propertize)
  (setq-local font-lock-defaults
              '(fpp-mode-font-lock-keywords
                nil nil nil
                (font-lock-syntactic-face-function . fpp--syntactic-face)))
  (add-hook 'project-find-functions #'fpp--project nil t))

;;;###autoload
(add-to-list 'auto-mode-alist '("\\.fppi?\\'" . fpp-mode))

(defvar fpp--checked-servers nil
  "The servers whose version was asked for.")

(defun fpp--warn-if-other-server (server)
  "Warn, once for each SERVER, if it is not the fpp-rust build.
The server of fpp-tools (`pip install fprime-fpp-lsp') has the same name."
  (when (and (executable-find server) (not (member server fpp--checked-servers)))
    (push server fpp--checked-servers)
    (let ((output ""))
      (make-process
       :name "fpp-lsp-version"
       :command (list server "--version")
       :connection-type 'pipe
       :noquery t
       :filter (lambda (_process text) (setq output (concat output text)))
       :sentinel
       (lambda (process _event)
         (when (and (eq (process-status process) 'exit)
                    (zerop (process-exit-status process))
                    (not (string-search "(fpp-rust)" output)))
           (display-warning
            'fpp (format "%s is not the fpp-rust build (its version: %s)"
                         server (string-trim output)))))))))

;; Build the eglot invocation from the configured path, so that changes to
;; `fpp-lsp-server-path' are respected without re-registering the mode.
(defun fpp--eglot-contact (_interactive &rest _)
  "Return the command used to launch the FPP language server for eglot."
  (fpp--warn-if-other-server fpp-lsp-server-path)
  (list fpp-lsp-server-path "--stdio" "--log-level" fpp-lsp-log-level))

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs '(fpp-mode . fpp--eglot-contact)))

(provide 'fpp-mode)

;;; fpp-mode.el ends here
