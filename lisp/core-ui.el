;;; core-ui.el --- Appearance -*- lexical-binding: t; -*-

;; Gruber Darker: dark theme with yellow and green accents. (The previous
;; theme, doom-tokyo-night, is still installed: M-x load-theme to try it.)
(use-package gruber-darker-theme
  :demand t
  :config
  (mapc #'disable-theme custom-enabled-themes)
  (load-theme 'gruber-darker t))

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
  ;; Show only the current project.el project, switching with the buffer, so
  ;; projects never have to be added to the workspace by hand.
  (treemacs-project-follow-mode 1)
  (treemacs-filewatch-mode 1)
  ;; Simple sidebar icons without extra fonts
  (treemacs-load-theme "Default"))

;; Open the sidebar when switching projects (C-x p p).
(defun my/treemacs-show-project (&rest _)
  "Show the current project in treemacs, keeping focus in this window."
  (save-selected-window (treemacs-add-and-display-current-project-exclusively)))
(advice-add 'project-switch-project :after #'my/treemacs-show-project)

(provide 'core-ui)
;;; core-ui.el ends here
