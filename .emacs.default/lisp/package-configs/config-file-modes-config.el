;;; -*- lexical-binding: t; -*-
;; Major modes for system/config file types that Emacs doesn't recognize
;; out of the box (Vim ships syntax files for these; Emacs leaves them to
;; packages), so they open with highlighting instead of `fundamental-mode'.

;; Built in: generic highlighting modes for fstab, hosts, passwd, resolv.conf,
;; Apache/Samba configs, X resources, etc.
(require 'generic-x)

;; systemd unit files (.service, .timer, .socket, .mount, drop-ins, ...):
;; highlighting, directive completion, and doc lookup.
(use-package systemd
  :defer t)

;; .gitconfig, .gitignore, .gitattributes, .git/info/exclude, ...
(use-package git-modes
  :defer t)

;; ~/.ssh/config, sshd_config, known_hosts, authorized_keys
(use-package ssh-config-mode
  :defer t)

(provide 'config-file-modes-config)
;;;end config-file-modes-config.el
