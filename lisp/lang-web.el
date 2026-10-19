;;; lang-web.el --- HTML, Blade, JavaScript and TypeScript -*- lexical-binding: t; -*-

(use-package web-mode
  :mode (("\\.blade\\.php\\'" . web-mode)
         ("\\.html\\'" . web-mode))
  :custom (web-mode-markup-indent-offset 2)
          (web-mode-code-indent-offset 4)
          (web-mode-css-indent-offset 2))
(use-package typescript-mode :mode "\\.ts\\'")

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '((js-mode js-ts-mode typescript-mode typescript-ts-mode)
                 . ("typescript-language-server" "--stdio"))))
(dolist (hook '(js-mode-hook js-ts-mode-hook
                typescript-mode-hook typescript-ts-mode-hook))
  (add-hook hook (my/eglot-ensure-if "typescript-language-server")))

(provide 'lang-web)
;;; lang-web.el ends here
