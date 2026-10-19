;;; lang-sql.el --- SQL (PostgreSQL) -*- lexical-binding: t; -*-

;; Built-in sql-mode with PostgreSQL highlighting; M-x sql-postgres opens a
;; psql session that sql-mode buffers send to (C-c C-c, C-c C-r, C-c C-b).
(setq sql-product 'postgres)
(add-hook 'sql-interactive-mode-hook
          (lambda () (toggle-truncate-lines 1)))  ; wide result tables

(provide 'lang-sql)
;;; lang-sql.el ends here
