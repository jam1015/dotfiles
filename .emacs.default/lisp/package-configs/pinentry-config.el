;;; -*- lexical-binding: t; -*-
;; Let gpg-agent ask for passphrases in the minibuffer when gpg/gopass runs
;; from inside Emacs (eshell, magit). Requires allow-emacs-pinentry in
;; ~/.gnupg/gpg-agent.conf.
(use-package pinentry
  :config
  (pinentry-start))

(provide 'pinentry-config)
;;;end pinentry-config.el
