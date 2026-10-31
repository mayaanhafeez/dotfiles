;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Match Ghostty's 22-point text size, keeping Emacs' current font family.
;; Menlo is macOS-only; the Arch box gets its installed Nerd Font instead.
(setq doom-font (if (featurep :system 'macos)
                    (font-spec :family "Menlo" :size 22)
                  (font-spec :family "JetBrainsMono Nerd Font Mono")))

;; This external theme does not register its directory automatically.
(when-let* ((theme-file (locate-library "doom-rose-pine-theme")))
  (add-to-list 'custom-theme-load-path (file-name-directory theme-file)))
(setq doom-theme 'doom-rose-pine)

(setq display-line-numbers-type t)

(setq org-directory "~/org/")

(after! org
  (setq org-deadline-warning-days 7))

;; ~/org is synced between the Mac and the Arch box via Syncthing; pick up
;; remote edits in open buffers immediately rather than only on focus/buffer
;; switch.
(global-auto-revert-mode 1)

;; The Arch box is the org server, used from the phone over SSH. Write edits to
;; the real file after 5s idle so they sync even if the session drops unsaved.
(when (string= (system-name) "arch")
  (setq auto-save-visited-interval 5)
  (auto-save-visited-mode 1))
