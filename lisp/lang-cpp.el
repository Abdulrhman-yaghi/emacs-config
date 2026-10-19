;;; lang-cpp.el --- C/C++ with CMake, clangd, clang-format and gdb -*- lexical-binding: t; -*-

;; Tree-sitter modes for C, C++ and CMake.
(my/treesit-remap 'c-mode 'c-ts-mode 'c)
(my/treesit-remap 'c++-mode 'c++-ts-mode 'cpp)
(my/treesit-remap 'c-or-c++-mode 'c-or-c++-ts-mode 'cpp)
(when (treesit-language-available-p 'cmake)
  (add-to-list 'auto-mode-alist '("\\(?:CMakeLists\\.txt\\|\\.cmake\\)\\'" . cmake-ts-mode)))
(setq c-ts-mode-indent-offset 4)

;; clangd reads compile_commands.json from the project root (see
;; `my/cmake-configure', which links it there).
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '((c-mode c-ts-mode c++-mode c++-ts-mode c-or-c++-ts-mode)
                 . ("clangd" "--background-index" "--clang-tidy"
                    "--completion-style=detailed" "--pch-storage=memory"))))
(dolist (hook '(c-mode-hook c-ts-mode-hook c++-mode-hook c++-ts-mode-hook))
  (add-hook hook (my/eglot-ensure-if "clangd")))

;; Format on save only in projects with a .clang-format file, so other code
;; isn't silently rewritten to the default LLVM style.
(defun my/no-clang-format-config-p ()
  "Return non-nil in a C/C++ buffer with no .clang-format above it."
  (and (derived-mode-p 'c-mode 'c-ts-mode 'c++-mode 'c++-ts-mode)
       buffer-file-name
       (not (locate-dominating-file buffer-file-name ".clang-format"))))
(add-hook 'apheleia-inhibit-functions #'my/no-clang-format-config-p)

;;; CMake

(defvar my/cmake-build-dir "build"
  "Build directory, relative to the project root.")
(defvar my/cmake-build-type "Debug"
  "CMAKE_BUILD_TYPE used by `my/cmake-configure'.")

(defun my/cmake--run (command)
  "Run shell COMMAND from the project root in a compilation buffer."
  (let ((default-directory (project-root (project-current t))))
    (compile command)))

(defun my/cmake-configure ()
  "Configure with Ninja and link compile_commands.json into the project root."
  (interactive)
  (my/cmake--run
   (format "cmake -S . -B %s -G Ninja -DCMAKE_BUILD_TYPE=%s -DCMAKE_EXPORT_COMPILE_COMMANDS=ON && ln -sf %s/compile_commands.json ."
           my/cmake-build-dir my/cmake-build-type my/cmake-build-dir)))

(defun my/cmake-build ()
  "Build all targets."
  (interactive)
  (my/cmake--run (format "cmake --build %s" my/cmake-build-dir)))

(defun my/cmake-test ()
  "Run the project's tests with CTest."
  (interactive)
  (my/cmake--run (format "ctest --test-dir %s --output-on-failure" my/cmake-build-dir)))

(defvar-keymap my/cmake-map
  :doc "CMake commands."
  "c" #'my/cmake-configure
  "b" #'my/cmake-build
  "t" #'my/cmake-test)

(defun my/cmake-setup ()
  "Bind CMake commands and default `compile-command' in CMake projects."
  (local-set-key (kbd "C-c m") my/cmake-map)
  (when-let* ((project (project-current))
              (root (project-root project))
              ((file-exists-p (expand-file-name "CMakeLists.txt" root))))
    (setq-local compile-command (format "cmake --build %s" my/cmake-build-dir))))
(dolist (hook '(c-mode-hook c-ts-mode-hook c++-mode-hook c++-ts-mode-hook
                cmake-ts-mode-hook))
  (add-hook hook #'my/cmake-setup))

;;; Debugging (gdb's built-in DAP server, gdb 14.1+)

(defun my/dape-pick-executable ()
  "Prompt for an executable in the CMake build directory."
  (let* ((root (project-root (project-current t)))
         (dir (expand-file-name my/cmake-build-dir root)))
    (expand-file-name
     (read-file-name "Executable: " (file-name-as-directory dir) nil t))))

(with-eval-after-load 'dape
  (add-to-list 'dape-configs
               `(gdb-cmake
                 modes (c-mode c-ts-mode c++-mode c++-ts-mode)
                 ensure dape-ensure-command
                 command-cwd dape-command-cwd
                 command "gdb"
                 command-args ("--interpreter=dap")
                 :request "launch"
                 :program my/dape-pick-executable
                 :args []
                 :stopAtBeginningOfMainSubprogram nil)))

(provide 'lang-cpp)
;;; lang-cpp.el ends here
