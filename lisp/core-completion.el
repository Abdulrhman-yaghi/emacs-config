;;; core-completion.el --- Minibuffer and in-buffer completion -*- lexical-binding: t; -*-

;; Searchable file/command picker
(use-package vertico
  :init (vertico-mode 1)
  :custom (vertico-cycle t))
;; Backspace in `find-file' deletes a whole directory component.
(use-package vertico-directory
  :ensure nil
  :after vertico
  :bind (:map vertico-map ("DEL" . vertico-directory-delete-char)))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles basic partial-completion)))))
(use-package marginalia :init (marginalia-mode 1))

(use-package consult
  :bind (("C-c s" . consult-ripgrep)
         ("C-c b" . consult-buffer)
         ("C-c r" . consult-recent-file)
         ("C-c l" . consult-line)
         ("C-c i" . consult-imenu)
         ("C-c !" . consult-flymake)
         ("C-x b" . consult-buffer)
         ("C-x p b" . consult-project-buffer)
         ("M-y" . consult-yank-pop)
         ("M-g g" . consult-goto-line))
  :init
  ;; Show xref results (definitions, references) in a consult picker.
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref))

;; Context actions on the thing at point or the current candidate.
(use-package embark
  :bind (("C-." . embark-act)
         ("C-;" . embark-dwim)
         ("C-h B" . embark-bindings))
  :init (setq prefix-help-command #'embark-prefix-help-command))
(use-package embark-consult
  :hook (embark-collect-mode . consult-preview-at-point-mode))

;; Popup autocomplete in graphical Emacs.
(use-package corfu
  :custom (corfu-auto t) (corfu-auto-delay 0.2) (corfu-auto-prefix 2)
          (corfu-cycle t)
          (corfu-popupinfo-delay '(0.5 . 0.2))
  :init
  (global-corfu-mode 1)
  (corfu-popupinfo-mode 1))               ; docs next to the candidate
(setq tab-always-indent 'complete)

;; Extra completion sources: file paths and words from open buffers.
(use-package cape
  :init
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-dabbrev 90))

(provide 'core-completion)
;;; core-completion.el ends here
