;;; core-vscode.el --- VS Code-style keys and folder workflow -*- lexical-binding: t; -*-

;; Run `emacs .' (or `emacs ~/code/my-project') to open a folder like VS
;; Code does: the file tree on the left, C-p to open files, C-S-f to search.
;; M-x my/vscode-keys (or C-c ?) lists every VS Code key below next to the
;; Emacs-native key for the same thing, for learning the Emacs way over time.

;;; Opening a folder

;; project.el only knows folders under version control. The folder Emacs was
;; started on counts as a project as well, so plain folders of scripts work
;; too. A git repository rooted at that folder still uses git (which honours
;; .gitignore); a folder inside a bigger repository shows just that folder.
(defvar my/workspace-root nil
  "Folder given on the command line, or nil.")

(cl-defmethod project-root ((project (head my-workspace)))
  (cdr project))

(cl-defmethod project-ignores ((_project (head my-workspace)) dir)
  "Skip virtualenvs and caches, which git repositories usually ignore."
  (append '(".venv/" "venv/" "__pycache__/" ".mypy_cache/" ".pytest_cache/"
            ".ruff_cache/" "node_modules/" "*.pyc")
          (cl-call-next-method)))

(defun my/project-try-workspace (dir)
  "Return the startup folder as a project when DIR is inside it."
  (when (and my/workspace-root (file-in-directory-p dir my/workspace-root))
    (let ((vc (project-try-vc dir)))
      (if (and vc (file-equal-p (project-root vc) my/workspace-root))
          vc
        (cons 'my-workspace my/workspace-root)))))
(add-hook 'project-find-functions #'my/project-try-workspace)

(defun my/command-line-directory ()
  "Return the last folder named on Emacs's command line, or nil."
  (let (found)
    (dolist (arg (cdr command-line-args))
      (unless (string-prefix-p "-" arg)
        (let ((path (expand-file-name arg command-line-default-directory)))
          (when (file-directory-p path)
            (setq found (file-name-as-directory path))))))
    found))

(defun my/open-workspace ()
  "Show the folder Emacs was started on in the sidebar."
  (when-let* ((dir (my/command-line-directory)))
    (setq my/workspace-root dir)
    (with-current-buffer (dired-noselect dir)
      (project-remember-project (project-current))   ; for C-x p p later
      (save-selected-window
        (treemacs-add-and-display-current-project-exclusively)))))
(add-hook 'emacs-startup-hook #'my/open-workspace)

;; Open files from the sidebar with a single click.
(with-eval-after-load 'treemacs
  (keymap-set treemacs-mode-map "<mouse-1>" #'treemacs-single-click-expand-action))

;;; Copy, cut, paste and undo

;; C-c / C-x copy and cut while text is selected (otherwise they still start
;; Emacs commands), C-v pastes and C-z undoes. Shift+arrows select.
(setq cua-keep-region-after-copy t)
(cua-mode 1)
(context-menu-mode 1)                   ; right-click menu

;;; Moving lines

(defun my/move-line-up ()
  "Move the current line up, like Alt+Up in VS Code."
  (interactive)
  (when (> (line-number-at-pos) 1)
    (let ((col (current-column)))
      (transpose-lines 1)
      (forward-line -2)
      (move-to-column col))))

(defun my/move-line-down ()
  "Move the current line down, like Alt+Down in VS Code."
  (interactive)
  (when (< (line-number-at-pos) (line-number-at-pos (point-max)))
    (let ((col (current-column)))
      (forward-line 1)
      (transpose-lines 1)
      (forward-line -1)
      (move-to-column col))))

;;; Search

(setq isearch-lazy-count t)             ; show "3/10" while searching
(keymap-set isearch-mode-map "C-f" #'isearch-repeat-forward)
(keymap-set isearch-mode-map "C-S-f" #'isearch-repeat-backward)

;;; Key table

(defconst my/vscode-keys
  '(("C-s"           save-buffer                      "C-x C-s")
    ("C-S-s"         write-file                       "C-x C-w")
    ("C-o"           find-file                        "C-x C-f")
    ("C-w"           kill-current-buffer              "C-x k")
    ("C-a"           mark-whole-buffer                "C-x h")
    ("C-S-z"         undo-redo                        "C-?")
    ("C-f"           isearch-forward                  "C-s")
    ("C-S-f"         consult-ripgrep                  "C-c s")
    ("C-p"           project-find-file                "C-x p f")
    ("C-S-p"         execute-extended-command         "M-x")
    ("C-b"           treemacs                         "<f8>")
    ("C-S-e"         treemacs-select-window           "M-x treemacs-select-window")
    ("C-`"           my/project-vterm                 "C-c t")
    ("C-/"           comment-line                     "C-x C-;")
    ("C-S-k"         kill-whole-line                  "C-S-<backspace>")
    ("M-<up>"        my/move-line-up                  "C-x C-t (swap lines)")
    ("M-<down>"      my/move-line-down                "")
    ("M-S-<down>"    duplicate-dwim                   "M-x duplicate-dwim")
    ("C-<tab>"       tab-line-switch-to-next-tab      "C-x <right>")
    ("C-S-<tab>"     tab-line-switch-to-prev-tab      "C-x <left>")
    ("C-S-<iso-lefttab>" tab-line-switch-to-prev-tab  "C-x <left>")
    ("C-="           global-text-scale-adjust         "C-x C-M-=")
    ("C--"           global-text-scale-adjust         "C-x C-M--")
    ("C-0"           global-text-scale-adjust         "C-x C-M-0")
    ("<f2>"          eglot-rename                     "C-c e"))
  "VS Code keys: (KEY COMMAND EMACS-KEY).
EMACS-KEY is the Emacs-native binding for COMMAND, for `my/vscode-keys'.")

(pcase-dolist (`(,key ,command ,_) my/vscode-keys)
  (keymap-global-set key command))

(defun my/vscode-keys ()
  "List the VS Code-style keys, with the Emacs key for each command."
  (interactive)
  (with-help-window "*VS Code keys*"
    (princ "VS Code key        Emacs key                  Command\n")
    (princ "-----------        ---------                  -------\n")
    (pcase-dolist (`(,key ,command ,emacs-key) my/vscode-keys)
      (unless (string-match-p "iso-lefttab" key)
        (princ (format "%-18s %-26s %s\n" key emacs-key command))))
    (princ "
Copy / cut / paste / undo: C-c / C-x / C-v / C-z while text is selected
  (Emacs keys: M-w / C-w / C-y / C-/).
Other handy keys: F12 go to definition, S-F12 references, M-<left> go back,
  F5 debug, C-F5 run the Python file, M-n / M-p next / previous error,
  C-c a code actions, C-g cancel anything, C-h k describe any key.\n")))
(keymap-global-set "C-c ?" #'my/vscode-keys)

(provide 'core-vscode)
;;; core-vscode.el ends here
