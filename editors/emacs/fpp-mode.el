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

(defun fpp--project (dir)
  "The project of DIR: the nearest directory at or above it with `.fpp-lsp'.
The server reads `.fpp-lsp' at the root that eglot names, which is otherwise
the root of the repository."
  (let ((root (locate-dominating-file dir ".fpp-lsp")))
    (and root (cons 'transient (expand-file-name root)))))

;;;###autoload
(define-derived-mode fpp-mode prog-mode "FPP"
  "Major mode for editing F Prime Prime (FPP) files."
  (setq-local comment-start "# ")
  (setq-local comment-end "")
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
