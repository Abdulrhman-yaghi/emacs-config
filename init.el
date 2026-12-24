;;; init.el --- Web and C++ development setup -*- lexical-binding: t; -*-
;; Requires Emacs 30.1+ (built-in eglot, tree-sitter modes and which-key).
(when (version< emacs-version "30.1")
  (error "This configuration requires Emacs 30.1 or newer"))

(add-hook 'emacs-startup-hook
          (lambda () (setq gc-cons-threshold (* 16 1024 1024))))

;; package.el activates installed packages before this file runs. Archives
;; are only downloaded when a package is missing (`use-package-always-ensure').
(require 'package)
(setq package-archives '(("gnu" . "https://elpa.gnu.org/packages/")
                         ("nongnu" . "https://elpa.nongnu.org/nongnu/")
                         ("melpa" . "https://melpa.org/packages/")))
(require 'use-package)
(setq use-package-always-ensure t)

;; Keep Custom's generated settings out of this file.
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror 'nomessage)

(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))
(require 'core-defaults)
(require 'core-ui)
(require 'core-completion)
(require 'core-treesit)
(require 'core-dev)
(require 'lang-cpp)
(require 'lang-web)
(require 'lang-php)
(require 'lang-python)
(require 'lang-sql)
(require 'core-vscode)                  ; last, so its keys win
;;; init.el ends here
