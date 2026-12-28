;;; -*- lexical-binding: t; -*-
(use-package consult
  ;;:ensure (:tag "3.4")
  :after vertico
  :custom
  (consult-preview-key 'any)
  :config
  ;; Don't live-preview themes on every candidate move; press C-<return> to preview.
  (consult-customize consult-theme :preview-key "C-<return>")
  (my/mappings-consult))

(provide 'consult-config)
;;;end consult-config.el
