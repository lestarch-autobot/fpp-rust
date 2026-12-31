;;; fpp-mode-test.el --- ERT tests for fpp-mode -*- lexical-binding: t; -*-

;;; Commentary:

;; Tier-1 behavioral tests for the FPP Emacs plugin. Run with:
;;
;;   emacs --batch -L . -l test/fpp-mode-test.el \
;;         -f ert-run-tests-batch-and-exit
;;
;; The first tests exercise plugin logic only.  The tests "against the
;; server" start the real `fpp_lsp_server' through Eglot, as a user of the
;; mode does: the path in $FPP_LSP_SERVER, else `target/release' or
;; `target/debug' of this repository.  A missing server fails them.
;;
;; The plugin defines one command, `fpp-mode', and no other: every other
;; command a user runs is Eglot's (`fpp-mode-defines-one-command' fixes that).

;;; Code:

(require 'cl-lib)
(require 'ert)
(require 'fpp-mode)

(ert-deftest fpp-mode-activates-on-fpp-extensions ()
  "`.fpp' and `.fppi' files should select `fpp-mode'."
  (dolist (name '("component.fpp" "types.fppi"))
    (with-temp-buffer
      (setq buffer-file-name (expand-file-name name))
      (set-auto-mode)
      (should (eq major-mode 'fpp-mode)))))

(ert-deftest fpp-mode-derives-from-prog-mode ()
  "`fpp-mode' should derive from `prog-mode'."
  (should (provided-mode-derived-p 'fpp-mode 'prog-mode)))

(ert-deftest fpp-eglot-server-program-registered ()
  "eglot should know how to launch the FPP server for `fpp-mode'."
  (require 'eglot)
  (should (assoc 'fpp-mode eglot-server-programs)))

(ert-deftest fpp-eglot-contact-reflects-server-path ()
  "The eglot contact should reflect `fpp-lsp-server-path' and log level."
  (let ((fpp-lsp-server-path "/venv/bin/fpp_lsp_server")
        (fpp-lsp-log-level "debug"))
    (should (equal (fpp--eglot-contact nil)
                   '("/venv/bin/fpp_lsp_server" "--stdio" "--log-level" "debug")))))

;; 5.F8: `pip install fprime-fpp-lsp' gives the server of fpp-tools
(ert-deftest fpp-mode-warns-once-about-another-server ()
  "A server that is not the fpp-rust build is reported, once."
  (let ((dir (make-temp-file "fpp-emacs-version-" t))
        (fpp--checked-servers nil)
        (warnings nil))
    (unwind-protect
        (cl-letf (((symbol-function 'display-warning)
                   (lambda (_type message &rest _) (push message warnings))))
          (cl-flet ((ask (name version)
                      (let ((fpp-lsp-server-path (expand-file-name name dir)))
                        (write-region (format "#!/bin/sh\necho '%s'\n" version)
                                      nil fpp-lsp-server-path nil 'silent)
                        (set-file-modes fpp-lsp-server-path #o755)
                        (fpp--eglot-contact nil)
                        (while (get-process "fpp-lsp-version")
                          (accept-process-output nil 0.05))
                        fpp-lsp-server-path)))
            (ask "ours" "fpp_lsp_server 0.0.0 (fpp-rust)")
            (should-not warnings)
            (let ((other (ask "other" "fpp_lsp_server 4.0.2")))
              (ask "other" "fpp_lsp_server 4.0.2")
              (should (equal warnings
                             (list (format "%s is not the fpp-rust build (its version: fpp_lsp_server 4.0.2)"
                                           other)))))))
      (delete-directory dir t))))

;;; Without the server

(defconst fpp-test--repository
  (expand-file-name "../../../" (file-name-directory (or load-file-name buffer-file-name)))
  "The root of the repository.")

(defun fpp-test--face (text word)
  "The face of WORD, the last of that spelling, in TEXT in `fpp-mode'."
  (with-temp-buffer
    (insert text)
    (fpp-mode)
    (font-lock-ensure)
    (search-backward word)
    (get-text-property (point) 'face)))

(ert-deftest fpp-mode-highlights-without-a-server ()
  "Every kind of word has a face: Eglot of Emacs 29 has no semantic tokens."
  (dolist (case '(("module M {}" "module" font-lock-keyword-face)
                  ("  sync input port p: P" "port" font-lock-keyword-face)
                  ("passive component C {}" "passive" font-lock-builtin-face)
                  ("event E severity warning high" "warning" font-lock-builtin-face)
                  ("constant a: U32 = 1" "U32" font-lock-type-face)
                  ("constant a = true" "true" font-lock-constant-face)
                  ("constant a = \"it is\"" "it is" font-lock-string-face)
                  ("# a module" "module" font-lock-comment-face)
                  ("@ a module" "module" font-lock-doc-face)
                  ("a = 1 @< a module" "module" font-lock-doc-face)
                  ("constant $module = 1" "module" nil)
                  ("constant module_a = 1" "module" nil)
                  ("constant a = \"#\"\nmodule M {}" "module" font-lock-keyword-face)
                  ("a = \"\"\"\na \"b\" # module\n\"\"\"" "module" font-lock-string-face)
                  ("a = \"\"\"\nit's \" one\n\"\"\"\nmodule M {}" "module" font-lock-keyword-face)
                  ("a = \"\"\"\"\"\"\nmodule M {}" "module" font-lock-keyword-face)))
    (should (equal (cons case (nth 2 case))
                   (cons case (fpp-test--face (nth 0 case) (nth 1 case)))))))

(ert-deftest fpp-mode-knows-comments ()
  "The comment commands know what a comment is."
  (with-temp-buffer
    (insert "constant a = 1 # one\n@ doc\nconstant b = \"# no\"\n")
    (fpp-mode)
    (dolist (case '((" one" . t) ("doc" . t) ("constant b" . nil) (" no" . nil)))
      (goto-char (point-min))
      (search-forward (car case))
      (should (eq (and (nth 4 (syntax-ppss)) t) (cdr case))))
    (goto-char (point-min))
    (comment-region (point-min) (line-end-position))
    (should (looking-at-p "# constant a = 1 # one$"))
    (uncomment-region (point-min) (line-end-position))
    (should (looking-at-p "constant a = 1 # one$"))))

(ert-deftest fpp-mode-words-are-those-of-the-grammar ()
  "The words highlighted are those of the TextMate grammar."
  (let ((grammar (with-temp-buffer
                   (insert-file-contents
                    (expand-file-name "editors/code/syntaxes/fpp.tmLanguage.json"
                                      fpp-test--repository))
                   (alist-get 'repository (json-parse-buffer :object-type 'alist :array-type 'list)))))
    (dolist (case `((keywords . ,fpp--keywords) (modifiers . ,fpp--modifiers)
                    (severity . ,fpp--severities) (types . ,fpp--types)
                    (type-builtin-literals . ,fpp--constants)))
      (let* ((rule (alist-get (car case) grammar))
             (match (alist-get 'match (or (car (alist-get 'patterns rule)) rule))))
        (should (string-match "(\\([[:alnum:]|]+\\))\\\\b\\'" match))
        (should (equal (split-string (match-string 1 match) "|") (cdr case)))))))

;;; Against the server

(defun fpp-test--server ()
  "The server to test with; an error when there is none."
  (or (seq-find #'file-executable-p
                (delq nil (list (getenv "FPP_LSP_SERVER")
                                (expand-file-name "target/release/fpp_lsp_server" fpp-test--repository)
                                (expand-file-name "target/debug/fpp_lsp_server" fpp-test--repository))))
      (error "No fpp_lsp_server: build it or set $FPP_LSP_SERVER")))

(defun fpp-test--limit (seconds)
  "SECONDS, times the factor of every limit of the tests.
See `docs/test-timing.md', `FPP_TEST_TIME_FACTOR'."
  (* seconds (max 1 (string-to-number (or (getenv "FPP_TEST_TIME_FACTOR") "1")))))

(defun fpp-test--eventually (what probe)
  "Wait until PROBE returns non-nil and return that; WHAT names it."
  (let ((deadline (+ (float-time) (fpp-test--limit 60))) value)
    (while (and (not (setq value (funcall probe))) (< (float-time) deadline))
      (accept-process-output nil 0.1))
    (or value (error "Timed out waiting for %s" what))))

(defun fpp-test--attached (what &optional before)
  "Wait until the buffer has a server other than BEFORE and return it.
Eglot registers a server when it has answered `initialize', and that can be
after `eglot--connect' has returned: it waits for any output of a process,
which on a busy machine is not yet the answer.  WHAT names the server."
  (fpp-test--eventually what (lambda ()
                               (let ((server (eglot-current-server)))
                                 (and server (not (eq server before)) server)))))

(defun fpp-test--published (server file)
  "The messages of the diagnostics that SERVER last published for FILE.
The symbol `none' before it published any."
  (let ((entry (assoc file (process-get (jsonrpc--process server) 'fpp-test-published))))
    (if entry (cdr entry) 'none)))

(defvar fpp-test--directory #'identity
  "Gives the name under which the directory of a project is opened.")

(defvar fpp-test--project (lambda (root) (cons 'transient root))
  "Gives the project that Emacs finds for the root of the files.")

(defmacro fpp-test--with-project (files &rest body)
  "Run BODY in a project of FILES (name . text) with the server attached.
BODY sees `root', and `server' for the buffer of the first file, current."
  (declare (indent 1))
  `(let* ((directory (file-name-as-directory (make-temp-file "fpp-emacs-" t)))
          (root (funcall fpp-test--directory directory))
          (fpp-lsp-server-path (fpp-test--server))
          (eglot-autoshutdown t)
          (eglot-sync-connect (fpp-test--limit 30))
          (eglot-connect-timeout (fpp-test--limit 30))
          (project-find-functions (list (lambda (_dir) (funcall fpp-test--project root))))
          server)
     (unwind-protect
         (progn
           (pcase-dolist (`(,name . ,text) ,files)
             (make-directory (file-name-directory (expand-file-name name root)) t)
             (with-temp-file (expand-file-name name root) (insert text)))
           (with-current-buffer (find-file-noselect (expand-file-name (caar ,files) root))
             (should (eq major-mode 'fpp-mode))
             ;; What `M-x eglot' does, without its questions
             (setq server (apply #'eglot--connect (eglot--guess-contact)))
             (should (eq (fpp-test--attached "the server of the buffer") server))
             ,@body))
       (ignore-errors (when server (eglot-shutdown server nil 5)))
       (unless (equal root directory) (delete-file (directory-file-name root)))
       (delete-directory directory t))))

(cl-defmethod eglot-handle-notification :before
  (server (_method (eql textDocument/publishDiagnostics)) &key uri diagnostics &allow-other-keys)
  "Keep what SERVER publishes for URI, for `fpp-test--published'."
  (let* ((process (jsonrpc--process server))
         (file (file-truename (url-filename (url-generic-parse-url (url-unhex-string uri)))))
         (messages (mapcar (lambda (d) (plist-get d :message)) diagnostics)))
    (process-put process 'fpp-test-published
                 (cons (cons file messages)
                       (assoc-delete-all file (process-get process 'fpp-test-published))))))

(defconst fpp-test--model
  "module M {\n  constant a = 1\n  constant b = a + nosuch\n}\n")

(ert-deftest fpp-mode-starts-the-configured-server ()
  "Eglot in `fpp-mode' runs `fpp-lsp-server-path', and the server answers:
the error of the model is published, and `a' is defined where it is written."
  (fpp-test--with-project `(("a.fpp" . ,fpp-test--model) (".fpp-lsp" . "scanWorkspace: true\n"))
    (find-file (expand-file-name "a.fpp" root))
    (should (eq major-mode 'fpp-mode))
    (should (equal (process-command (jsonrpc--process server))
                   (list fpp-lsp-server-path "--stdio" "--log-level" fpp-lsp-log-level)))
    (let ((file (file-truename buffer-file-name)))
      (should (equal (fpp-test--eventually
                      "the error of the model"
                      (lambda () (let ((got (fpp-test--published server file)))
                                   (and (consp got) got))))
                     '("symbol nosuch is not defined"))))
    ;; `a' in `a + nosuch' (line 2, column 15) is defined on line 1
    (let ((answer (jsonrpc-request
                   server :textDocument/definition
                   (list :textDocument (eglot--TextDocumentIdentifier)
                         :position '(:line 2 :character 15)))))
      (let* ((range (plist-get (if (vectorp answer) (aref answer 0) answer) :range))
             (start (plist-get range :start))
             (end (plist-get range :end)))
        (should (equal (list (plist-get start :line) (plist-get start :character)
                             (plist-get end :line) (plist-get end :character))
                       '(1 11 1 12)))))))

(ert-deftest fpp-test-waits-for-a-server-that-answers-late ()
  "Close-out review, part 2, F3: a server that writes before it has
answered, as each does on a busy machine.  `eglot--connect' returns then,
and every test read the server of the buffer at once: there was none."
  (let* ((directory (make-temp-file "fpp-late-" t))
         (late (expand-file-name "server" directory))
         (process-environment (cons (concat "FPP_LSP_SERVER=" late) process-environment)))
    (unwind-protect
        (progn
          (with-temp-file late
            (insert "#!/bin/sh\necho starting >&2\nsleep 1\nexec "
                    (shell-quote-argument (let ((process-environment (cdr process-environment)))
                                            (fpp-test--server)))
                    " \"$@\"\n"))
          (set-file-modes late #o755)
          (fpp-test--with-project `(("a.fpp" . "constant a = 1\n"))
            (should (eq (eglot-current-server) server))))
      (delete-directory directory t))))

(ert-deftest fpp-reconnect-reads-the-project-configuration-again ()
  "What the README says to do after a change of `.fpp-lsp': `eglot-reconnect'.
Without a project nothing is reported; with one, the error is."
  (fpp-test--with-project `(("a.fpp" . ,fpp-test--model))
    (let ((file (file-truename buffer-file-name)))
      (jsonrpc-request server :textDocument/hover
                       (list :textDocument (eglot--TextDocumentIdentifier)
                             :position '(:line 1 :character 11)))
      (should (memq (fpp-test--published server file) '(none nil)))
      (with-temp-file (expand-file-name ".fpp-lsp" root) (insert "scanWorkspace: true\n"))
      (eglot-reconnect server)
      (setq server (fpp-test--attached "the server after the reconnect" server))
      (should (equal (fpp-test--eventually
                      "the error after the reconnect"
                      (lambda () (let ((got (fpp-test--published server file)))
                                   (and (consp got) got))))
                     '("symbol nosuch is not defined"))))))

(defun fpp-test--link (directory)
  "A symbolic link to DIRECTORY, as the name of a directory."
  (let ((link (concat (directory-file-name directory) "-link")))
    (make-symbolic-link directory link)
    (file-name-as-directory link)))

(ert-deftest fpp-reconnect-keeps-the-server-when-the-configuration-is-new ()
  "macOS run of the close-out, D: `.fpp-lsp' written while the server runs
made another project of the same root, through a link (all of the default
`temporary-file-directory' there) and in a repository, so the buffer had no
server after `eglot-reconnect'."
  (dolist (directory (list #'identity #'fpp-test--link))
    (dolist (project (list (lambda (root) (cons 'transient root))
                           (lambda (root) (list 'vc 'Git root))
                           #'ignore))
      (let ((fpp-test--directory directory)
            (fpp-test--project project))
        (fpp-test--with-project `(("a.fpp" . ,fpp-test--model))
          (let ((before (eglot--current-project))
                (file (file-truename buffer-file-name)))
            (with-temp-file (expand-file-name ".fpp-lsp" root) (insert "scanWorkspace: true\n"))
            (should (equal (eglot--current-project) before))
            (eglot-reconnect server)
            (setq server (fpp-test--attached "the server after the reconnect" server))
            (should (equal (fpp-test--eventually
                            "the error after the reconnect"
                            (lambda () (let ((got (fpp-test--published server file)))
                                         (and (consp got) got))))
                           '("symbol nosuch is not defined")))))))))

(ert-deftest fpp-eglot-follows-a-configuration-that-moves-the-root ()
  "What the README says to do when `.fpp-lsp' is written above the root so
far, here the directory of the file: `M-x eglot' starts the server there."
  (dolist (directory (list #'identity #'fpp-test--link))
    (let ((fpp-test--directory directory)
          (fpp-test--project #'ignore))
      (fpp-test--with-project '(("below/a.fpp" . "constant a = 1\n"))
        (with-temp-file (expand-file-name ".fpp-lsp" root) (insert "scanWorkspace: true\n"))
        (cl-letf (((symbol-function 'y-or-n-p) (lambda (&rest _) t)))
          (call-interactively #'eglot))
        (setq server (fpp-test--attached "the server of the new root" server))
        (should (equal (project-root (eglot--project server)) (file-truename root)))))))

(ert-deftest fpp-mode-leaves-the-project-of-other-commands ()
  "Only Eglot is given the root of the server: `project-find-file' and the
like keep the repository, whose files are those that Git lists."
  (let ((project-find-functions (list (lambda (dir) (list 'vc 'Git dir)))))
    (with-temp-buffer
      (setq default-directory (file-name-as-directory temporary-file-directory))
      (fpp-mode)
      (should (eq (car (project-current)) 'vc))
      (should (equal (eglot--current-project)
                     (cons 'transient (file-truename default-directory)))))))

(ert-deftest fpp-mode-shows-the-diagnostics-of-a-file-opened-again ()
  "Flush-out review, area 5, finding 1: the server published the
diagnostics of a file only when they changed, so a file that was closed
and opened again had none.  The publication is counted from the close on."
  (fpp-test--with-project `(("b.fpp" . "module N {\n}\n") ("a.fpp" . ,fpp-test--model)
                            (".fpp-lsp" . "scanWorkspace: true\n"))
    (let* ((name (expand-file-name "a.fpp" root))
           (file (file-truename name))
           (process (jsonrpc--process server))
           (error-of (lambda ()
                       (let ((got (fpp-test--published server file)))
                         (and (consp got) got)))))
      (with-current-buffer (find-file-noselect name)
        (should (eq (eglot-current-server) server))
        (should (equal (fpp-test--eventually "the error of the model" error-of)
                       '("symbol nosuch is not defined")))
        (kill-buffer))
      ;; What is published from here on is for the file opened again
      (process-put process 'fpp-test-published
                   (assoc-delete-all file (process-get process 'fpp-test-published)))
      (with-current-buffer (find-file-noselect name)
        (should (eq (eglot-current-server) server))
        (should (equal (fpp-test--eventually "the error after opening again" error-of)
                       '("symbol nosuch is not defined")))
        (kill-buffer)))))

(ert-deftest fpp-mode-takes-the-directory-of-fpp-lsp-as-the-project ()
  "A project below the root of a repository is the root that eglot names.
Fourteenth review, finding 8, in this editor: the root was the repository,
where the server finds no `.fpp-lsp'."
  (let* ((repository (file-name-as-directory (make-temp-file "fpp-emacs-" t)))
         (project (file-name-as-directory (expand-file-name "project" repository)))
         (project-find-functions (list (lambda (_dir) (cons 'transient repository)))))
    (unwind-protect
        (progn
          (make-directory (expand-file-name "src" project) t)
          (with-temp-file (expand-file-name ".fpp-lsp" project) (insert "scanWorkspace: true\n"))
          (with-temp-file (expand-file-name "src/a.fpp" project) (insert fpp-test--model))
          (with-current-buffer (find-file-noselect (expand-file-name "src/a.fpp" project))
            (should (eq major-mode 'fpp-mode))
            (should (equal (file-truename (project-root (project-current)))
                           (file-truename project)))
            (kill-buffer)))
      (delete-directory repository t))))

(ert-deftest fpp-mode-has-one-project-through-a-link ()
  "A project reached through a symbolic link is the project of its true name.
Unit F review, area 5 F5: `xref' opens a definition by the true name of its
file, the root was then another string than through the link, and Eglot
started a second server."
  (let* ((top (file-name-as-directory (file-truename (make-temp-file "fpp-emacs-" t))))
         (real (file-name-as-directory (expand-file-name "real" top)))
         (link (file-name-as-directory (expand-file-name "link" top))))
    (unwind-protect
        (progn
          (make-directory (expand-file-name "src" real) t)
          (with-temp-file (expand-file-name ".fpp-lsp" real) (insert "scanWorkspace: true\n"))
          (with-temp-file (expand-file-name "src/a.fpp" real) (insert fpp-test--model))
          (make-symbolic-link (directory-file-name real) (directory-file-name link))
          (let ((through-link (fpp--project (expand-file-name "src/" link)))
                (by-true-name (fpp--project (expand-file-name "src/" real))))
            (should (equal through-link (cons 'transient real)))
            (should (equal through-link by-true-name)))
          ;; As Eglot asks, for the buffers of the two names of one file
          (let ((find-file-visit-truename nil)
                (project-find-functions nil)
                roots)
            (dolist (name (list link real))
              (with-current-buffer (find-file-noselect (expand-file-name "src/a.fpp" name))
                (should (eq major-mode 'fpp-mode))
                (push (project-root (project-current)) roots)
                (kill-buffer)))
            (should (equal roots (list real real)))))
      (delete-directory top t))))

(defun fpp-test--accept (label)
  "Accept the candidate LABEL of the completion of Eglot at point.
What `completion-at-point' does with a candidate that is chosen: the text
between the bounds that Eglot names is replaced by the candidate, and the
exit function of Eglot (which applies the edit of the server) is called."
  (pcase-let* ((`(,start ,end ,table . ,properties) (eglot-completion-at-point))
               (candidates (all-completions (buffer-substring-no-properties start end) table))
               (candidate (seq-find
                           (lambda (candidate)
                             (equal label (plist-get (get-text-property 0 'eglot--lsp-item candidate)
                                                     :label)))
                           candidates)))
    (unless candidate (error "`%s' is not offered: %S" label candidates))
    (delete-region start end)
    (insert candidate)
    (funcall (plist-get properties :exit-function) candidate 'finished)))

(ert-deftest fpp-mode-writes-the-name-of-an-accepted-completion ()
  "Seventeenth review, finding 3: what a client puts for a candidate
depends on what a word is to it, unless the server says what is replaced
\(`textEdit'). Each case types part of a use in a model that the reference
accepts (`fpp_lsp_server/tests/models/completion-insert'), accepts a
candidate of Eglot, and the text is the model."
  (let* ((model (expand-file-name "fpp_lsp_server/tests/models/completion-insert/"
                                  fpp-test--repository))
         (text (lambda (name)
                 (with-temp-buffer
                   (insert-file-contents (expand-file-name name model))
                   (buffer-string))))
         (whole (funcall text "b.fpp")))
    (fpp-test--with-project `(("b.fpp" . ,whole)
                              ("a.fpp" . ,(funcall text "a.fpp"))
                              ("fw.fpp" . ,(funcall text "fw.fpp"))
                              (".fpp-lsp" . "scanWorkspace: true\n"))
      ;; The use, what of it is typed, the candidate
      (pcase-dolist (`(,use ,typed ,label)
                     '(("constant x = $module.$constant" "constant x = $module.$c" "constant")
                       ("constant x = $module.$constant" "constant x = $module.c" "constant")
                       ("constant x = $module" "constant x = $m" "module")
                       ("constant z = $module.plain" "constant z = $module.p" "plain")))
        (erase-buffer)
        (insert whole)
        (goto-char (point-min))
        (search-forward use)
        (replace-match typed t t)
        (fpp-test--accept label)
        (should (equal (list typed label (buffer-string)) (list typed label whole)))))))

(ert-deftest fpp-mode-defines-one-command ()
  "The commands of the plugin, listed: a new one needs a test here."
  (let (commands)
    (mapatoms (lambda (symbol)
                (when (and (string-prefix-p "fpp-" (symbol-name symbol))
                           (not (string-prefix-p "fpp-test-" (symbol-name symbol)))
                           (commandp symbol))
                  (push symbol commands))))
    (should (equal commands '(fpp-mode)))))

(provide 'fpp-mode-test)

;;; fpp-mode-test.el ends here
