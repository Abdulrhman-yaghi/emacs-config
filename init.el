;;; init.el --- Laravel and JavaScript starter IDE -*- lexical-binding: t; -*-
;; Requires Emacs 29.1+. First startup downloads packages.
(when (version< emacs-version "29.1")
  (error "This configuration requires Emacs 29.1 or newer"))

(require 'package)
(setq package-archives '(("gnu" . "https://elpa.gnu.org/packages/")
                         ("nongnu" . "https://elpa.nongnu.org/nongnu/")
                         ("melpa" . "https://melpa.org/packages/")))

(require 'use-package)
(setq use-package-always-ensure t)
(unless package-archive-contents (package-refresh-contents))

;; Appearance and editing
;; Dark blue theme
(use-package doom-themes
  :config
  (mapc #'disable-theme custom-enabled-themes)
  (load-theme 'doom-tokyo-night t))

;; Cleaner status bar
(use-package doom-modeline
  :init
  (doom-modeline-mode 1)
  :custom
  (doom-modeline-height 30)
  (doom-modeline-icon nil))
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(setq inhibit-startup-screen t
      use-short-answers t
      ring-bell-function #'ignore
      indent-tabs-mode nil)
(setq-default indent-tabs-mode nil tab-width 4)
(global-tab-line-mode 1)
(column-number-mode 1)
(show-paren-mode 1)
(electric-pair-mode 1)
(save-place-mode 1)
(savehist-mode 1)
(recentf-mode 1)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'prog-mode-hook #'hl-line-mode)
;; Keep backups out of project directories.
(let ((dir (expand-file-name "backups/" user-emacs-directory)))
  (make-directory dir t)
  (setq backup-directory-alist `(("." . ,dir))))

;; Searchable file/command picker
(use-package vertico :init (vertico-mode 1))
(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))
(use-package marginalia :init (marginalia-mode 1))
(use-package consult
  :bind (("C-c s" . consult-ripgrep)
         ("C-c b" . consult-buffer)
         ("C-c r" . consult-recent-file)
         ("C-c l" . consult-line)))

;; File sidebar; F8 toggles it.
(use-package treemacs
  :bind (("<f8>" . treemacs))
  :config
  (setq treemacs-width 30)
  (treemacs-follow-mode 1)
  (treemacs-filewatch-mode 1))

;; Popup autocomplete in graphical Emacs.
(use-package corfu
  :custom (corfu-auto t) (corfu-auto-delay 0.2) (corfu-auto-prefix 2)
  :init (global-corfu-mode 1))

;; Language modes
(use-package php-mode :mode "\\.php\\'")
(use-package web-mode
  :mode (("\\.blade\\.php\\'" . web-mode)
         ("\\.html\\'" . web-mode))
  :custom (web-mode-markup-indent-offset 2)
          (web-mode-code-indent-offset 4)
          (web-mode-css-indent-offset 2))
(use-package typescript-mode :mode "\\.ts\\'")

;; Language servers enable definitions, diagnostics and smarter completion.
(require 'eglot)
(add-to-list 'eglot-server-programs '(php-mode . ("intelephense" "--stdio")))
(add-to-list 'eglot-server-programs
             '((js-mode js-ts-mode typescript-mode typescript-ts-mode)
               . ("typescript-language-server" "--stdio")))
(defun my-start-language-server ()
  "Start Eglot only when the required server is installed."
  (when (executable-find
         (if (derived-mode-p 'php-mode) "intelephense"
           "typescript-language-server"))
    (eglot-ensure)))
(dolist (hook '(php-mode-hook js-mode-hook js-ts-mode-hook
               typescript-mode-hook typescript-ts-mode-hook))
  (add-hook hook #'my-start-language-server))

;; Git interface and discoverable shortcuts
(use-package magit :bind (("C-c g" . magit-status)))
(use-package which-key :init (which-key-mode 1))
(require 'project)
(global-set-key (kbd "C-c p") #'project-find-file)
(global-set-key (kbd "C-c t") #'project-eshell)
(global-set-key (kbd "C-c e") #'eglot-rename)
(global-set-key (kbd "C-c f") #'eglot-format-buffer)
(global-set-key (kbd "<f12>") #'xref-find-definitions)
(global-set-key (kbd "M-<left>") #'xref-go-back)
;;; init.el ends here
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(@ consult corfu doom-modeline doom-themes magit marginalia orderless
       php-mode treemacs typescript-mode vertico web-mode)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

 ;; Comfortable font size and spacing
(when (display-graphic-p)
  (set-face-attribute 'default nil
                      :family "DejaVu Sans Mono"
                      :height 120))

(setq-default line-spacing 0.15)

;; Cleaner interface
(menu-bar-mode -1)
(scroll-bar-mode -1)
(setq frame-title-format '("%b — Emacs"))

;; Relative line numbers in code
(setq display-line-numbers-type 'relative)

;; Simple sidebar icons without extra fonts
(with-eval-after-load 'treemacs
  (treemacs-load-theme "Default"))

;; Automatically enable error checking in programming buffers.
(add-hook 'prog-mode-hook #'flymake-mode)


(require 'package)

(add-to-list 'package-archives
             '("melpa" . "https://melpa.org/packages/") t)

(package-initialize)
