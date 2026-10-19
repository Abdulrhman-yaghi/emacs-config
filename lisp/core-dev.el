;;; core-dev.el --- Shared programming tools -*- lexical-binding: t; -*-

;; Language servers enable definitions, diagnostics and smarter completion.
;; Use Eglot 1.24+ from GNU ELPA instead of Emacs 30's 1.17: it adds pull
;; diagnostics, which TypeScript 7's server (`tsc --lsp') relies on.
(unless (package-installed-p 'eglot '(1 24))
  (let ((package-install-upgrade-built-in t))
    (package-refresh-contents)
    (package-install 'eglot)))
(use-package eglot
  :ensure nil
  :bind (:map eglot-mode-map
         ("C-c e" . eglot-rename)
         ("C-c a" . eglot-code-actions)
         ("C-c o" . eglot-code-action-organize-imports)
         ("C-c h" . eldoc-doc-buffer))
  :custom
  (eglot-autoshutdown t)                ; stop servers with their last buffer
  (eglot-extend-to-xref t)              ; keep jumped-to library files managed
  (eglot-events-buffer-config '(:size 0 :format full))) ; no event logging

(defun my/eglot-ensure-if (&rest programs)
  "Return a hook function that starts Eglot when one of PROGRAMS is installed."
  (lambda ()
    (when (seq-some #'executable-find programs)
      (eglot-ensure))))

;; Automatically enable error checking in programming buffers.
(use-package flymake
  :ensure nil
  :hook (prog-mode . flymake-mode)
  :bind (:map flymake-mode-map
         ("M-n" . flymake-goto-next-error)
         ("M-p" . flymake-goto-prev-error)))

;; Format on save with external formatters (clang-format, prettier, ...).
;; Formatters per mode are set in the lang-*.el files.
(use-package apheleia
  :init (apheleia-global-mode 1)
  :bind (("C-c f" . apheleia-format-buffer)))

;; Compilation: run from the project root, follow output, render colors.
(setq compilation-scroll-output 'first-error
      compilation-ask-about-save nil)
(add-hook 'compilation-filter-hook #'ansi-color-compilation-filter)
(global-set-key (kbd "C-c c") #'project-compile)
(global-set-key (kbd "C-c C") #'recompile)

;; Debugging through the Debug Adapter Protocol (adapters set in lang-*.el).
(use-package dape
  :bind (("<f5>" . dape)
         ("S-<f5>" . dape-quit)
         ("<f9>" . dape-breakpoint-toggle)
         ("<f10>" . dape-next)
         ("<f11>" . dape-step-in)
         ("S-<f11>" . dape-step-out))
  :custom
  (dape-buffer-window-arrangement 'right)
  :config
  ;; Save buffers before starting a session; show breakpoints in the margin.
  (add-hook 'dape-start-hook (lambda () (save-some-buffers t t)))
  (dape-breakpoint-global-mode 1))

;; Terminal
(use-package vterm
  :commands vterm
  :custom
  (vterm-always-compile-module t)
  (vterm-max-scrollback 10000))

(defun my/project-vterm ()
  "Open a vterm in the current project's root (or `default-directory')."
  (interactive)
  (let* ((project (project-current))
         (default-directory (if project (project-root project) default-directory)))
    (vterm (format "*vterm %s*"
                   (file-name-nondirectory (directory-file-name default-directory))))))

;; Git interface
(use-package magit :bind (("C-c g" . magit-status)))

;; Projects and navigation
(global-set-key (kbd "C-c p") #'project-find-file)
(global-set-key (kbd "C-c t") #'my/project-vterm)
(global-set-key (kbd "<f12>") #'xref-find-definitions)
(global-set-key (kbd "S-<f12>") #'xref-find-references)
(global-set-key (kbd "M-<left>") #'xref-go-back)

(provide 'core-dev)
;;; core-dev.el ends here
