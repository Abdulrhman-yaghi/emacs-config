;;; lang-php.el --- PHP and Laravel -*- lexical-binding: t; -*-

(use-package php-mode :mode "\\.php\\'")

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs '(php-mode . ("intelephense" "--stdio"))))
(add-hook 'php-mode-hook (my/eglot-ensure-if "intelephense"))

(provide 'lang-php)
;;; lang-php.el ends here
