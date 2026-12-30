;;; config.el --- GENERATED from config.org ("Emacs"). Do not edit.  -*- lexical-binding: t; -*-

(setq gc-cons-threshold (* 100 1024 1024)
      read-process-output-max (* 1024 1024)
      inhibit-compacting-font-caches t)

(defconst MJ-windows-p (eq system-type 'windows-nt)
  "Non-nil on Windows.")

(defconst MJ-nix-p
  (let ((lib (locate-library "vertico")))
    (and lib (string-prefix-p "/nix/store/" (file-truename lib))))
  "Non-nil when the Emacs packages are provided by Nix.")

(require 'package)

(let ((gpg (and MJ-windows-p
                (substitute-in-file-name "$USERPROFILE/scoop/shims/gpg.exe"))))
  (when (and gpg (file-exists-p gpg))
    (setq epg-gpg-program gpg)))

(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)          ; harmless on Nix; ensures activation elsewhere

(require 'use-package)
(setq use-package-always-ensure (not MJ-nix-p))

(when MJ-windows-p
  (let ((gnu-find (seq-find #'file-exists-p
                            (list (substitute-in-file-name
                                   "$USERPROFILE/scoop/apps/git/current/usr/bin/find.exe")
                                  "C:/Program Files/Git/usr/bin/find.exe"))))
    (when gnu-find
      (setq find-program gnu-find))))

(setq xref-search-program 'ripgrep)

(setq custom-file (locate-user-emacs-file "custom.el"))

(load (expand-file-name "dotfiles-tangle"
                        (file-name-directory (or load-file-name buffer-file-name)))
      nil 'nomessage)

(defun MJ-open-init-file ()
  "Open the real configuration (config.org)."
  (interactive)
  (find-file MJ-config-file))

(global-set-key (kbd "C-c i") #'MJ-open-init-file)

(defun MJ-tangle-on-save ()
  "Tangle, clean up and stage when config.org itself is saved."
  (when (and buffer-file-name
             (file-equal-p buffer-file-name MJ-config-file))
    (MJ-tangle-config)))

(add-hook 'org-mode-hook
          (lambda ()
            (add-hook 'before-save-hook #'MJ-date-config nil t) ; the #+DATE line
            (add-hook 'after-save-hook #'MJ-tangle-on-save nil t)))

(setq inhibit-startup-message t
      use-short-answers t        ; y/n instead of yes/no everywhere
      history-length 25
      global-auto-revert-non-file-buffers t)

(tool-bar-mode -1)
(recentf-mode 1)
(savehist-mode 1)
(save-place-mode 1)
(global-auto-revert-mode 1)
(repeat-mode 1)                  ; e.g. C-x o o o keeps switching windows

(add-hook 'prog-mode-hook #'electric-pair-local-mode)

(defun my-split-window-right ()
  "Split window with another buffer."
  (interactive)
  (select-window (split-window-right))
  (switch-to-buffer (other-buffer)))

(global-set-key (kbd "C-x 3") #'my-split-window-right)

(defun my-split-window-below ()
  "Split window with another buffer."
  (interactive)
  (select-window (split-window-below))
  (switch-to-buffer (other-buffer)))

(global-set-key (kbd "C-x 2") #'my-split-window-below)

(use-package windmove
  :ensure nil
  :bind (("C-c <left>"  . windmove-left)
         ("C-c <right>" . windmove-right)
         ("C-c <up>"    . windmove-up)
         ("C-c <down>"  . windmove-down))
  :config
  (defvar-keymap MJ-windmove-repeat-map
    :repeat t
    "<left>"  #'windmove-left
    "<right>" #'windmove-right
    "<up>"    #'windmove-up
    "<down>"  #'windmove-down))

(with-eval-after-load 'org
  (dolist (key '("C-c <left>" "C-c <right>" "C-c <up>" "C-c <down>"))
    (keymap-unset org-mode-map key t)))

(load-theme 'deeper-blue t)
;; Built-in alternative worth trying: (load-theme 'modus-vivendi t)

(global-display-line-numbers-mode 1)
(setq display-line-numbers-type 'relative)
(dolist (hook '(shell-mode-hook eshell-mode-hook term-mode-hook
                eat-mode-hook pdf-view-mode-hook))
  (add-hook hook (lambda () (display-line-numbers-mode 0))))

(use-package indent-bars
  :hook ((prog-mode web-mode) . indent-bars-mode)
  :custom
  (indent-bars-treesit-support (and (fboundp 'treesit-available-p)
                                    (treesit-available-p))))

(use-package which-key
  :ensure nil
  :config (which-key-mode))

(use-package vertico
  :init (vertico-mode))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia
  :init (marginalia-mode))

(use-package consult
  :bind (("C-s"   . consult-line)
         ("C-c f" . consult-ripgrep)          ; needs ripgrep
         ("C-x b" . consult-buffer))
  :init
  ;; "Find references" and "go to definition" results through consult.
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref))

(use-package embark
  :bind (("C-." . embark-act))
  :init (setq prefix-help-command #'embark-prefix-help-command))

(use-package embark-consult
  :after (embark consult))

(setq text-mode-ispell-word-completion nil) ; no word-list completion in prose

(use-package corfu
  :init (global-corfu-mode)
  :custom
  (corfu-auto t)
  (corfu-auto-prefix 2)
  (corfu-cycle t))

(use-package cape
  :init (add-hook 'completion-at-point-functions #'cape-file))

(use-package project
  :ensure nil
  :bind-keymap ("C-c p" . project-prefix-map))

(use-package magit
  :bind ("C-x g" . magit-status))

(setq treesit-language-source-alist
      '((python     "https://github.com/tree-sitter/tree-sitter-python")
        (javascript "https://github.com/tree-sitter/tree-sitter-javascript" nil "src")
        (jsdoc      "https://github.com/tree-sitter/tree-sitter-jsdoc" nil "src")
        (kdl        "https://github.com/tree-sitter-grammars/tree-sitter-kdl")
        (css        "https://github.com/tree-sitter/tree-sitter-css")
        (html       "https://github.com/tree-sitter/tree-sitter-html")
        (json       "https://github.com/tree-sitter/tree-sitter-json")
        (nix        "https://github.com/nix-community/tree-sitter-nix")))

(defun MJ-treesit-ready-p (lang)
  "Return non-nil if tree-sitter and the grammar for LANG are available."
  (and (fboundp 'treesit-available-p)
       (treesit-available-p)
       (treesit-language-available-p lang)))

(defun MJ-treesit-install-missing ()
  "Install every grammar in `treesit-language-source-alist' not yet present.
Needs git and a C compiler on PATH."
  (interactive)
  (dolist (entry treesit-language-source-alist)
    (unless (treesit-language-available-p (car entry))
      (treesit-install-language-grammar (car entry)))))

(dolist (m '((python-mode     python-ts-mode python)
             (js-mode         js-ts-mode     javascript)
             (javascript-mode js-ts-mode     javascript)
             (css-mode        css-ts-mode    css)
             (js-json-mode    json-ts-mode   json)))
  (when (MJ-treesit-ready-p (nth 2 m))
    (add-to-list 'major-mode-remap-alist (cons (nth 0 m) (nth 1 m)))))

(defun MJ-eglot-ensure-if (program)
  "Return a hook function that starts eglot only if PROGRAM is on PATH."
  (lambda ()
    (when (executable-find program)
      (eglot-ensure))))

(defun MJ-js-server (&optional _interactive)
  "Return the command for the JavaScript/TypeScript language server.
TypeScript 7 and later contain their own server (`tsc --lsp --stdio');
older versions need the separate typescript-language-server."
  (let ((version (ignore-errors (car (process-lines "tsc" "--version")))))
    (if (and version
             (string-match "Version \\([0-9]+\\)" version)
             (>= (string-to-number (match-string 1 version)) 7))
        '("tsc" "--lsp" "--stdio")
      '("typescript-language-server" "--stdio"))))

(use-package eglot
  :ensure nil
  :bind (:map eglot-mode-map
              ("C-c r" . eglot-rename)          ; same key as with lsp-mode
              ("C-c a" . eglot-code-actions))
  :custom (eglot-autoshutdown t)
  :config
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode) . ("basedpyright-langserver" "--stdio")))
  (add-to-list 'eglot-server-programs
               '((web-mode :language-id "html") . ("vscode-html-language-server" "--stdio")))
  (add-to-list 'eglot-server-programs
               '((LaTeX-mode :language-id "latex") . ("texlab")))
  (add-to-list 'eglot-server-programs
               '(nix-ts-mode . ("nil")))
  ;; [Windows] Accept file-watch requests without watching (see above).
  (when MJ-windows-p
    (cl-defmethod eglot-register-capability
      (_server (_method (eql 'workspace/didChangeWatchedFiles)) _id &rest _)
      "Ignore file-watching requests on Windows."
      nil))
  ;; JavaScript/TypeScript: the server is chosen when a file is opened
  ;; (see MJ-js-server above).
  (add-to-list 'eglot-server-programs
               '(((js-mode            :language-id "javascript")
                  (js-ts-mode         :language-id "javascript")
                  (tsx-ts-mode        :language-id "typescriptreact")
                  (typescript-ts-mode :language-id "typescript")
                  (typescript-mode    :language-id "typescript"))
                 . MJ-js-server))
  ;; Accept, silently, two optional features some servers offer but eglot
  ;; does not need (see above).
  (cl-defmethod eglot-register-capability
    (_server (_method (eql 'workspace/didChangeWorkspaceFolders)) _id &rest _)
    "Ignore workspace-folder registration (single-folder projects)."
    nil)
  (cl-defmethod eglot-register-capability
    (_server (_method (eql 'workspace/didChangeConfiguration)) _id &rest _)
    "Ignore configuration-change registration (eglot sends settings anyway)."
    nil)
  ;; Readable eglot indicator in the mode line, whatever the theme.
  (set-face-attribute 'eglot-mode-line nil :inherit 'mode-line-emphasis))

;; basedpyright: "standard" type checking instead of its strict default.
(setq-default eglot-workspace-configuration
              '(:basedpyright (:analysis (:typeCheckingMode "standard"))))

(add-hook 'python-base-mode-hook (MJ-eglot-ensure-if "basedpyright-langserver"))
(add-hook 'js-base-mode-hook     (MJ-eglot-ensure-if "tsc"))
(add-hook 'css-base-mode-hook    (MJ-eglot-ensure-if "vscode-css-language-server"))
(add-hook 'web-mode-hook         (MJ-eglot-ensure-if "vscode-html-language-server"))
(add-hook 'LaTeX-mode-hook       (MJ-eglot-ensure-if "texlab"))
(add-hook 'nix-ts-mode-hook      (MJ-eglot-ensure-if "nil"))

(use-package flymake
  :ensure nil
  :bind (:map flymake-mode-map
              ("M-n" . flymake-goto-next-error)
              ("M-p" . flymake-goto-prev-error)))

(use-package yasnippet
  :init
  ;; Only the repository's folder; yasnippet-snippets adds its own.
  (setq yas-snippet-dirs
        (list (expand-file-name "live/emacs/snippets" MJ-dotfiles-dir)))
  (yas-global-mode 1))

(use-package yasnippet-snippets)

(defun MJ-reload-snippets (&rest _)
  "After tangling config.org: reload snippets, so new ones work at once."
  (when (bound-and-true-p yas-global-mode)
    (let ((inhibit-message t))          ; keep the tangle report visible
      (yas-reload-all))))

(advice-add 'MJ-tangle-config :after #'MJ-reload-snippets)

(use-package apheleia
  :hook ((python-base-mode js-base-mode css-base-mode web-mode) . apheleia-mode)
  :config
  (setf (alist-get 'python-mode apheleia-mode-alist) 'ruff
        (alist-get 'python-ts-mode apheleia-mode-alist) 'ruff))

(use-package dape
  :commands dape
  :custom (dape-buffer-window-arrangement 'right))

(use-package aggressive-indent
  :hook (emacs-lisp-mode . aggressive-indent-mode))

(use-package paredit
  :hook (emacs-lisp-mode . paredit-mode))

(add-hook 'emacs-lisp-mode-hook (lambda () (electric-pair-local-mode -1)))

(use-package flymake-ruff
  :hook (eglot-managed-mode . (lambda ()
                                (when (and (derived-mode-p 'python-base-mode)
                                           (executable-find "ruff"))
                                  (flymake-ruff-load)))))

(use-package code-cells
  :hook (python-base-mode . code-cells-mode-maybe)
  :bind (:map code-cells-mode-map
              ("C-c C-c" . code-cells-eval)))

(use-package web-mode
  :mode ("\\.html?\\'" . web-mode)
  :hook (web-mode . (lambda () (setq indent-tabs-mode nil)))
  :custom
  (web-mode-markup-indent-offset 2)      ; HTML tags
  (web-mode-css-indent-offset 2)         ; embedded <style>
  (web-mode-code-indent-offset 2))       ; embedded <script>

(use-package css-mode
  :ensure nil
  :custom (css-indent-offset 2))

(use-package js
  :ensure nil
  :custom (js-indent-level 2))

(use-package emmet-mode
  :hook ((web-mode css-base-mode) . emmet-mode)
  :custom (emmet-use-style-tag-and-attr-detection t)
  :config (add-to-list 'emmet-css-major-modes 'css-ts-mode))

(use-package nix-ts-mode
  :if (MJ-treesit-ready-p 'nix)
  :mode "\\.nix\\'")

(use-package kdl-mode
  :if (MJ-treesit-ready-p 'kdl)
  :mode "\\.kdl\\'")

(use-package tex
  :ensure auctex
  :hook ((LaTeX-mode . visual-line-mode)
         (LaTeX-mode . TeX-source-correlate-mode))
  :custom
  (TeX-auto-save t)
  (TeX-parse-self t)
  (TeX-master t)                  ; every file is its own master (see above)
  (TeX-source-correlate-start-server t)
  :config
  (unless MJ-windows-p            ; [NixOS] view PDFs in Emacs with pdf-tools
    (setf (alist-get 'output-pdf TeX-view-program-selection) '("PDF Tools"))
    (add-hook 'TeX-after-compilation-finished-functions
              #'TeX-revert-document-buffer)))

(defun MJ-yas-expand-maybe ()
  "Expand a yasnippet before point; return non-nil if one was expanded.
Used in `cdlatex-tab-hook' so snippets work in LaTeX buffers."
  (when (bound-and-true-p yas-minor-mode)
    (let ((yas-fallback-behavior 'return-nil))
      (yas-expand))))

(use-package cdlatex
  :hook ((LaTeX-mode . turn-on-cdlatex)
         (org-mode   . turn-on-org-cdlatex))
  :config
  (add-hook 'cdlatex-tab-hook #'MJ-yas-expand-maybe))

(use-package citar
  :custom
  (citar-bibliography '("~/path/to/your/references.bib")))   ; adjust

(unless MJ-windows-p
  (use-package pdf-tools
    :init (pdf-loader-install)))

(defun MJ-jinx-web-mode ()
  "Spell-check the prose of a web-mode buffer (reveal.js slides)."
  (setq-local jinx-include-faces nil) ; not only comments and strings
  (jinx-mode 1))

(unless MJ-windows-p
  (use-package jinx
    :hook ((text-mode . jinx-mode)
           (web-mode  . MJ-jinx-web-mode))
    :bind ("M-$" . jinx-correct)
    :custom (jinx-languages "en_US nl_NL")
    :config
    ;; web-mode: skip markup, CSS and JavaScript; check the slide text.
    (add-to-list 'jinx-exclude-faces
                 '(web-mode web-mode-html-tag-face
                            web-mode-html-tag-bracket-face
                            web-mode-html-attr-name-face
                            web-mode-html-attr-equal-face
                            web-mode-html-attr-value-face
                            web-mode-html-entity-face
                            web-mode-doctype-face
                            web-mode-css-selector-face
                            web-mode-css-property-name-face
                            web-mode-function-name-face
                            web-mode-variable-name-face
                            web-mode-keyword-face
                            web-mode-builtin-face
                            web-mode-constant-face
                            web-mode-type-face
                            web-mode-string-face))))

(when MJ-windows-p
  (use-package flyspell
    :ensure nil
    :if (or (executable-find "hunspell") (executable-find "aspell"))
    :hook (LaTeX-mode . flyspell-mode)))

(use-package org
  :ensure nil
  :hook (org-mode . visual-line-mode)
  :custom
  ;; Keep code blocks exactly as written: no extra 2-space indentation
  ;; after editing a block, and Python's indentation is never touched.
  (org-src-preserve-indentation t)
  :config
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((emacs-lisp . t) (python . t) (latex . t))))

(defun MJ-org-kill-list-item (&optional delete)
  "Kill the list item at point, sub-items included, and renumber the list.
With a prefix argument, DELETE the item instead of saving it to the kill ring."
  (interactive "P")
  (let ((item (or (org-in-item-p) (user-error "Not in a list item"))))
    (goto-char item)
    (let ((struct (org-list-send-item item (if delete 'delete 'kill)
                                      (org-list-struct))))
      (org-list-write-struct struct (org-list-parents-alist struct))
      (org-update-checkbox-count-maybe))))

(with-eval-after-load 'org
  (define-key org-mode-map (kbd "C-c k") #'MJ-org-kill-list-item))

(unless MJ-windows-p
  (use-package jupyter
    :after org
    :config
    (org-babel-do-load-languages
     'org-babel-load-languages
     (append org-babel-load-languages '((jupyter . t))))))

(use-package org-re-reveal
  :after org
  :custom
  (org-re-reveal-root ".")
  (org-re-reveal-revealjs-version "4"))

(setq org-todo-keywords '((sequence "TODO" "|" "DONE" "CANCELLED"))
      org-log-done 'time)

(setq org-refile-targets '((nil :maxlevel . 3)) ; this file, levels 1-2
      org-refile-use-outline-path 'file         ; targets as ToDo.org/Topic/...
      org-outline-path-complete-in-steps nil    ; complete the path in one go
      org-refile-allow-creating-parent-nodes 'confirm) ; new heading: ask first

(defun MJ--org-subtree-open-p ()
  "Non-nil if a heading below the one at point has a not-done keyword."
  (save-excursion
    (org-back-to-heading t)
    (let ((end (save-excursion (org-end-of-subtree t t) (point)))
          open)
      (forward-line 1)
      (while (and (not open)
                  (re-search-forward org-outline-regexp-bol end t))
        (when (member (org-get-todo-state) org-not-done-keywords)
          (setq open t)))
      open)))

(defun MJ--org-archive-goto-path (path)
  "Find or make the chain of headings PATH (titles, from level 1 down).
Work in the current buffer; leave point at the start of the line where a
new last child of the final heading goes, and return that heading's level
\(0 for an empty PATH, meaning the end of the buffer)."
  (goto-char (point-min))
  (let ((level 0)
        (end (point-max)))
    (dolist (title path)
      (let ((child-re (format "^\\*\\{%d\\}[ \t]" (1+ level)))
            found)
        ;; A direct child of the heading reached so far, with this title?
        (while (and (not found) (re-search-forward child-re end t))
          (when (equal (car (last (org-get-outline-path t))) title)
            (setq found t)))
        (unless found               ; not there yet: make it, as last child
          (goto-char end)
          (unless (bolp) (insert "\n"))
          (insert (make-string (1+ level) ?*) " " title "\n")
          (forward-line -1))
        (org-back-to-heading t)
        (setq level (1+ level)
              end (save-excursion (org-end-of-subtree t t) (point)))
        (forward-line 1)))
    (goto-char end)
    (unless (bolp) (insert "\n"))
    level))

(defun MJ--org-archive-subtree-with-path (archive)
  "Move the subtree at point to the file ARCHIVE, under the same parents.
The parent headings are made in ARCHIVE when missing, and stay here."
  (org-back-to-heading t)
  (let ((path (org-get-outline-path))
        (source (abbreviate-file-name buffer-file-name)))
    ;; Record where it came from, as Org's own archiving does.
    (org-entry-put nil "ARCHIVE_TIME" (format-time-string "%Y-%m-%d %a %H:%M"))
    (org-entry-put nil "ARCHIVE_FILE" source)
    (org-entry-put nil "ARCHIVE_OLPATH" (mapconcat #'identity path "/"))
    (org-back-to-heading t)
    (let* ((beg (point))
           (end (save-excursion (org-end-of-subtree t t) (point)))
           (tree (buffer-substring beg end)))
      (with-current-buffer (find-file-noselect archive)
        (unless (derived-mode-p 'org-mode) (org-mode))
        (save-excursion
          (save-restriction
            (widen)
            (org-paste-subtree (1+ (MJ--org-archive-goto-path path)) tree))))
      ;; Not `org-cut-subtree': the kill ring and clipboard stay as they are.
      (delete-region beg end))))

(defun MJ-org-archive-done ()
  "Archive every finished entry of this Org file, at any level.
An entry is finished when its keyword is DONE or CANCELLED and nothing
below it is still open.  It moves, with everything below it, to
NAME-archive.org next to this file, under the same chain of parent
headings, which are made there when missing; the parents stay here.  A
finished entry with an open entry below it stays, but its finished
entries below are archived.  Both files are saved."
  (interactive)
  (unless (derived-mode-p 'org-mode)
    (user-error "Not in an Org file"))
  (let* ((file (or buffer-file-name (user-error "This buffer has no file")))
         (archive (concat (file-name-sans-extension file) "-archive.org"))
         (count 0)
         (kept 0))
    (org-map-entries
     (lambda ()
       (if (MJ--org-subtree-open-p)
           (setq kept (1+ kept))
         (MJ--org-archive-subtree-with-path archive)
         (setq count (1+ count))
         ;; The entry is gone: continue from what now stands in its place.
         (setq org-map-continue-from (line-beginning-position))))
     "/DONE|CANCELLED" 'file)
    (when (> count 0)
      (with-current-buffer (find-file-noselect archive) (save-buffer))
      (save-buffer))
    (message "Archived %d entr%s to %s%s" count (if (= count 1) "y" "ies")
             (file-name-nondirectory archive)
             (if (> kept 0)
                 (format "; kept %d finished one%s with open items below"
                         kept (if (= kept 1) "" "s"))
               ""))))

(defconst MJ-todo-file (expand-file-name "~/Documents/ToDo/ToDo.org")
  "The to-do list (state: not in the repository).")

(unless MJ-windows-p
  (setq org-capture-templates
        `(("t" "To-do" entry (file+headline ,MJ-todo-file "Inbox")
           "* TODO %?")))

  (defun MJ-open-todo-file ()
    "Open the to-do list."
    (interactive)
    (find-file MJ-todo-file))

  (global-set-key (kbd "C-c c") #'org-capture)
  (global-set-key (kbd "C-c t") #'MJ-open-todo-file)

  (defun MJ--todo-capture-frame-p ()
    "Non-nil in the frame that Mod+A and the bar open for a new to-do."
    (equal (frame-parameter nil 'name) "todo-capture"))

  (defun MJ--todo-capture-fill-frame ()
    "In the to-do frame, show only the capture."
    (when (MJ--todo-capture-frame-p)
      (delete-other-windows)))

  (defun MJ--todo-capture-close-frame ()
    "Close the to-do frame once the capture is filed or cancelled."
    (when (MJ--todo-capture-frame-p)
      (delete-frame)))

  (add-hook 'org-capture-mode-hook #'MJ--todo-capture-fill-frame)
  (add-hook 'org-capture-after-finalize-hook #'MJ--todo-capture-close-frame)

  (defun MJ--todo-tell-bar ()
    "After the to-do list is saved, let the bar count again (signal 9)."
    (when (and buffer-file-name
               (file-equal-p buffer-file-name MJ-todo-file))
      (call-process "pkill" nil 0 nil "-RTMIN+9" "waybar")))

  (add-hook 'after-save-hook #'MJ--todo-tell-bar))

(defun MJ-series-sort-by-rating ()
  "Sort the series in this Org file by RATING, highest first.
Series without a rating come last."
  (interactive)
  (unless (derived-mode-p 'org-mode)
    (user-error "Not in an Org file"))
  ;; The table makes the text read-only: close it, sort, open it again.
  (let ((table (bound-and-true-p org-columns-overlays)))
    (when table (org-columns-quit))
    (save-excursion
      (goto-char (point-min))
      (org-sort-entries
       nil ?F                           ; F: by a function, reversed
       (lambda () (string-to-number (or (org-entry-get nil "RATING") "0")))
       #'<))
    (when table
      (goto-char (point-min))
      (org-columns))))

(defun MJ-series-update-count ()
  "Fill in the \"# Count:\" line at the top of a series list, if there is one."
  (when (derived-mode-p 'org-mode)
    (org-with-wide-buffer
     (goto-char (point-min))
     (when (re-search-forward "^# Count:.*$" (min (point-max) 2000) t)
       (let ((line (match-beginning 0)) (end (match-end 0)) (total 0) counts)
         (org-map-entries
          (lambda ()
            (when (= (org-current-level) 1)
              (setq total (1+ total))
              (let ((state (or (org-get-todo-state) "no status")))
                (setf (alist-get state counts 0 nil #'equal)
                      (1+ (alist-get state counts 0 nil #'equal)))))))
         (let ((new (format "# Count: %d series (%s)" total
                            (mapconcat (lambda (c) (format "%d %s" (cdr c) (downcase (car c))))
                                       (sort counts (lambda (a b) (> (cdr a) (cdr b))))
                                       ", "))))
           (unless (string= new (buffer-substring-no-properties line end))
             (delete-region line end)
             (goto-char line)
             (insert new))))))))

(add-hook 'org-mode-hook
          (lambda () (add-hook 'before-save-hook #'MJ-series-update-count nil t)))

(unless MJ-windows-p
  (use-package eat
    :commands eat))

(unless MJ-windows-p
  (use-package mu4e
    :ensure nil                               ; part of mu, installed by Nix
    :if (executable-find "mu")
    :commands mu4e
    :bind ("C-c m" . mu4e)
    :custom
    (mail-user-agent 'mu4e-user-agent)
    (mu4e-get-mail-command "mbsync -a")       ; U fetches now
    (mu4e-update-interval nil)                ; the systemd timer fetches
    (mu4e-change-filenames-when-moving t)     ; required with mbsync
    (mu4e-drafts-folder "/work/Drafts")
    (mu4e-sent-folder "/work/Sent Items")
    (mu4e-trash-folder "/work/Deleted Items")
    (mu4e-refile-folder "/work/Archive")
    (mu4e-sent-messages-behavior 'delete)     ; Exchange files sent mail itself
    (message-send-mail-function #'message-send-mail-with-sendmail)
    (sendmail-program (executable-find "msmtp"))
    (message-sendmail-envelope-from 'header)
    :config
    (require 'mu4e-icalendar)                 ; accept or decline invitations
    (mu4e-icalendar-setup)))

(let ((installed-this-session package-selected-packages))
  (load custom-file 'noerror 'nomessage)
  (setq package-selected-packages
        (delete-dups (append installed-this-session package-selected-packages))))

(use-package envrc
  :if (executable-find "direnv")
  :hook (after-init . envrc-global-mode))

;;; config.el ends here
