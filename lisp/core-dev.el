;;; core-dev.el --- Shared programming tools -*- lexical-binding: t; -*-

;; Language servers enable definitions, diagnostics and smarter completion.
(use-package eglot
  :ensure nil
  :bind (("C-c e" . eglot-rename)
         ("C-c f" . eglot-format-buffer)))

(defun my/eglot-ensure-if (program)
  "Return a hook function that starts Eglot when PROGRAM is installed."
  (lambda ()
    (when (executable-find program)
      (eglot-ensure))))

;; Automatically enable error checking in programming buffers.
(add-hook 'prog-mode-hook #'flymake-mode)

;; Git interface
(use-package magit :bind (("C-c g" . magit-status)))

;; Projects and navigation
(global-set-key (kbd "C-c p") #'project-find-file)
(global-set-key (kbd "C-c t") #'project-eshell)
(global-set-key (kbd "<f12>") #'xref-find-definitions)
(global-set-key (kbd "M-<left>") #'xref-go-back)

(provide 'core-dev)
;;; core-dev.el ends here
