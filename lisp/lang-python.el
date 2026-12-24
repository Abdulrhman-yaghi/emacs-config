;;; lang-python.el --- Python and Django -*- lexical-binding: t; -*-

(my/treesit-remap 'python-mode 'python-ts-mode 'python)

;; Pyright for types and navigation, plus Ruff's linter when rass can merge
;; the two servers.
(defun my/python-contact (&optional _interactive)
  "Return the Eglot contact for Python buffers."
  (if (and (executable-find "rass") (executable-find "ruff"))
      '("rass" "--" "pyright-langserver" "--stdio" "--" "ruff" "server")
    '("pyright-langserver" "--stdio")))
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode) . my/python-contact)))
(add-hook 'python-ts-mode-hook (my/eglot-ensure-if "pyright-langserver"))

;; Eglot calls this from the project root to fetch server settings; point
;; Pyright at the project's virtualenv. A .dir-locals.el value still wins.
(defun my/eglot-workspace-config (_server)
  "Return per-project settings for the server being configured."
  (when (memq major-mode '(python-mode python-ts-mode))
    (when-let* ((venv (seq-find #'file-directory-p '(".venv" "venv"))))
      `(:python (:pythonPath ,(expand-file-name "bin/python" venv))))))
(setq-default eglot-workspace-configuration #'my/eglot-workspace-config)

;; C-F5 runs the file, like VS Code's Run button: from the project root, with
;; the project's virtualenv when there is one. The output buffer accepts
;; typing, so input() works.
(defun my/python-run-file ()
  "Save and run the current Python file."
  (interactive)
  (save-buffer)
  (let* ((project (project-current))
         (default-directory (if project (project-root project) default-directory))
         (venv (seq-find #'file-directory-p '(".venv" "venv")))
         (python (if venv
                     (expand-file-name "bin/python" venv)
                   (or (executable-find "python3") "python"))))
    (compile (format "%s -u %s" (shell-quote-argument python)
                     (shell-quote-argument (file-relative-name buffer-file-name)))
             t)))
(with-eval-after-load 'python
  (keymap-set python-base-mode-map "C-<f5>" #'my/python-run-file))

;; Format with Ruff (replaces apheleia's default, black).
(with-eval-after-load 'apheleia-formatters
  (setf (alist-get 'python-ts-mode apheleia-mode-alist) 'ruff
        (alist-get 'python-mode apheleia-mode-alist) 'ruff))

;; Django templates: web-mode's django engine for templates/*.html, and no
;; prettier on save (it mangles {% %} tags).
(with-eval-after-load 'web-mode
  (add-to-list 'web-mode-engines-alist '("django" . "/templates/.*\\.html\\'")))
(defun my/django-template-p ()
  "Return non-nil in a Django template buffer."
  (and (derived-mode-p 'web-mode)
       (equal (bound-and-true-p web-mode-engine) "django")))
(add-hook 'apheleia-inhibit-functions #'my/django-template-p)

(provide 'lang-python)
;;; lang-python.el ends here
