;;; lang-php.el --- PHP, Laravel and Blade -*- lexical-binding: t; -*-

;; Built-in php-ts-mode (Emacs 30) for .php. Blade templates use web-mode
;; (see `my/web-mode-patterns' in lang-web.el).
(when (treesit-language-available-p 'php)
  (add-to-list 'auto-mode-alist '("\\.php\\'" . php-ts-mode))
  (my/prefer-web-mode))

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '((php-mode php-ts-mode) . ("intelephense" "--stdio"))))
(add-hook 'php-ts-mode-hook (my/eglot-ensure-if "intelephense"))

;; Formatting: Laravel Pint for PHP, blade-formatter for Blade.
(defun my/pint-command ()
  "Return the project's Pint (vendor/bin, else global) and its config flag."
  (let* ((root (or (locate-dominating-file default-directory "composer.json")
                   default-directory))
         (local (expand-file-name "vendor/bin/pint" root))
         (config (expand-file-name "pint.json" root)))
    `(,(if (file-executable-p local) local "pint")
      ,@(when (file-exists-p config) (list (concat "--config=" config))))))

(with-eval-after-load 'apheleia-formatters
  (setf (alist-get 'pint apheleia-formatters)
        '((my/pint-command) "-" "--stdin-filename" filepath))
  (setf (alist-get 'blade-formatter apheleia-formatters)
        '("blade-formatter" "--stdin"))
  (setf (alist-get 'php-ts-mode apheleia-mode-alist) 'pint)
  ;; Regex entries earlier in the list take precedence over major modes.
  (add-to-list 'apheleia-mode-alist '("\\.blade\\.php\\'" . blade-formatter)))

(provide 'lang-php)
;;; lang-php.el ends here
