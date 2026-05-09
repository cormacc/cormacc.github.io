;;; publish.el --- Batch ox-hugo export driver -*- lexical-binding: t -*-
;;
;; Run from the repository root:
;;
;;   emacs --batch --quick --load publish.el
;;
;; The script installs `ox-hugo' into a project-local package store
;; (./.elpa) so it never touches the contributor's personal Emacs config,
;; then walks every .org file under ./content-org/ and exports it to
;; Hugo-compatible Markdown under ./content/.
;;
;; Files in `content-org/' that contain a top-level subtree with
;; `:EXPORT_FILE_NAME:' properties are exported as one .md per subtree.
;; Files that declare a file-level `#+EXPORT_FILE_NAME:' keyword are
;; exported as a single .md (used for static pages like /about, /music).
;; `org-hugo-export-wim-to-md' figures out which mode applies per file.

;;; Code:

(require 'package)

(let ((default-directory (file-name-directory (or load-file-name buffer-file-name))))
  (setq package-user-dir (expand-file-name ".elpa" default-directory))
  (setq package-archives
        '(("gnu"   . "https://elpa.gnu.org/packages/")
          ("melpa" . "https://melpa.org/packages/")))
  (package-initialize)
  (unless (package-installed-p 'ox-hugo)
    (package-refresh-contents)
    (package-install 'ox-hugo))
  (require 'ox-hugo)

  ;; Don't prompt for org-babel evaluation in batch mode.
  (setq org-confirm-babel-evaluate nil)

  ;; Don't *re-evaluate* babel blocks on export. Existing `#+RESULTS:'
  ;; blocks in the source file are used verbatim, which keeps builds
  ;; deterministic and avoids needing language toolchains in CI.
  ;; Authors should evaluate (`C-c C-c') interactively before committing.
  (setq org-export-use-babel nil)

  ;; Load language back-ends used by interactive `C-c C-c' evaluation.
  ;; Not strictly needed in --batch mode (because `org-export-use-babel'
  ;; is nil above), but harmless and a reminder of which languages this
  ;; site uses. Add more as new languages appear in posts.
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((emacs-lisp . t)
     (python     . t)
     (shell      . t)))

  (let ((sources (directory-files-recursively "content-org" "\\.org\\'")))
    (message "publish.el: exporting %d org file(s)" (length sources))
    (dolist (file sources)
      (message "  -> %s" file)
      (with-current-buffer (find-file-noselect file)
        ;; First arg `:all-subtrees' makes ox-hugo export every valid
        ;; subtree in subtree-mode files, and falls back to file-level
        ;; export when the file declares `#+EXPORT_FILE_NAME:'.
        (org-hugo-export-wim-to-md :all-subtrees nil nil)))
    (message "publish.el: done")))

;;; publish.el ends here
