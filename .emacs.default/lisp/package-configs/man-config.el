;;; man-config.el --- M-x man -*- lexical-binding: t; -*-

;; groff wraps URLs and option names in OSC 8 hyperlink escapes, which
;; Man-mode shows raw (`^[]8;;https://...').  GROFF_NO_SGR makes grotty
;; emit plain overstrike output, which Man-mode fontifies itself.
;; Bound only around man's process, so terminal `man' is unaffected.

(use-package man
  :ensure nil
  :defer t
  :config
  (defun my/man-plain-groff (fn &rest args)
    "Call FN with ARGS, running man with GROFF_NO_SGR set."
    (let ((process-environment (cons "GROFF_NO_SGR=1" process-environment)))
      (apply fn args)))
  (advice-add 'Man-getpage-in-background :around #'my/man-plain-groff))

(provide 'man-config)
;;; end man-config.el
