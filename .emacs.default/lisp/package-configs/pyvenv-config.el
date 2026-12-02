;;; -*- lexical-binding: t; -*-
;;; pyvenv-config.el --- Minimal Python virtualenv integration

;; pyvenv teaches Emacs to "activate" a Python virtualenv the way
;; `source .venv/bin/activate' does in a POSIX shell: it sets
;; VIRTUAL_ENV, prepends the venv's bin/ to `exec-path' and
;; `process-environment''s PATH.  Subprocesses Emacs launches after
;; that (eshell, M-x compile, M-x run-python, eglot's LSP server)
;; inherit the modified environment.
;;
;; This config is deliberately minimal:
;;   * `pyvenv-mode'          — adds a [venv] indicator to the modeline
;;                              and installs the activate/deactivate
;;                              machinery.
;;   * `pyvenv-tracking-mode' — honors a buffer-local `pyvenv-activate'
;;                              set via `.dir-locals.el', so switching
;;                              into a project buffer auto-switches
;;                              the venv.
;;
;; Everything else (creating venvs, installing packages) happens in
;; eshell with ordinary shell commands.  See the TUTORIAL below.

(use-package pyvenv
  :ensure t
  :defer t
  :commands (pyvenv-activate pyvenv-deactivate pyvenv-workon)
  :config
  (defun my/pyvenv-lighter ()
    "Return a propertized lighter reflecting whether the active venv is real.
Green `[venv:NAME]' means `pyvenv-virtual-env'/bin/python exists and is
executable. Red `[venv:NAME!]' means pyvenv thinks a venv is active but
the path has no usable interpreter — i.e. you pointed it at the wrong dir."
    (when pyvenv-virtual-env-name
      (let* ((py (expand-file-name "bin/python" pyvenv-virtual-env))
             (ok (file-executable-p py))
             (face (if ok 'success 'error))
             (text (format "[venv:%s%s]"
                           pyvenv-virtual-env-name
                           (if ok "" "!"))))
        (propertize text 'face face 'help-echo
                    (format "pyvenv-virtual-env = %s\npython = %s (%s)"
                            pyvenv-virtual-env py
                            (if ok "found" "MISSING"))))))

  ;; `(:eval ...)' inside the value of a mode-line variable is only
  ;; evaluated when the variable is marked risky — otherwise Emacs
  ;; silently drops it as a defense against untrusted file-local
  ;; mode-line injection.  Stock pyvenv's indicator uses only plain
  ;; variable substitution, so this property is not set by default.
  (put 'pyvenv-mode-line-indicator 'risky-local-variable t)
  (setq pyvenv-mode-line-indicator
        '(pyvenv-virtual-env-name (:eval (my/pyvenv-lighter))))
  (pyvenv-mode 1)
  (pyvenv-tracking-mode 1))

