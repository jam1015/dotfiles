;;; send-to-term-config.el --- vim-slime style sends (gz) -*- lexical-binding: t; -*-

;; Successor to slime-eat with pluggable backends (ghostel, eat,
;; eshell, comint).  Package: https://github.com/jam1015/send-to-term

(use-package send-to-term
  :ensure (:host github :repo "jam1015/send-to-term" :branch "master")
  :after evil
  :demand t
  :custom
  (send-to-term-modes '(python-mode python-ts-mode
                        ess-r-mode R-mode ess-mode r-ts-mode
                        sh-mode bash-ts-mode))
  :config
  (send-to-term-refresh-hooks)
  (my/mappings-send-to-term))

(provide 'send-to-term-config)
;;; end send-to-term-config.el
