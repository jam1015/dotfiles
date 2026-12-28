;;; -*- lexical-binding: t; -*-
;;; package-mappings.el --- Centralized keybindings for all installed packages
;;
;; Each package's :config block calls (my/mappings-PACKAGE).


;;; ============================================================
;;; EVIL
;;; ============================================================





(defun my/mappings-evil ()
  (define-key evil-ex-completion-map (kbd "<tab>")     #'completion-at-point)
  (define-key evil-ex-completion-map (kbd "TAB")       #'completion-at-point)
  (define-key evil-ex-completion-map (kbd "<backtab>") #'completion-at-point)
  (define-key evil-ex-completion-map [up]              #'previous-complete-history-element)
  (define-key evil-ex-completion-map [down]            #'next-complete-history-element)
  (evil-ex-define-cmd "bd[elete]" #'my/kill-this-buffer)
  (evil-ex-define-cmd "wbd"       #'my/evil-write-and-bdelete)
  (evil-ex-define-cmd "wbn"       #'my/evil-write-and-bnext)
  (evil-ex-define-cmd "wbp"       #'my/evil-write-and-bprev)
  ;; Guard against accidental :q / :wq — make them buffer-only,
  ;; and move the real (window/frame-closing) versions to capitals.
  (evil-ex-define-cmd "q[uit]"    #'my/kill-this-buffer)
  (evil-ex-define-cmd "wq"        #'my/evil-write-and-bdelete)
  (evil-ex-define-cmd "Q[uit]"    #'evil-quit)
  (evil-ex-define-cmd "WQ"        #'evil-save-and-close)
  (evil-ex-define-cmd "wQ"        #'evil-save-and-close)
  ;; :x is :wq by another name; guard it the same way.
  (evil-ex-define-cmd "x[it]"     #'my/evil-write-and-bdelete)
  (evil-ex-define-cmd "X[it]"     #'evil-save-modified-and-close))


;;; ============================================================
;;; EVIL-GOD-TOGGLE
;;; ============================================================

(defun my/mappings-evil-god-toggle ()
  ;; C-,: enter god from evil states; exit god to god-off
  (evil-define-key '(normal insert visual god-off)
    evil-god-toggle-mode-map
    (kbd "C-,") (lambda () (interactive) (evil-god-toggle-execute-in-god-state nil)))
  (evil-define-key '(god)
    evil-god-toggle-mode-map
    (kbd "C-,") (lambda () (interactive) (evil-god-toggle-execute-in-god-off-state nil)))
  ;; [escape]: return to normal from any god state
  (evil-define-key '(god god-once)
    evil-god-toggle-mode-map
    [escape] (lambda () (interactive)
               (evil-god-toggle-stop-god-state-maybe-visual 'normal)))

  ;; C-': one-shot god-off mode
  (evil-define-key '(normal visual insert)
    evil-god-toggle-mode-map
    (kbd "C-'") (lambda () (interactive) (evil-god-toggle-off-once nil)))

  ;; C-;: one-shot god mode
  (evil-define-key '(normal visual insert)
    evil-god-toggle-mode-map
    (kbd "C-;") (lambda () (interactive) (evil-god-toggle-once nil))))


;;; ============================================================
;;; EVIL-LEADER
;;; ============================================================

(defun my/mappings-evil-leader ()
  (evil-leader/set-leader "<SPC>")
  (evil-leader/set-key
    "tt"    #'my/ghostel-new
    "tT"    #'ghostel
    "t;"    #'my/ghostel-toggle
    "tk"    #'my/ghostel-toggle-kill
    "te"    #'eshell
    "bb"    #'consult-buffer
    "bk"    #'my/kill-this-buffer
    "nh"    #'evil-search-highlight-persist-remove-all
    ":"     #'execute-extended-command
    "SPC :" #'eval-expression
    "aa"    #'agent-shell
    "ac"    #'agent-shell-anthropic-start-claude-code
    "ai"    #'claude-code-ide-menu)
  ;; explicit sub-keymap alternative (commented out — "SPC :" should work natively)
  ;; (let ((spc-map (make-sparse-keymap)))
  ;;   (define-key spc-map (kbd ":") #'eval-expression)
  ;;   (define-key evil-leader--default-map (kbd "SPC") spc-map))
  )


;;; ============================================================
;;; EVIL-SEARCH-HIGHLIGHT-PERSIST
;;; ============================================================

(defun my/mappings-evil-search-highlight-persist ()
					;(evil-leader/set-key "ll" #'evil-search-highlight-persist-remove-all)
  )


;;; ============================================================
;;; EVIL-TEXTOBJ-ENTIRE
;;; ============================================================

(defun my/mappings-evil-textobj-entire ()
  (define-key evil-outer-text-objects-map evil-textobj-entire-key 'evil-entire-entire-buffer)
  (define-key evil-inner-text-objects-map evil-textobj-entire-key 'evil-entire-entire-buffer))


;;; ============================================================
;;; CORFU
;;; ============================================================

(defun my/evil-ex-corfu-send-and-execute ()
  "In Evil ex minibuffer, accept Corfu completion and execute."
  (interactive)
  (if (and (minibufferp)
	   (string-match-p "^:" (or (minibuffer-prompt) "")))
      (progn
        (when (>= corfu--index 0)
          (corfu-insert))
        (exit-minibuffer))
    (corfu-send)))

(defun my/mappings-corfu ()
  (define-key corfu-map (kbd "TAB")       #'corfu-next)
  (define-key corfu-map (kbd "<tab>")     #'corfu-next)
  (define-key corfu-map (kbd "S-TAB")     #'corfu-previous)
  (define-key corfu-map (kbd "<backtab>") #'corfu-previous)
  (define-key corfu-map (kbd "C-SPC")     #'corfu-insert)
  (define-key corfu-map (kbd "RET")       #'my/evil-ex-corfu-send-and-execute)
  (define-key corfu-map (kbd "<return>")  #'my/evil-ex-corfu-send-and-execute)
  (add-hook 'eshell-mode-hook
            (lambda ()
              (local-set-key (kbd "RET")      #'my/eshell-corfu-return)
              (local-set-key (kbd "<return>") #'my/eshell-corfu-return))))


;;; ============================================================
;;; VERTICO
;;; ============================================================

(defun my/mappings-vertico ()
  (define-key vertico-map (kbd "TAB")       #'vertico-next)
  (define-key vertico-map (kbd "<tab>")     #'vertico-next)
  (define-key vertico-map (kbd "S-TAB")     #'vertico-previous)
  (define-key vertico-map (kbd "<backtab>") #'vertico-previous)
  (define-key vertico-map (kbd "C-SPC")     #'vertico-insert)
  (define-key vertico-map (kbd "?")         #'minibuffer-completion-help)
  (define-key vertico-map (kbd "M-RET")     #'minibuffer-force-complete-and-exit)
  (define-key vertico-map (kbd "M-TAB")     #'minibuffer-complete))


;;; ============================================================
;;; CONSULT
;;; ============================================================

(defun my/mappings-consult ()
  (global-set-key (kbd "C-s")     #'consult-line)
  (global-set-key (kbd "C-x b")   #'consult-buffer)
  (global-set-key (kbd "C-x C-r") #'consult-recent-file)
  (global-set-key (kbd "M-y")     #'consult-yank-pop))


;;; ============================================================
;;; EMBARK
;;; ============================================================

(defun my/mappings-embark ()
  (global-set-key (kbd "C-.") #'embark-act)
  (global-set-key (kbd "C-;") #'embark-dwim)
  (define-key minibuffer-local-map (kbd "C-c C-c") #'embark-collect)
  (define-key minibuffer-local-map (kbd "C-c C-e") #'embark-export))


;;; ============================================================
;;; ELISP-LINT
;;; ============================================================

(defun my/mappings-elisp-lint ()
  (define-key emacs-lisp-mode-map (kbd "C-c l") #'my/elisp-lint-current-file))


;;; ============================================================
;;; PACKAGE-LINT
;;; ============================================================

(defun my/mappings-package-lint ()
  (define-key emacs-lisp-mode-map (kbd "C-c l") #'package-lint-current-buffer))


;;; ============================================================
;;; FLYCHECK
;;; ============================================================

(defun my/mappings-flycheck ()
  (define-key emacs-lisp-mode-map (kbd "C-c L") #'flycheck-list-errors))


;;; ============================================================
;;; REPL shared helpers
;;; ============================================================

(defun my/repl-space-insert ()
  "Dismiss Corfu popup if visible, then insert a space."
  (interactive)
  (when (and (bound-and-true-p corfu-mode)
             (fboundp #'corfu--popup-visible-p)
             (corfu--popup-visible-p))
    (corfu-quit))
  (self-insert-command 1))


;;; ============================================================
;;; SLY
;;; ============================================================

(defun my/mappings-sly ()
  (with-eval-after-load 'sly-mrepl
    (evil-define-key 'insert sly-mrepl-mode-map
      (kbd "SPC") #'my/repl-space-insert))
  (with-eval-after-load 'sly
    (evil-define-key 'insert sly-mode-map
      (kbd "SPC") #'my/repl-space-insert)))


;;; ============================================================
;;; SLIME
;;; ============================================================

(defun my/mappings-slime ()
  (with-eval-after-load 'slime-repl
    (evil-define-key 'insert slime-repl-mode-map
      (kbd "SPC") #'my/repl-space-insert))
  (with-eval-after-load 'slime
    (evil-define-key 'insert slime-mode-map
      (kbd "SPC") #'my/repl-space-insert)))


;;; ============================================================
;;; GEISER-MIT
;;; ============================================================

(defun my/mappings-geiser-mit ()
  (with-eval-after-load 'geiser-repl
    (evil-define-key 'insert geiser-repl-mode-map
      (kbd "SPC") #'my/repl-space-insert))
  (with-eval-after-load 'geiser-mode
    (evil-define-key 'insert geiser-mode-map
      (kbd "SPC") #'my/repl-space-insert))
  (with-eval-after-load 'scheme
    (evil-define-key 'insert scheme-mode-map
      (kbd "SPC") #'my/repl-space-insert)))


;;; ============================================================
;;; WGREP
;;; ============================================================

(defun my/mappings-wgrep ()
  (define-key grep-mode-map (kbd "e")       #'wgrep-change-to-wgrep-mode)
  (define-key grep-mode-map (kbd "C-x C-q") #'wgrep-change-to-wgrep-mode)
  (define-key grep-mode-map (kbd "C-c C-c") #'wgrep-finish-edit))


;;; ============================================================
;;; KKP
;;; ============================================================

(defun my/mappings-kkp ()
  (unless (display-graphic-p)
    (define-key key-translation-map (kbd "C-[")
		(lambda (_prompt) (if (display-graphic-p) nil [escape])))
    (define-key input-decode-map (kbd "C-m") [return])))


;;; ============================================================
;;; GOD-MODE
;;; ============================================================

(defun my/mappings-god-mode ()
  (define-key god-local-mode-map (kbd ".") #'repeat))


;;; ============================================================
;;; DIRED
;;; ============================================================

(defun my/dired-open-eshell-here ()
  "Open eshell in the current dired directory, bypassing whereami restore."
  (interactive)
  (let ((dir default-directory))
    (eshell)
    (eshell/cd dir)
    (eshell-reset)))

(defun my/mappings-dired ()
  (define-key dired-mode-map (kbd "M-e") #'my/dired-open-eshell-here)
  (with-eval-after-load 'evil-leader
    (evil-leader/set-key-for-mode 'dired-mode
      "+" #'dired-create-empty-file)))


;;; ============================================================
;;; UNIMPAIRED
;;; ============================================================

(defun my/--hyprctl-json (&rest args)
  "Run hyprctl with ARGS plus -j and parse its JSON output."
  (with-temp-buffer
    (when (eql 0 (apply #'call-process "hyprctl" nil t nil (append args '("-j"))))
      (goto-char (point-min))
      (ignore-errors (json-parse-buffer :object-type 'alist)))))

(defun my/--hyprland-p (frame)
  "Non-nil if FRAME is a Wayland frame under Hyprland with hyprctl available."
  (and (eq (framep frame) 'pgtk)
       (getenv "HYPRLAND_INSTANCE_SIGNATURE")
       (executable-find "hyprctl")))

(defun my/--hyprland-focus-by-address (frame)
  "Focus FRAME's Hyprland window, found by pid and title.
Return non-nil if a matching window was found and focused."
  (let* ((title (or (frame-parameter frame 'title)
                    (frame-parameter frame 'name)))
         (active (alist-get 'address (my/--hyprctl-json "activewindow")))
         (matches (seq-filter
                   (lambda (c)
                     (and (eql (alist-get 'pid c) (emacs-pid))
                          (equal (alist-get 'title c) title)))
                   (my/--hyprctl-json "clients")))
         ;; Several frames can share a title; prefer one that isn't
         ;; the window we're leaving.
         (target (or (seq-find (lambda (c)
                                 (not (equal (alist-get 'address c) active)))
                               matches)
                     (car matches))))
    (when target
      (eql 0 (call-process "hyprctl" nil nil nil "dispatch"
                           (format "hl.dsp.focus({ window = \"address:%s\" })"
                                   (alist-get 'address target)))))))

(defun my/--hyprland-set-focus-on-activate (on)
  "Set Hyprland's misc:focus_on_activate to ON (non-nil means true)."
  (call-process "hyprctl" nil nil nil "eval"
                (format "hl.config({ misc = { focus_on_activate = %s } })"
                        (if on "true" "false"))))

(defun my/--hyprland-focus-via-activate (frame)
  "Focus FRAME by letting Hyprland honor Emacs's own focus request.
Turn misc:focus_on_activate on just long enough for the request to
land, then restore its previous value, so other apps still can't
steal focus."
  (let ((was-on (eq t (alist-get 'bool (my/--hyprctl-json
                                        "getoption" "misc:focus_on_activate")))))
    (unless was-on (my/--hyprland-set-focus-on-activate t))
    (select-frame-set-input-focus frame)
    ;; The activation request reaches Hyprland asynchronously.
    (unless was-on
      (run-at-time 0.5 nil #'my/--hyprland-set-focus-on-activate nil))))

(defun my/--focus-frame-window (frame)
  "Make sure the window manager gives keyboard focus to FRAME.
`other-frame' already selects FRAME and asks for focus, which is
enough on X11 and most compositors.  Hyprland ignores that request
\(misc:focus_on_activate is off), so there, focus FRAME's window by
address, and if it can't be found, temporarily allow activation."
  (when (my/--hyprland-p frame)
    (or (my/--hyprland-focus-by-address frame)
        (my/--hyprland-focus-via-activate frame))))

(defun my/prev-frame (&optional count)
  "Select the COUNTth previous frame."
  (interactive "p")
  (other-frame (- (or count 1)))
  (my/--focus-frame-window (selected-frame)))

(defun my/next-frame (&optional count)
  "Select the COUNTth next frame."
  (interactive "p")
  (other-frame (or count 1))
  (my/--focus-frame-window (selected-frame)))

(defun my/mappings-unimpaired ()
  (evil-collection-define-key 'normal 'evil-collection-unimpaired-mode-map
    "[t" #'tab-bar-switch-to-prev-tab
    "]t" #'tab-bar-switch-to-next-tab
    "[f" #'my/prev-frame
    "]f" #'my/next-frame)
  (with-eval-after-load 'evil-leader
    (evil-leader/set-key
      "[t" #'xref-go-back
      "]t" #'xref-find-definitions)))


;;; ============================================================
;;; SEND-TO-TERM
;;; ============================================================

(defun my/mappings-send-to-term ()
  ;; `gz' is an evil operator; evil handles `gzz' as "operator on current
  ;; line" automatically (same convention as dd/yy/cc), so no separate binding.
  (evil-define-key '(normal visual) send-to-term-mode-map
    "gz" #'send-to-term-op))


;;; ============================================================
;;; EGLOT  (mirrors nvim LSP keymap)
;;; ============================================================
;; Layout (same keys / same meaning as nvim lsp_handlers.lua):
;;   gd / gD / gi / gr        definition / declaration / impl / refs (eglot buffers)
;;   [d / ]d                  prev/next diagnostic (global)
;;   <leader>l{h,k,d,r,a,f}   hover, signature, type-def, rename, code action, format
;;   <leader>lA               quickfix code action
;;   <leader>ls / lS          document / workspace symbols
;;   <leader>le               diagnostics on current line   (nvim open_float)
;;   <leader>lq / lQ          buffer list / project picker  (nvim loclist / fzfx)
;;   <leader>lR / lX          restart server / shut down all servers
;;   <leader>lwl              show workspace root
;;   <leader>lt{i,d}          toggle inlay hints / diagnostics
;;
;; Diagnostics commands are backend-agnostic: they use flycheck when it
;; is on (elisp etc.) and flymake otherwise (eglot buffers — flycheck is
;; switched off there by eglot-config.el so there is one source of truth).
;;
;; `gi' and `gd' are default evil bindings (insert-resume,
;; goto-definition); we rebind them only inside eglot-managed buffers
;; via `evil-define-key' on `eglot-mode-map', so normal evil behavior
;; is preserved everywhere else.

(defun my/diag-backend ()
  "Return the active diagnostics backend in this buffer, or nil."
  (cond ((bound-and-true-p flycheck-mode) 'flycheck)
        ((bound-and-true-p flymake-mode)  'flymake)))

(defun my/diag-prev ()
  "Go to the previous diagnostic (flycheck or flymake)."
  (interactive)
  (pcase (my/diag-backend)
    ('flycheck (call-interactively #'flycheck-previous-error))
    ('flymake  (call-interactively #'flymake-goto-prev-error))
    (_ (user-error "No diagnostics backend in this buffer"))))

(defun my/diag-next ()
  "Go to the next diagnostic (flycheck or flymake)."
  (interactive)
  (pcase (my/diag-backend)
    ('flycheck (call-interactively #'flycheck-next-error))
    ('flymake  (call-interactively #'flymake-goto-next-error))
    (_ (user-error "No diagnostics backend in this buffer"))))

(defun my/diag-line ()
  "Echo diagnostics on the current line (nvim `vim.diagnostic.open_float')."
  (interactive)
  (let* ((beg (line-beginning-position)) (end (line-end-position))
         (msgs (pcase (my/diag-backend)
                 ('flycheck (mapcar #'flycheck-error-message
                                    (flycheck-overlay-errors-in beg end)))
                 ('flymake  (mapcar #'flymake-diagnostic-text
                                    (flymake-diagnostics beg end)))
                 (_ (user-error "No diagnostics backend in this buffer")))))
    (if msgs
        (message "%s" (mapconcat #'identity (delete-dups msgs) "\n"))
      (message "No diagnostics on this line"))))

(defun my/diag-list-buffer ()
  "List this buffer's diagnostics (nvim `vim.diagnostic.setloclist')."
  (interactive)
  (pcase (my/diag-backend)
    ('flycheck (flycheck-list-errors))
    ('flymake  (flymake-show-buffer-diagnostics))
    (_ (user-error "No diagnostics backend in this buffer"))))

(defun my/diag-pick-project ()
  "Fuzzy-pick project diagnostics (nvim FzfxLspDiagnostics).
Flycheck has no project-wide view, so it falls back to the buffer list."
  (interactive)
  (pcase (my/diag-backend)
    ('flycheck (flycheck-list-errors))
    (_ (consult-flymake t))))

(defvar-local my/diag--disabled-backend nil
  "Backend turned off by `my/toggle-diagnostics', to restore on re-toggle.")

(defun my/toggle-diagnostics ()
  "Toggle whichever diagnostics backend this buffer uses."
  (interactive)
  (pcase (my/diag-backend)
    ('flycheck (flycheck-mode -1) (setq my/diag--disabled-backend 'flycheck)
               (message "Diagnostics disabled"))
    ('flymake  (flymake-mode -1)  (setq my/diag--disabled-backend 'flymake)
               (message "Diagnostics disabled"))
    (_ (pcase (or my/diag--disabled-backend
                  (if (bound-and-true-p eglot--managed-mode) 'flymake 'flycheck))
         ('flycheck (flycheck-mode 1))
         ('flymake  (flymake-mode 1)))
       (message "Diagnostics enabled"))))

(defun my/eglot-format-buffer-or-region ()
  "Format region if active, else whole buffer (async)."
  (interactive)
  (if (use-region-p)
      (eglot-format (region-beginning) (region-end))
    (eglot-format-buffer)))

(defun my/eglot-toggle-inlay-hints ()
  "Toggle eglot inlay-hints in the current buffer."
  (interactive)
  (if (bound-and-true-p eglot-inlay-hints-mode)
      (progn (eglot-inlay-hints-mode -1) (message "Inlay hints disabled"))
    (eglot-inlay-hints-mode 1) (message "Inlay hints enabled")))

(defun my/eglot-list-workspace-folders ()
  "Print the project root serving as eglot's workspace folder."
  (interactive)
  (if (not (eglot-current-server))
      (message "no eglot server")
    (let ((proj (project-current)))
      (message "project: %s" (and proj (project-root proj))))))

(defun my/mappings-eglot ()
  ;; Buffer-local navigation inside eglot buffers.
  ;;
  ;; Keys marked [e-c] are also set by evil-collection's eglot module
  ;; (modes/eglot/evil-collection-eglot.el); listed here redundantly so
  ;; the full in-eglot keymap is visible in one place. Our definitions
  ;; run after evil-collection's, so these overrides win — most are
  ;; identical so the override is a no-op.
  (evil-define-key '(normal visual) eglot-mode-map
    ;;                                                     ;; source
    (kbd "gd")  #'xref-find-definitions                    ; [e-c] same
    (kbd "gD")  #'eglot-find-declaration                   ; [e-c sets: xref-find-definitions-other-window]
                                                           ;   ours diverges — nvim parity
    (kbd "g5")  #'xref-find-definitions-other-frame        ; [e-c] redundant
    (kbd "C-t") #'xref-go-back                             ; [e-c sets: xref-pop-marker-stack, deprecated alias]
    (kbd "K")   nil                                        ; [e-c sets: eldoc-doc-buffer] — unbound;
                                                           ;   hover is <leader>lh, K falls back to evil-lookup
    (kbd "gr")  #'xref-find-references                     ; [e-c] only when `evil-collection-want-find-usages-bindings'
    ;; Extras not in evil-collection:
    (kbd "gi")  #'eglot-find-implementation)               ; ours

  ;; Diagnostic nav is global (nvim parity): works under flycheck too.
  (evil-define-key '(normal visual) 'global
    (kbd "[d") #'my/diag-prev
    (kbd "]d") #'my/diag-next)

  ;; Global leader bindings (safe: commands error cleanly when no
  ;; server is attached, matching vim.lsp.buf.* behavior).
  (with-eval-after-load 'evil-leader
    (evil-leader/set-key
     ;; <leader>l — LSP actions
     "lh" #'eldoc-doc-buffer             ; hover (K deliberately unbound)
     "lk" #'eldoc                        ; signature help (eldoc shows it)
     "ld" #'eglot-find-typeDefinition
     "lr" #'eglot-rename
     "la" #'eglot-code-actions
     "lA" #'eglot-code-action-quickfix
     "lf" #'my/eglot-format-buffer-or-region
     "ls" #'consult-imenu                ; document symbols (eglot feeds imenu)
     "lS" #'xref-find-apropos            ; workspace symbols (eglot backend)

     ;; <leader>l — diagnostics
     "le" #'my/diag-line
     "lq" #'my/diag-list-buffer
     "lQ" #'my/diag-pick-project

     ;; <leader>l — server lifecycle
     "lR" #'eglot-reconnect
     "lX" #'eglot-shutdown-all

     ;; <leader>lw — workspace (eglot has no add/remove folder)
     "lwl" #'my/eglot-list-workspace-folders

     ;; <leader>lt — toggles (eglot has no code lens, so no ltl)
     "lti" #'my/eglot-toggle-inlay-hints
     "ltd" #'my/toggle-diagnostics)))


;;; ============================================================
;;; AUCTEX
;;; ============================================================

(defun my/mappings-auctex ()
  ;; Mirrors vimtex's LatexTextObjects: ad/id = whole buffer in tex/bib.
  (with-eval-after-load 'evil-textobj-entire
    (add-hook 'LaTeX-mode-hook
              (lambda ()
                (evil-define-key '(visual operator) 'local
                  (kbd "ad") #'evil-entire-entire-buffer
                  (kbd "id") #'evil-entire-entire-buffer)))
    (add-hook 'bibtex-mode-hook
              (lambda ()
                (evil-define-key '(visual operator) 'local
                  (kbd "ad") #'evil-entire-entire-buffer
                  (kbd "id") #'evil-entire-entire-buffer))))
  (with-eval-after-load 'evil-leader
    (evil-leader/set-key
      "mc" #'my/latex-latexmk
      "mv" #'TeX-view
      "mk" #'TeX-kill-job)))


;;; ============================================================
;;; AGENT-SHELL
;;; ============================================================

(defun my/mappings-agent-shell ())

(provide 'package-mappings)
;;; end package-mappings.el
