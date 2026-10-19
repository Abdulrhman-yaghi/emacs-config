;;; core-ui.el --- Appearance -*- lexical-binding: t; -*-

;; Dark blue theme
(use-package doom-themes
  :demand t
  :config
  (mapc #'disable-theme custom-enabled-themes)
  (load-theme 'doom-tokyo-night t))

;; Cleaner status bar
(use-package doom-modeline
  :hook (after-init . doom-modeline-mode)
  :custom
  (doom-modeline-height 30)
  (doom-modeline-icon nil))

;; Comfortable font size and spacing (also applies to emacsclient frames).
(add-to-list 'default-frame-alist '(font . "DejaVu Sans Mono-12"))
(setq-default line-spacing 0.15)
(setq frame-title-format '("%b — Emacs"))
(menu-bar-mode -1)

(global-tab-line-mode 1)

;; File sidebar; F8 toggles it.
(use-package treemacs
  :bind (("<f8>" . treemacs))
  :config
  (setq treemacs-width 30)
  (treemacs-follow-mode 1)
  (treemacs-filewatch-mode 1)
  ;; Simple sidebar icons without extra fonts
  (treemacs-load-theme "Default"))

(provide 'core-ui)
;;; core-ui.el ends here
