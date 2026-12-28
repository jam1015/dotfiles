;;; -*- lexical-binding: t; -*-
;;; eglot-config.el --- Eglot setup mirroring the nvim LSP config

;; Mirrors ~/.config/nvim/lua/plugin_configs/lsp — same servers, same
;; filetype-to-server routing, same key layout translated to evil.
;;
;; Eglot ships `eglot-server-programs' covering most of what nvim's
;; servers.lua did (texlab, clangd, pyright-alternatives, ts, bash,
;; R, lua, yaml, html, css, json, vim). We only add entries for
;; servers eglot doesn't already know about or where we want to
;; extend the mode list.

(use-package eglot
  :ensure nil                           ; built-in since Emacs 29
  :defer t
  :hook
  ;; Auto-start eglot for the filetypes nvim covered. Only modes
  ;; eglot knows a server for (either from its defaults or from the
  ;; additions below).
  ((typescript-mode         . eglot-ensure)
   (typescript-ts-mode      . eglot-ensure)
   (tsx-ts-mode             . eglot-ensure)
   (js-mode                 . eglot-ensure)
   (js-ts-mode              . eglot-ensure)
   (js-jsx-mode             . eglot-ensure)
   (jsx-ts-mode             . eglot-ensure)
   (c-mode                  . eglot-ensure)
   (c-ts-mode               . eglot-ensure)
   (c++-mode                . eglot-ensure)
   (c++-ts-mode             . eglot-ensure)
   (objc-mode               . eglot-ensure)
   (cuda-mode               . eglot-ensure)
   (python-mode             . eglot-ensure)
   (python-ts-mode          . eglot-ensure)
   (json-mode               . eglot-ensure)
   (json-ts-mode            . eglot-ensure)
   (jsonc-mode              . eglot-ensure)
   (css-mode                . eglot-ensure)
   (css-ts-mode             . eglot-ensure)
   (html-mode               . eglot-ensure)
   (mhtml-mode              . eglot-ensure)
   (sh-mode                 . eglot-ensure)
   (bash-ts-mode            . eglot-ensure)
   (lua-mode                . eglot-ensure)
   (lua-ts-mode             . eglot-ensure)
   (ess-r-mode              . eglot-ensure)
   (r-ts-mode               . eglot-ensure)
   (julia-mode              . eglot-ensure)
   (yaml-mode               . eglot-ensure)
   (yaml-ts-mode            . eglot-ensure)
   (vimrc-mode              . eglot-ensure)
   (tex-mode                . eglot-ensure)
   (LaTeX-mode              . eglot-ensure)
   (plain-tex-mode          . eglot-ensure)
   (bibtex-mode             . eglot-ensure))

  :custom
  (eglot-autoshutdown t)
  (eglot-sync-connect 0)                ; async connect, don't block UI
  (eglot-send-changes-idle-time 0.15)   ; matches nvim debounce_text_changes=150
  (eglot-events-buffer-size 0)          ; keep events buffer empty for perf
  (flymake-no-changes-timeout 0.2)

  :config
  ;; ---- additions to eglot-server-programs ----------------------------
  ;; Only what eglot's defaults don't cover.
  (dolist (entry
           '(;; julials — not in eglot defaults
             ((julia-mode)
              . ("julia" "--startup-file=no" "--history-file=no"
                 "-e" "using LanguageServer; runserver()"))
             ;; Extend clangd's mode list with cuda-mode (eglot's
             ;; default stops at objc-mode).
             ((c-mode c-ts-mode c++-mode c++-ts-mode objc-mode cuda-mode)
              . ("clangd"))
             ;; r-ts-mode derives from ess-mode, not ess-r-mode, so
             ;; eglot's default R entry doesn't match it.
             ((r-ts-mode)
              . ("R" "--slave" "-e" "languageserver::run()"))))
    (add-to-list 'eglot-server-programs entry))

  ;; Notes on what we are NOT configuring:
  ;;   - emmet-ls: eglot is single-server-per-mode by default, so you
  ;;     can't run it alongside the html/css/ts/tsx servers the way
  ;;     nvim did. If you want emmet behavior, use the `emmet-mode'
  ;;     package (expand-abbrev style) instead.
  ;;   - eslint: nvim ran it as a second server alongside ts_ls. Same
  ;;     single-server limitation. Use `flymake-eslint' if you want
  ;;     eslint diagnostics in eglot buffers.
  ;;   - pyright pin: eglot's default runs `eglot-alternatives' over
  ;;     basedpyright -> pyright -> pylsp -> ... Whichever is on PATH
  ;;     wins. If you want to force pyright, put only pyright on PATH
  ;;     or add an explicit entry here.

  ;; ---- diagnostic / UI tuning (mirrors nvim handler setup) -----------
  ;; nvim had virtual_text=false. Emacs's flymake equivalent: no inline
  ;; overlays, use fringe indicators + echo area + eldoc.
  (setq-default flymake-indicator-type 'fringes)

  ;; One diagnostics source per buffer: flycheck is on for all prog-mode
  ;; buffers (flycheck-config.el), but eglot reports through flymake.
  ;; Turn flycheck off while eglot manages the buffer; restore it if
  ;; eglot lets go (shutdown / reconnect turns managed-mode off then on).
  (add-hook 'eglot-managed-mode-hook
            (lambda ()
              (when (fboundp 'flycheck-mode)
                (flycheck-mode (if (eglot-managed-p) -1 1)))))

  (my/mappings-eglot))

(provide 'eglot-config)
;;;end eglot-config.el

;; ============================================================
;; SYSTEM INSTALL  (no Mason for Emacs — install these yourself)
;; ============================================================
;;
;; pacman -S clang lua-language-server texlab yaml-language-server \
;;           bash-language-server typescript-language-server pyright
;;
;; npm -g i  vim-language-server emmet-ls vscode-langservers-extracted
;;
;; julia -e 'using Pkg; Pkg.add("LanguageServer")'
;; R     -e 'install.packages("languageserver")'
;;
;; (vscode-langservers-extracted ships: vscode-html-language-server,
;;  vscode-css-language-server, vscode-json-language-server,
;;  vscode-eslint-language-server.)
