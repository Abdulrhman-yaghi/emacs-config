;;; core-treesit.el --- Tree-sitter grammars and mode remapping -*- lexical-binding: t; -*-

;; Grammars come from Fedora (libtree-sitter-* packages in /usr/lib64).
;; Those that are too new for Emacs 30's font-lock queries are pinned here and
;; built into ~/.emacs.d/tree-sitter/, which is searched before system paths.
;; (Re)build them with M-x my/treesit-install-grammars.
(setq treesit-language-source-alist
      '((cmake "https://github.com/uyha/tree-sitter-cmake" "v0.4.1")
        ;; Same revision `php-ts-mode' pins in Emacs 30.
        (php "https://github.com/tree-sitter/tree-sitter-php" "v0.23.11" "php/src")))

(defun my/treesit-install-grammars ()
  "Build the pinned grammars in `treesit-language-source-alist'."
  (interactive)
  (dolist (lang (mapcar #'car treesit-language-source-alist))
    (message "Installing tree-sitter grammar: %s" lang)
    (treesit-install-language-grammar lang)))

(defun my/treesit-remap (mode ts-mode lang)
  "Use TS-MODE instead of MODE when the grammar for LANG is installed."
  (when (treesit-language-available-p lang)
    (add-to-list 'major-mode-remap-alist (cons mode ts-mode))))

;; Maximum syntax highlighting detail.
(setq treesit-font-lock-level 4)

(provide 'core-treesit)
;;; core-treesit.el ends here
