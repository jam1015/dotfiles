;;; ghostel-config.el --- Ghostel terminal (libghostty) -*- lexical-binding: t; -*-

;; Ghostel replaces eat everywhere:
;;   * terminal (zsh)            SPC t t new one, SPC t T reuse existing
;;   * eshell visual commands    vim, htop, less, ... open in a ghostel
;;                               buffer (`ghostel-eshell-visual-command-mode');
;;                               `ghostel CMD' in eshell does it for any command
;;   * send-to-terminal (gz)     send-to-term-config.el
;;   * claude-code-ide backend   claude-code-ide-config.el
;;
;; The shell is $SHELL (zsh).  Ghostel injects its zsh integration
;; (directory tracking, prompt navigation) itself; no .zshrc changes.
;;
;; Ghostel needs a native module; `download' fetches the prebuilt one
;; without prompting (a prompt would block a daemon start-up).

(use-package ghostel
  :ensure t
  :commands (ghostel ghostel-eshell-visual-command-mode)
  :custom
  (ghostel-module-auto-install 'download)
  :hook
  ;; A terminal screen; relative line numbers would only misalign it.
  (ghostel-mode . (lambda () (display-line-numbers-mode -1)))
  :config
  ;; Emacs functions zsh may call via `ghostel_cmd' (wrappers in
  ;; ~/.zshrc_personal).  Any program printing to the terminal can send
  ;; these, so only functions that open/show things: nothing that runs
  ;; commands, evaluates code, or writes/deletes files.
  (dolist (cmd '(("view-file" view-file)
                 ("magit-status" magit-status)
                 ("ediff-files" ediff-files)
                 ("man" man)
                 ("info" info)
                 ("consult-ripgrep" consult-ripgrep)
                 ("vc-dir" vc-dir)))
    (add-to-list 'ghostel-eval-cmds cmd t))
  :init
  (with-eval-after-load 'eshell
    (ghostel-eshell-visual-command-mode 1))
  ;; Full-screen programs eshell should hand to ghostel, on top of the
  ;; defaults (vi/vim, top/htop, less, ...).  Anything else: `ghostel CMD'.
  (with-eval-after-load 'em-term
    (dolist (cmd '("claude" "codex" "gemini" "btop" "fzf" "lazygit"
                   "ncdu" "yazi" "ranger" "nmtui" "ssh" "R" "python"
                   "python3" "ipython" "radian"))
      (add-to-list 'eshell-visual-commands cmd t))
    (add-to-list 'eshell-visual-subcommands
                 '("git" "log" "diff" "show" "blame"))))

(use-package evil-ghostel
  :ensure t
  :after (ghostel evil)
  :hook (ghostel-mode . evil-ghostel-mode))

(defun my/ghostel-new ()
  "Open another ghostel terminal, in the current directory."
  (interactive)
  (ghostel '(4)))

;;; here.term-style toggle (nvim's C-;)
;;
;; One dedicated terminal (the plain `ghostel' one, *ghostel*), swapped
;; into the current window and back:
;;   SPC t ;   toggle            (insert state: C-w ;)
;;   SPC t k   kill it, back to the buffer you came from
;; In ghostel's insert state C-w h/j/k/l moves windows, C-w C-w sends
;; the shell's own C-w (delete word).  Leave insert state with ESC.

(defvar my/ghostel-toggle--term nil
  "The terminal buffer `my/ghostel-toggle' swaps in.")

(defvar my/ghostel-toggle--prev nil
  "The buffer `my/ghostel-toggle' was called from.")

(defun my/ghostel-toggle--term-live-p ()
  (buffer-live-p my/ghostel-toggle--term))

(defun my/ghostel-toggle--return ()
  "Show the buffer the terminal was entered from, or the best substitute."
  (let ((term my/ghostel-toggle--term))
    (switch-to-buffer
     (if (and (buffer-live-p my/ghostel-toggle--prev)
              (not (eq my/ghostel-toggle--prev term)))
         my/ghostel-toggle--prev
       ;; Most recent buffer that isn't a terminal; *scratch* if none.
       (or (seq-find (lambda (b)
                       (and (not (eq b term))
                            (not (string-prefix-p " " (buffer-name b)))
                            (not (with-current-buffer b
                                   (derived-mode-p 'ghostel-mode)))))
                     (buffer-list))
           (get-scratch-buffer-create))))))

(defun my/ghostel-toggle ()
  "Like nvim's here.term: swap the current window between a buffer and the terminal.
In another terminal (an extra `SPC t t' one, claude-code-ide, ...)
it does nothing, as here.term does."
  (interactive)
  (cond
   ((and (my/ghostel-toggle--term-live-p)
         (eq (current-buffer) my/ghostel-toggle--term))
    (my/ghostel-toggle--return))
   ((derived-mode-p 'ghostel-mode)
    (message "Not the toggle terminal"))
   (t
    (setq my/ghostel-toggle--prev (current-buffer))
    (if (my/ghostel-toggle--term-live-p)
        (switch-to-buffer my/ghostel-toggle--term)
      (setq my/ghostel-toggle--term (ghostel)))
    (when (bound-and-true-p evil-local-mode)
      (evil-insert-state)))))

(defun my/ghostel-toggle-kill ()
  "Kill the toggle terminal; if it is showing here, go back to your buffer."
  (interactive)
  (when (my/ghostel-toggle--term-live-p)
    (if (eq (current-buffer) my/ghostel-toggle--term)
        (my/ghostel-toggle--return)
      (setq my/ghostel-toggle--prev (current-buffer)))
    (let ((kill-buffer-query-functions nil))
      (kill-buffer my/ghostel-toggle--term)))
  (setq my/ghostel-toggle--term nil))

(defun my/ghostel-send-C-w ()
  "Send C-w (delete word) to the shell; plain C-w is a window prefix here."
  (interactive)
  (ghostel-send-key "w" "ctrl"))

(with-eval-after-load 'evil-ghostel
  (evil-define-key 'insert evil-ghostel-mode-map
    (kbd "C-w")   nil
    (kbd "C-w h") #'evil-window-left
    (kbd "C-w j") #'evil-window-down
    (kbd "C-w k") #'evil-window-up
    (kbd "C-w l") #'evil-window-right
    (kbd "C-w ;") #'my/ghostel-toggle
    (kbd "C-w C-w") #'my/ghostel-send-C-w))

;; Keep the toggle terminal out of buffer lists, like here.term's
;; unlisted buffer: consult-buffer (SPC b b) and :bnext/:bprev skip it.
(with-eval-after-load 'consult
  (add-to-list 'consult-buffer-filter "\\`\\*ghostel\\*\\'"))
(setq switch-to-prev-buffer-skip
      (lambda (_window buffer _bury-or-kill)
        (eq buffer my/ghostel-toggle--term)))

(provide 'ghostel-config)
;;; end ghostel-config.el
