;;; -*- lexical-binding: t; -*-
;;; hook-functions.el --- Named functions for use in hook registrations

(defun my/startup-open-terminal ()
  "Open a ghostel terminal (zsh) on startup if no files were passed.
For `server-after-make-frame', the new frame's selected buffer already
reflects the files requested by `emacsclient'; skip when such a buffer
is visible so we don't displace the user's file.  A daemon has no frame
at `emacs-startup' time, so it waits for the first frame instead (a
terminal needs a window to size itself).  `ghostel' reuses an existing
*ghostel* buffer, so each new frame shows the same terminal.
If elpaca is still processing its queues, defer to
`elpaca-after-init-hook' so we don't hijack the elpaca-log window."
  (when (and (not (cdr command-line-args))
             (not (buffer-file-name))
             (not (and (daemonp) (not (frame-parameter nil 'client)))))
    (if (and (featurep 'elpaca) (not elpaca-after-init-time))
        (let ((fn (lambda () (my/startup-open-terminal))))
          (add-hook 'elpaca-after-init-hook fn)
          (add-hook 'elpaca-after-init-hook
                    (lambda () (remove-hook 'elpaca-after-init-hook fn))
                    90))
      (ghostel))))

(defun my/startup-reinit-evil-messages ()
  ;; *Messages* is created before packages load, so evil hooks fire before
  ;; evil-leader etc. register. Re-initialize after everything loads.
  (when (get-buffer "*Messages*")
    (with-current-buffer "*Messages*"
      (evil-local-mode -1)
      (evil-local-mode 1))))

(defvar my/default-theme 'doom-acario-dark)

(defvar my/default-font-family "CMU Typewriter Slashed")
(defvar my/default-font-height 100)

(defun my/apply-default-font (&rest _)
  "Re-assert the default face font. Useful after `load-theme', which
typically resets the default face."
  (when (find-font (font-spec :family my/default-font-family))
    (set-face-attribute 'default nil
                        :family my/default-font-family
                        :height my/default-font-height)))

(defun my/elpaca-after-init ()
  "Run after Elpaca has finished processing init queues.
Add additional one-shot startup work here as needed."
  (unless (or (eq my/default-theme 'default)
              (memq my/default-theme custom-enabled-themes))
    (when (or (daemonp) (display-graphic-p) (display-color-p))
      (when (string-prefix-p "doom-" (symbol-name my/default-theme))
        (require 'doom-themes nil t))
      (load-theme my/default-theme t)))
  (my/apply-default-font))

;; Re-apply on any future theme switch too.
(when (boundp 'enable-theme-functions)
  (add-hook 'enable-theme-functions #'my/apply-default-font))

(defun my/repl-unify-return-bindings ()
  "In any comint-derived REPL, bind RET to submit in both insert+normal
and C-<return> to newline. Detects the REPL's submit function by reading
the evil-collection binding that the `evil-collection-repl-submit-state'
flag installs, falling back to `comint-send-input'."
  (when (derived-mode-p 'comint-mode)
    (let* ((map (current-local-map))
           (insert-ret (lookup-key (evil-get-auxiliary-keymap map 'insert t)
                                   (kbd "RET")))
           (normal-ret (lookup-key (evil-get-auxiliary-keymap map 'normal t)
                                   (kbd "RET")))
           (submit-fn (cond
                       ((and (functionp insert-ret)
                             (not (eq insert-ret 'newline))
                             (not (eq insert-ret 'evil-ret)))
                        insert-ret)
                       ((and (functionp normal-ret)
                             (not (eq normal-ret 'newline))
                             (not (eq normal-ret 'evil-ret)))
                        normal-ret)
                       (t #'comint-send-input))))
      (evil-define-key '(insert normal) map
        (kbd "RET")        submit-fn
        (kbd "<return>")   submit-fn
        (kbd "C-<return>") #'newline
        (kbd "C-RET")      #'newline))))

(defun my/kill-scratch-when-other-buffers (&rest _)
  "Kill *scratch* once any real (user-visible, non-scratch) buffer exists.
Self-removes from `window-buffer-change-functions' after firing."
  (when (and (get-buffer "*scratch*")
             (seq-some
              (lambda (b)
                (let ((n (buffer-name b)))
                  (and (not (string-prefix-p " " n))
                       (not (string= n "*scratch*")))))
              (buffer-list)))
    (kill-buffer "*scratch*")
    (remove-hook 'window-buffer-change-functions
                 #'my/kill-scratch-when-other-buffers)))

(defun my/open-scratch ()
  "Switch to *scratch*, creating it (with the usual setup) if needed."
  (interactive)
  (pop-to-buffer-same-window (get-scratch-buffer-create)))

(provide 'hook-functions)
;;; end hook-functions.el
