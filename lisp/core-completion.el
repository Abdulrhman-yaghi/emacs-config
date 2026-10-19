;;; core-completion.el --- Minibuffer and in-buffer completion -*- lexical-binding: t; -*-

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

;; Popup autocomplete in graphical Emacs.
(use-package corfu
  :custom (corfu-auto t) (corfu-auto-delay 0.2) (corfu-auto-prefix 2)
  :init (global-corfu-mode 1))

(provide 'core-completion)
;;; core-completion.el ends here
