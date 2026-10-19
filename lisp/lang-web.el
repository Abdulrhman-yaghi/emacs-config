;;; lang-web.el --- HTML, CSS, Tailwind, JS/TS, JSON and YAML -*- lexical-binding: t; -*-

;; Mixed HTML/templates: HTML and Blade files open in web-mode.
(use-package web-mode
  :custom (web-mode-markup-indent-offset 2)
          (web-mode-code-indent-offset 4)
          (web-mode-css-indent-offset 2)
          (web-mode-enable-current-element-highlight t))

(defvar my/web-mode-patterns '("\\.html?\\'" "\\.blade\\.php\\'")
  "File name patterns that always open in `web-mode'.")

(defun my/prefer-web-mode ()
  "Move `my/web-mode-patterns' to the front of `auto-mode-alist'."
  (dolist (re my/web-mode-patterns)
    (setq auto-mode-alist
          (cons (cons re 'web-mode) (assoc-delete-all re auto-mode-alist)))))
(my/prefer-web-mode)
;; html-ts-mode and php-ts-mode add their own entries when loaded.
(with-eval-after-load 'html-ts-mode (my/prefer-web-mode))
(with-eval-after-load 'php-ts-mode (my/prefer-web-mode))

;; Tree-sitter modes (grammars from Fedora, see core-treesit.el).
(my/treesit-remap 'css-mode 'css-ts-mode 'css)
(my/treesit-remap 'js-mode 'js-ts-mode 'javascript)
(my/treesit-remap 'js-json-mode 'json-ts-mode 'json)
(when (treesit-language-available-p 'typescript)
  (add-to-list 'auto-mode-alist '("\\.[cm]?ts\\'" . typescript-ts-mode)))
(when (treesit-language-available-p 'tsx)
  (add-to-list 'auto-mode-alist '("\\.tsx\\'" . tsx-ts-mode)))
(when (treesit-language-available-p 'yaml)
  (add-to-list 'auto-mode-alist '("\\.ya?ml\\'" . yaml-ts-mode)))
(setq js-indent-level 2
      typescript-ts-mode-indent-offset 2
      css-indent-offset 2)

;; JS/TS: TypeScript 7+ ships its own server (`tsc --lsp'); older TypeScript
;; needs typescript-language-server. A project's node_modules wins.
(defun my/typescript-contact (&optional _interactive)
  "Return the Eglot contact for the TypeScript version in use."
  (let* ((root (locate-dominating-file default-directory "node_modules/.bin/tsc"))
         (tsc (if root
                  (expand-file-name "node_modules/.bin/tsc" root)
                (executable-find "tsc")))
         (version (and tsc (ignore-errors (car (process-lines tsc "--version"))))))
    (if (and version
             (string-match "Version \\([0-9]+\\)" version)
             (>= (string-to-number (match-string 1 version)) 7))
        (list tsc "--lsp" "--stdio")
      '("typescript-language-server" "--stdio"))))

;; Tailwind runs next to the HTML/CSS servers through `rass'
;; (rassumfrassum), which merges several servers into one.
(defun my/with-tailwind (&rest server)
  "Return an Eglot contact for SERVER, adding Tailwind via rass if installed."
  (if (and (executable-find "rass")
           (executable-find "tailwindcss-language-server"))
      `("rass" "--" ,@server "--" "tailwindcss-language-server" "--stdio")
    server))

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '(((js-mode :language-id "javascript")
                  (js-ts-mode :language-id "javascript")
                  (typescript-ts-mode :language-id "typescript")
                  (tsx-ts-mode :language-id "typescriptreact"))
                 . my/typescript-contact))
  (add-to-list 'eglot-server-programs
               `((web-mode :language-id "html")
                 . ,(lambda (&optional _interactive)
                      (my/with-tailwind "vscode-html-language-server" "--stdio"))))
  (add-to-list 'eglot-server-programs
               `((css-mode css-ts-mode)
                 . ,(lambda (&optional _interactive)
                      (my/with-tailwind "vscode-css-language-server" "--stdio")))))

(dolist (hook '(js-ts-mode-hook typescript-ts-mode-hook tsx-ts-mode-hook))
  (add-hook hook (my/eglot-ensure-if "tsc" "typescript-language-server")))
(add-hook 'css-ts-mode-hook (my/eglot-ensure-if "vscode-css-language-server"))
(add-hook 'web-mode-hook (my/eglot-ensure-if "vscode-html-language-server"))

;; Formatting: apheleia's defaults already use prettier (the project's
;; node_modules/.bin/prettier when present) for these modes.

(provide 'lang-web)
;;; lang-web.el ends here
