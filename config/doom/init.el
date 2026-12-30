;;; init.el -*- lexical-binding: t; -*-

;; Emacs 31's libgccjit derives -mmacosx-version-min from the Darwin kernel
;; version and gets 18.0 on macOS 26+. Versions 16-25 don't exist, so clang
;; rejects it and every native compile fails, Doom's startup included. Pin the
;; oldest valid new-style version instead. This file loads before any package.
(when (eq system-type 'darwin)
  (setq native-comp-driver-options '("-mmacosx-version-min=26.0")))

(doom! :completion
       (corfu +orderless)
       vertico

       :ui
       doom
       doom-dashboard
       hl-todo
       modeline
       ophints
       (popup +defaults)
       (vc-gutter +pretty)
       vi-tilde-fringe
       workspaces

       :editor
       (evil +everywhere) ; vim keybindings, everywhere
       file-templates
       fold
       snippets
       (whitespace +guess +trim)

       :emacs
       dired
       electric
       tramp
       undo
       vc

       :checkers
       syntax

       :tools
       (eval +overlay)
       lookup
       magit

       :os
       (:if (featurep :system 'macos) macos)

       :lang
       emacs-lisp
       markdown
       org
       sh

       :config
       (default +bindings +smartparens))
