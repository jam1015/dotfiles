;;; claude-code-ide-config.el --- Claude Code TUI + Emacs IDE bridge -*- lexical-binding: t; -*-

;; Runs the real `claude' TUI in a terminal buffer and acts as its IDE:
;; current file/selection context, ediff for proposed edits, and an MCP
;; server exposing Emacs tools (xref, imenu, treesit, diagnostics, project).
;; That same MCP server is also handed to agent-shell (see
;; agent-shell-user-config.el), so both front-ends get the Emacs tools.
;;
;; M-x claude-code-ide-menu   (SPC a i)

(use-package claude-code-ide
  :ensure (claude-code-ide :host github :repo "manzaltu/claude-code-ide.el")
  :commands (claude-code-ide claude-code-ide-menu)
  :custom
  (claude-code-ide-terminal-backend 'ghostel) ; README's recommended backend
  (claude-code-ide-enable-mcp-server t)
  ;; Ordinary window, not a side window, so evil's C-w split/move/only work.
  (claude-code-ide-use-side-window nil)
  :config
  (claude-code-ide-emacs-tools-setup))

(provide 'claude-code-ide-config)
;;; end claude-code-ide-config.el
