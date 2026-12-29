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

;;; Against the server

(defconst fpp-test--repository
  (expand-file-name "../../../" (file-name-directory (or load-file-name buffer-file-name)))
  "The root of the repository.")

(defun fpp-test--server ()
  "The server to test with; an error when there is none."
  (or (seq-find #'file-executable-p
                (delq nil (list (getenv "FPP_LSP_SERVER")
                                (expand-file-name "target/release/fpp_lsp_server" fpp-test--repository)
                                (expand-file-name "target/debug/fpp_lsp_server" fpp-test--repository))))
      (error "No fpp_lsp_server: build it or set $FPP_LSP_SERVER")))

(defun fpp-test--eventually (what probe)
  "Wait until PROBE returns non-nil and return that; WHAT names it."
  (let ((deadline (+ (float-time) 60)) value)
    (while (and (not (setq value (funcall probe))) (< (float-time) deadline))
      (accept-process-output nil 0.1))
    (or value (error "Timed out waiting for %s" what))))

(defun fpp-test--published (server file)
  "The messages of the diagnostics that SERVER last published for FILE.
The symbol `none' before it published any."
  (let ((entry (assoc file (process-get (jsonrpc--process server) 'fpp-test-published))))
    (if entry (cdr entry) 'none)))

(defmacro fpp-test--with-project (files &rest body)
  "Run BODY in a project of FILES (name . text) with the server attached.
BODY sees `root', and `server' for the buffer of the first file, current."
  (declare (indent 1))
  `(let* ((root (file-name-as-directory (make-temp-file "fpp-emacs-" t)))
          (fpp-lsp-server-path (fpp-test--server))
          (eglot-autoshutdown t)
          (eglot-sync-connect 30)
          (eglot-connect-timeout 30)
          (project-find-functions (list (lambda (_dir) (cons 'transient root))))
          server)
     (unwind-protect
         (progn
           (pcase-dolist (`(,name . ,text) ,files)
             (with-temp-file (expand-file-name name root) (insert text)))
           (with-current-buffer (find-file-noselect (expand-file-name (caar ,files) root))
             (should (eq major-mode 'fpp-mode))
             ;; What `M-x eglot' does, without its questions
             (apply #'eglot--connect (eglot--guess-contact))
             (setq server (eglot-current-server))
             (should server)
             ,@body))
       (ignore-errors (when server (eglot-shutdown server nil 5)))
       (delete-directory root t))))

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
    (setq server (eglot-current-server))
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
      (setq server (eglot-current-server))
      (should (equal (fpp-test--eventually
                      "the error after the reconnect"
                      (lambda () (let ((got (fpp-test--published server file)))
                                   (and (consp got) got))))
                     '("symbol nosuch is not defined"))))))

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
