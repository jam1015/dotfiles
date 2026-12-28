;;; -*- lexical-binding: t; -*-
;; Core Emacs Settings
(use-package emacs
  :ensure nil
  :demand t
  :init
  (require 'hook-functions)

  :hook ((emacs-startup               . my/startup-open-terminal)
         (emacs-startup               . my/startup-reinit-evil-messages)
         (server-after-make-frame     . my/startup-open-terminal)
         (elpaca-after-init           . my/elpaca-after-init)
         (window-buffer-change-functions . my/kill-scratch-when-other-buffers)
         (after-change-major-mode-hook   . my/repl-unify-return-bindings))
  :bind ([remap list-buffers] . ibuffer)

  :custom
  ;; Startup and UI
  (inhibit-startup-screen t)
  (visible-bell t)
  (cursor-in-non-selected-windows nil)
	(tab-width 2)
  (xterm-mouse-mode t)
 
  ;; Scrolling behavior
  (scroll-margin 3)
  (scroll-conservatively 10000)

  (custom-unlispify-tag-names nil)
  (custom-unlispify-menu-entries nil)
  ;; Completion and interaction
  (tab-always-indent 'complete)
  (read-extended-command-predicate #'command-completion-default-include-p)
  (text-mode-ispell-word-completion nil)

  ;; Compilation warnings
  (byte-compile-warnings t)

  :config
  (set-face-attribute 'default nil :family my/default-font-family :height my/default-font-height)
  ;; The daemon has no GUI display at init, so the face setting above (and
  ;; the theme-time re-apply, which needs `find-font') doesn't reach client
  ;; frames.  Give every new frame the font, and re-apply once each client
  ;; frame exists.
  (add-to-list 'default-frame-alist
               `(font . ,(format "%s-%d" my/default-font-family
                                 (/ my/default-font-height 10))))
  (add-hook 'server-after-make-frame-hook #'my/apply-default-font)
  ;; Disable cursor blinking
  (blink-cursor-mode 0)
	
  (setopt custom-unlispify-tag-names nil)
  (setopt custom-unlispify-menu-entries nil)



  (global-auto-revert-mode 1)
  ;; Optional: also revert non-file buffers like Dired
  (setq global-auto-revert-non-file-buffers t)
  (setq auto-revert-interval 1)
  ;; Remember cursor positions across sessions
  (save-place-mode 1)

;; more common: redirect to a real but ignored file
(setq custom-file (expand-file-name "custom-dump.el" user-emacs-directory))

  ;; Ensure Info-directory-list is populated from INFOPATH so manuals
  ;; installed via ELPA/elpaca (e.g. AUCTeX) are discoverable in `C-h i'.
  (with-eval-after-load 'info
    (info-initialize))
  )

;; Neomacs: turn off the cursor effects it ships on by default.
;; Never loads in GNU Emacs, which has no `neomacs-effects'.
(with-eval-after-load 'neomacs-effects
  ;; Blinking is done by the renderer, which mirrors `blink-cursor-mode'
  ;; only from `window-setup-hook' -- under the daemon that runs before any
  ;; GUI frame exists, so the renderer kept blinking.  Set it directly.
  (setopt neomacs-cursor-blink-enabled nil)
  (setopt neomacs-cursor-motion-enabled nil)        ; cursor sliding/trail
  (customize-set-variable 'neomacs-effect-cursor-color-cycle
                          '(:enabled nil)))         ; rainbow cursor


(provide 'emacs-config)
;;;end emacs-config.el
