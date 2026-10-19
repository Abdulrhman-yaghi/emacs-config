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

;; Keep backups out of project directories.
(let ((dir (expand-file-name "backups/" user-emacs-directory)))
  (make-directory dir t)
  (setq backup-directory-alist `(("." . ,dir))))

;; Discoverable shortcuts.
(use-package which-key :init (which-key-mode 1))

(provide 'core-defaults)
;;; core-defaults.el ends here
