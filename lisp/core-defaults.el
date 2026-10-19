;;; core-defaults.el --- Editing defaults -*- lexical-binding: t; -*-

(setq use-short-answers t
      ring-bell-function #'ignore)
(setq-default indent-tabs-mode nil
              tab-width 4)

(column-number-mode 1)
(show-paren-mode 1)
(electric-pair-mode 1)
(save-place-mode 1)
(savehist-mode 1)
(recentf-mode 1)

;; Relative line numbers and current-line highlight in code.
(setq display-line-numbers-type 'relative)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'prog-mode-hook #'hl-line-mode)

;; Keep backups, autosaves and lockfiles out of project directories.
(let ((dir (expand-file-name "backups/" user-emacs-directory)))
  (make-directory dir t)
  (setq backup-directory-alist `(("." . ,dir))
        backup-by-copying t
        delete-old-versions t
        version-control t
        kept-new-versions 5))
(let ((dir (expand-file-name "autosaves/" user-emacs-directory)))
  (make-directory dir t)
  (setq auto-save-file-name-transforms `((".*" ,dir t))
        auto-save-list-file-prefix (expand-file-name ".saves-" dir)))
(setq create-lockfiles nil)

;; Smoother scrolling: move line by line and keep context around point.
(setq scroll-conservatively 101
      scroll-margin 4
      scroll-preserve-screen-position t
      fast-but-imprecise-scrolling t)
(pixel-scroll-precision-mode 1)          ; no-op in terminals

;; Reload files changed on disk (git checkouts, formatters, builds).
(setq global-auto-revert-non-file-buffers t
      auto-revert-verbose nil)
(global-auto-revert-mode 1)

(delete-selection-mode 1)
(setq require-final-newline t
      vc-follow-symlinks t
      save-interprogram-paste-before-kill t
      kill-do-not-save-duplicates t
      ;; Language servers send large responses; read them in bigger chunks.
      read-process-output-max (* 1024 1024)
      native-comp-async-report-warnings-errors 'silent)

;; Discoverable shortcuts.
(use-package which-key :init (which-key-mode 1))

(provide 'core-defaults)
;;; core-defaults.el ends here