(defun my/pyvenv-set-dir-local (project-dir venv-subdir)
  "Record a `pyvenv-activate' entry in PROJECT-DIR's `.dir-locals.el'.
Prompts first for PROJECT-DIR (the directory that will hold
`.dir-locals.el', defaulting to `default-directory'), then for
VENV-SUBDIR inside it (defaulting to `.venv' if that subdirectory
exists).  Creates `.dir-locals.el' if absent, merges into it otherwise."
  (interactive
   (let* ((proj (read-directory-name "Project directory: "
                                     default-directory nil t))
          (default-venv (when (file-directory-p (expand-file-name ".venv" proj))
                          ".venv"))
          (venv (read-directory-name "Venv subdirectory: "
                                     proj default-venv t default-venv)))
     (list proj venv)))
  (let ((dir-locals (expand-file-name ".dir-locals.el" project-dir))
        (value (abbreviate-file-name (file-name-as-directory venv-subdir)))
        (default-directory project-dir))
    (with-current-buffer (find-file-noselect dir-locals)
      (add-dir-local-variable nil 'pyvenv-activate value)
      (save-buffer))
    (message "Set pyvenv-activate = %s in %s" value dir-locals)))

(defun my/python-indent-2 ()
  (setq-local python-indent-offset 2))
(add-hook 'python-mode-hook    #'my/python-indent-2)
(add-hook 'python-ts-mode-hook #'my/python-indent-2)

(provide 'pyvenv-config)

;;; ============================================================
;;; TUTORIAL
;;; ============================================================
;;
;; ---------------------------------------------------------------
;; 1. CREATE A VENV  (eshell — shell command)
;; ---------------------------------------------------------------
;;   cd ~/Documents/DA
;;   python -m venv .venv
;;
;; This is identical to what you would run in bash — `python -m venv'
;; just writes files to disk; no shell state is involved, so eshell
;; runs it fine.
;;
;; In bash you would then do:
;;   source .venv/bin/activate
;; That line is a SHELL SCRIPT that mutates the current shell's
;; environment (PATH, VIRTUAL_ENV, PS1).  Eshell cannot source POSIX
;; shell scripts, which is the whole reason pyvenv exists.
;;
;; ---------------------------------------------------------------
;; 2. ACTIVATE THE VENV  (Emacs command, NOT eshell)
;; ---------------------------------------------------------------
;;   M-x pyvenv-activate RET ~/Documents/DA/.venv RET
;;
;; After this, the modeline shows `[.venv]'.  All future subprocesses
;; launched from Emacs (any eshell buffer, M-x compile, eglot) see
;; the venv's python and installed packages.
;;
;; If you have a `.dir-locals.el' at the project root with:
;;   ((nil . ((pyvenv-activate . "~/Documents/DA/.venv"))))
;; then `pyvenv-tracking-mode' activates the venv automatically the
;; first time you select a buffer under that directory.  Emacs will
;; prompt once to mark the value safe — answer `!' to remember.
;;
;; To switch venvs: `M-x pyvenv-activate' again with a different path.
;; To leave:        `M-x pyvenv-deactivate'.
;;
;; ---------------------------------------------------------------
;; 3. INSTALL PACKAGES  (eshell — shell command)
;; ---------------------------------------------------------------
;; Once the venv is active (step 2), eshell inherits the modified
;; PATH, so plain `pip' already points into the venv.  Still, prefer
;; the fully-qualified form — it works even if PATH is stale:
;;
;;   python -m pip install --upgrade pip
;;   python -m pip install pandas lxml requests
;;   python -m pip list
;;   which python              # sanity check → .../.venv/bin/python
;;
;; Same commands you would run in bash.
;;
;; ---------------------------------------------------------------
;; 4. GUIDING EGLOT CORRECTLY
;; ---------------------------------------------------------------
;; Eglot starts a language-server subprocess the first time you enter
;; a Python buffer.  The subprocess captures PATH and VIRTUAL_ENV AT
;; SPAWN TIME.  That means the ORDER matters:
;;
;;   CORRECT ORDER
;;   -------------
;;   (a) `M-x pyvenv-activate' (or let tracking-mode do it)
;;   (b) Open `solve.py'
;;   (c) Eglot starts → its server inherits the venv's environment →
;;       imports resolve, completions work.
;;
;;   WRONG ORDER
;;   -----------
;;   (a) Open `solve.py'   ← eglot starts under system Python
;;   (b) `M-x pyvenv-activate'
;;   (c) Server is still pinned to the old interpreter.  Completions
;;       and diagnostics will be wrong until you restart it.
;;
;; FIX AFTER THE FACT
;;   Preferred, one step:
;;       M-x eglot-reconnect RET
;;     Internally does a shutdown + fresh connect (eglot.el:1712),
;;     which is what you want after changing the interpreter.  There
;;     is no `eglot-restart' — `eglot-reconnect' IS the restart.  It
;;     takes no prefix arg.
;;
;;   Equivalent two-step, if the server is in a bad state and reconnect
;;   refuses to run:
;;       M-x eglot-shutdown RET
;;       M-x eglot          RET
;;     (`eglot-reconnect' requires a currently-running server, so you
;;      cannot shutdown-then-reconnect — use `M-x eglot' to start fresh.)
;;
;; QUICK CHECKS
;;   M-x eglot-events-buffer   — shows the JSON-RPC traffic.  Look
;;                               for the server's startup message to
;;                               confirm it saw VIRTUAL_ENV.
;;   In the Python buffer, hover an import: if the docstring resolves
;;   to `.../.venv/lib/python3.X/site-packages/...', you are good.
;;
;; RULE OF THUMB
;;   If you ever doubt it, `M-x eglot-reconnect RET'.  One command,
;;   clean restart, no state left over.
;;
;; ---------------------------------------------------------------
;; 5. REFERENCE: COMMAND-BY-COMMAND bash ↔ Emacs
;; ---------------------------------------------------------------
;;   bash                              Emacs
;;   ----                              -----
;;   python -m venv .venv              eshell: python -m venv .venv
;;   source .venv/bin/activate         M-x pyvenv-activate
;;   deactivate                        M-x pyvenv-deactivate
;;   pip install X                     eshell: python -m pip install X
;;   which python                      eshell: which python
;;   workon foo (virtualenvwrapper)    M-x pyvenv-workon
;;
;;; end pyvenv-config.el
