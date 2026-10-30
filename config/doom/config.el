;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Match Ghostty's 22-point text size, keeping Emacs' current font family.
(setq doom-font (font-spec :family "Menlo" :size 22))

;; This external theme does not register its directory automatically.
(when-let* ((theme-file (locate-library "doom-rose-pine-theme")))
  (add-to-list 'custom-theme-load-path (file-name-directory theme-file)))
(setq doom-theme 'doom-rose-pine)

(setq display-line-numbers-type t)

(setq org-directory "~/org/")

(after! org
  (setq org-deadline-warning-days 7))

;; ~/org is synced with the Pi via Syncthing; pick up remote edits in open
;; buffers immediately rather than only on focus/buffer switch.
(global-auto-revert-mode 1)
