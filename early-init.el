;;; early-init.el --- Settings applied before the first frame -*- lexical-binding: t; -*-

;; Skip garbage collection during startup; init.el restores a sane value.
(setq gc-cons-threshold most-positive-fixnum)

;; Disable UI chrome before the first frame is drawn (avoids flicker and
;; frame resizes).
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)
(setq menu-bar-mode nil
      tool-bar-mode nil
      scroll-bar-mode nil
      frame-inhibit-implied-resize t
      inhibit-startup-screen t)
;;; early-init.el ends here
