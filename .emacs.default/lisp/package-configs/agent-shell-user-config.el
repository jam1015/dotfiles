;;; agent-shell-user-config.el --- LLM agents over ACP -*- lexical-binding: t; -*-

;; agent-shell (xenodium) talks to agents via the Agent Client Protocol.
;; Each agent needs its ACP adapter on PATH, e.g. for Claude Code:
;;   npm install -g @agentclientprotocol/claude-agent-acp
;; Auth defaults to your existing `claude' login (subscription).
;;
;; M-x agent-shell                         pick an agent / reuse a shell
;; M-x agent-shell-anthropic-start-claude-code

(use-package agent-shell
  :ensure t                      ; pulls in shell-maker and acp
  :commands (agent-shell agent-shell-anthropic-start-claude-code)
  :init
  ;; Emacs started from the compositor/systemd doesn't source ~/.zshenv, so npm
  ;; global bins (claude-agent-acp) aren't on its PATH otherwise.
  (let ((npm-bin (expand-file-name "~/.npm-global/bin")))
    (when (file-directory-p npm-bin)
      (add-to-list 'exec-path npm-bin)
      (unless (member npm-bin (split-string (or (getenv "PATH") "") ":"))
        (setenv "PATH" (concat npm-bin ":" (getenv "PATH"))))))
  :config
  (setq agent-shell-anthropic-authentication
        (agent-shell-anthropic-make-authentication :login t))
  ;; Give agent-shell agents claude-code-ide's Emacs MCP tools.
  ;; The lambda runs at session start: registers a session for the
  ;; shell's cwd and returns its endpoint.  Uses a claude-code-ide
  ;; internal (`--sessions'), per agent-shell's own docstring example.
  (setq agent-shell-mcp-servers
        '(((name . "emacs")
           (type . "http")
           (headers . ())
           (url . (lambda ()
                    (require 'claude-code-ide)
                    (require 'claude-code-ide-mcp-server)
                    (claude-code-ide-emacs-tools-setup)
                    (let* ((project-dir (agent-shell-cwd))
                           (session-id
                            (format "agent-shell-%s-%s"
                                    (file-name-nondirectory
                                     (directory-file-name project-dir))
                                    (format-time-string "%Y%m%d-%H%M%S"))))
                      (puthash session-id `(:project-dir ,project-dir)
                               claude-code-ide-mcp-server--sessions)
                      (format "http://localhost:%d/mcp/%s"
                              (claude-code-ide-mcp-server-ensure-server)
                              session-id)))))))
  (my/mappings-agent-shell))

(provide 'agent-shell-user-config)
;;; end agent-shell-user-config.el
