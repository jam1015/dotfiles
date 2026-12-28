;;; indent-bars-config.el --- vertical indentation guides -*- lexical-binding: t; -*-

(use-package indent-bars
  :ensure t
  :hook (prog-mode . indent-bars-mode)
  :custom
  (indent-bars-treesit-support t)          ; scope-aware with *-ts-mode
  (indent-bars-no-descend-string t)        ; no bars inside multiline strings
  (indent-bars-prefer-character nil)       ; stipple in GUI, chars in TTY
  (indent-bars-color '(highlight :face-bg t :blend 0.3))
  (indent-bars-pattern ".")
  (indent-bars-width-frac 0.15)
  (indent-bars-highlight-current-depth '(:blend 0.6)))

(provide 'indent-bars-config)
;;; end indent-bars-config.el
