;;; init.el -*- lexical-binding: t; -*-

;; mozc_emacs_helper が存在する環境（Linux/WSL）のみ有効化。macOS では存在しない
;; ためスキップされ、起動エラー（Cannot load mozc）を回避する。
(when (executable-find "mozc_emacs_helper")
  (use-package mozc
    :ensure nil
    :demand t
    :custom (default-input-method "japanese-mozc")))

(when (equal (getenv "GTK_IM_MODULE") "fcitx")
  (blink-cursor-mode -1))

;;; init.el --- Generated from init.org -*- lexical-binding: t; -*-

(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name "straight/repos/straight.el/bootstrap.el" user-emacs-directory))
      (bootstrap-version 7))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

(straight-use-package 'use-package)
(setq straight-use-package-by-default t
      use-package-always-defer t
      use-package-expand-minimally t)

(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-readable-p custom-file)
  (load custom-file nil 'nomessage))

(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))

(require 'my-os)

(dolist (directory (append
                    '("~/.local/bin" "~/.cargo/bin" "~/go/bin" "~/.ghcup/bin"
                      "~/.opam/default/bin" "~/.bun/bin")
                    ;; Homebrew(macOS) の bin。Apple Silicon は /opt/homebrew、
                    ;; Intel は /usr/local。どちらか実在する方だけ通す。
                    (when my/is-mac
                      '("/opt/homebrew/bin" "/usr/local/bin"))))
  (my/add-exec-path (expand-file-name directory)))

(use-package no-littering
  :demand t
  :config
  (setq auto-save-file-name-transforms
        `((".*" ,(no-littering-expand-var-file-name "auto-save/") t))
        backup-directory-alist
        `(("." . ,(no-littering-expand-var-file-name "backup/")))))

(setq gc-cons-threshold (* 64 1024 1024)
      gc-cons-percentage 0.1
      read-process-output-max (* 1024 1024)
      create-lockfiles nil
      make-backup-files t
      backup-by-copying t
      delete-old-versions t
      kept-new-versions 6
      kept-old-versions 2
      version-control t
      sentence-end-double-space nil
      use-short-answers t
      ring-bell-function #'ignore)

(setq-default indent-tabs-mode nil
              tab-width 4
              fill-column 100
              truncate-lines nil)

(global-auto-revert-mode 1)
;; dired バッファも自動更新の対象にする。既定(nil)だと
;; ファイル紐付けバッファだけが見張られ、一覧は g 押下まで古いまま。
;; Emacs 31 ではこの名前のコマンドは存在せず、変数は setq で直接たたく。
;; dired 系は auto-revert-interval（既定5秒）周期で追従する。
(setq global-auto-revert-non-file-buffers t)
(delete-selection-mode 1)
(electric-pair-mode 1)
(save-place-mode 1)
(savehist-mode 1)
(recentf-mode 1)
;; 折り返し行も 1 行と数える相対行番号。C-n（line-move-visual）の移動量と一致する。
(setq display-line-numbers-type 'visual)
(global-display-line-numbers-mode 1)
(column-number-mode 1)

(dolist (hook '(org-mode-hook term-mode-hook shell-mode-hook eshell-mode-hook
                dashboard-mode-hook))
  (add-hook hook (lambda () (display-line-numbers-mode -1))))

(use-package which-key
  :straight nil
  :demand t
  :config (which-key-mode 1))

(use-package helpful
  :bind (("C-h f" . helpful-callable)
         ("C-h v" . helpful-variable)
         ("C-h k" . helpful-key)
         ("C-h x" . helpful-command)
         ("C-h ." . helpful-at-point)))

(use-package general
  :demand t
  :config
  ;; メジャーモードのキーマップより優先させるため override に置く。conf-mode
  ;; （toml-mode などの親）は C-c SPC に conf-space-keywords を割り当てている。
  (general-create-definer my/leader
    :keymaps 'override
    :prefix "C-c SPC")
  (my/leader
    "f f" '(find-file :which-key "find file")
    "f r" '(consult-recent-file :which-key "recent file")
    "b b" '(consult-buffer :which-key "switch buffer")
    "p p" '(project-switch-project :which-key "switch project")
    "p f" '(project-find-file :which-key "project file")
     "s r" '(consult-ripgrep :which-key "ripgrep")
     "s e" '(flycheck-projectile-list-errors :which-key "project errors")
     "s m" '(symon-mode :which-key "system monitor")
     "e n" '(next-error :which-key "next error")
     "e p" '(previous-error :which-key "prev error")
     "e l" '(flycheck-list-errors :which-key "error list")
     "e f" '(my/lsp-diag-list :which-key "diagnostics (consult)")
     "l d" '(xref-find-definitions :which-key "definitions")
     "l r" '(xref-find-references :which-key "references")
     "l i" '(lsp-find-implementation :which-key "implementations")
     "l s" '(consult-lsp-symbols :which-key "workspace symbol")
     "l m" '(consult-imenu :which-key "imenu")
     "l a" '(lsp-execute-code-action :which-key "code action")
     "l n" '(lsp-rename :which-key "rename symbol")
     "l h" '(lsp-inlay-hints-mode :which-key "inlay hints")
    "g g" '(magit-status :which-key "magit")
    "g d" '(difftastic-magit-diff :which-key "difftastic diff")
    "g t" '(git-timemachine :which-key "git time machine")
    "g m" '(git-messenger :which-key "git blame")
    "g l" '(git-link :which-key "git link")
    "t g" '(ghostel-project :which-key "terminal (project root)")
    "t G" '(ghostel :which-key "terminal (current dir)")
    "t t" '(consult-todo :which-key "todo (buffer)")
    "t a" '(consult-todo-all :which-key "todo (all buffers)")
    "t p" '(consult-todo-project :which-key "todo (project)")
    "t o" '(hl-todo-occur :which-key "todo occur")
    "t n" '(hl-todo-next :which-key "next todo")
    "t b" '(hl-todo-previous :which-key "prev todo")
    "k k" '(kubernetes-overview :which-key "kubernetes")
    "o a" '(org-agenda :which-key "agenda")
    "o c" '(org-capture :which-key "capture")
    "o r" '(org-roam-node-find :which-key "roam node")
    "o s" '(my/org-roam-rg :which-key "search notes")
    "r t" '(consult-tramp :which-key "remote files")
    "r r" '(elfeed :which-key "RSS")))

(use-package key-chord
  :demand t
  :custom (key-chord-two-keys-delay 0.1)
  :config
  (key-chord-mode 1)
  (key-chord-define-global "fj" #'view-mode)
  (key-chord-define-global "jf" #'view-mode))

(use-package dmacro
  :demand t
  :config (global-dmacro-mode 1))

(use-package god-mode
  :demand t
  :bind (("<escape>" . god-mode-all)   ; GUI では Esc 1 キーで入る／抜ける
         :map god-local-mode-map
         ("i" . god-mode-all)          ; Vim の insert と同じ感覚で抜ける
         ("." . repeat))
  :config
  ;; global-map に置くと、C-c SPC をコマンドに割り当てたメジャーモード
  ;; （conf-mode 系）で隠れるので、リーダーキーと同じ override に置く。
  (my/leader "k g" '(god-mode-all :which-key "god mode"))
  ;; God mode と読み取り専用は箱カーソル、通常入力は縦棒カーソルで区別する。
  (defun my/god-mode-update-cursor ()
    "God mode の状態に合わせて `cursor-type' を切り替える。"
    (setq cursor-type (if (or god-local-mode buffer-read-only) 'box 'bar)))
  (add-hook 'post-command-hook #'my/god-mode-update-cursor))

(use-package vundo :bind ("C-x u" . vundo))
(use-package rainbow-delimiters :hook (prog-mode . rainbow-delimiters-mode))
(use-package editorconfig :config (editorconfig-mode 1))

(use-package mwim
  :bind ([remap move-beginning-of-line] . mwim-beginning-of-code-or-line))

(autoload 'org-babel-tangle "ob-tangle" nil t)

(defun my/tangle-config-on-save ()
  "Tangle this literate configuration after saving it."
  (when (file-equal-p buffer-file-name
                      (expand-file-name "init.org" user-emacs-directory))
    (org-babel-tangle)))
(add-hook 'org-mode-hook
          (lambda ()
            (when (and buffer-file-name
                       (file-equal-p buffer-file-name
                                     (expand-file-name "init.org" user-emacs-directory)))
              (add-hook 'after-save-hook #'my/tangle-config-on-save nil t))))

(straight-use-package
 '(doom-everforest-theme
   :type git
   :host github
   :repo "Cardoso1994/doom-everforest-theme"))
(add-to-list 'custom-theme-load-path
             (expand-file-name "straight/build/doom-everforest-theme"
                               user-emacs-directory))

;; doom-themes-base.el の face 表は gnus-group-news-low-empty へ
;; :inherit 'gnus-group-news-low を張るが、gnus 既定側は news-low へ
;; :inherit news-low-empty を張るため相互継承の輪になる（upstream 側の不具合）。
;; 両方が face-spec-map に揃うと、ポップアップ枠（corfu/posframe）作成時の
;; face 初期化で "Face inheritance results in inheritance cycle" が
;; signaling され、補完ウィンドウの生成が失敗し続けて *Messages* へ
;; バックトレースが流れ続ける。def-doom-theme はテーマロード時にこの表を
;; 展開するので、展開前に表側をパッチして :inherit を使わない
;; 「base5 色直書き・normal 太さ」（テーマの意図と同一の見た目）へ置換し、
;; 輪の生成そのものを無くす。下の use-package より前（＝テーマ展開前）に
;; 評価される位置に置くこと。
(with-eval-after-load 'doom-themes-base
  (when-let ((entry (assq 'gnus-group-news-low-empty doom-themes-base-faces)))
    (setcdr entry '(:foreground base5 :weight 'normal))))

;; doom-themes（doom-everforest など）は M-x load-theme の候補として残す。
(use-package doom-themes
  :defer t)

;; =M-x load-theme= の候補を増やすための追加テーマ。起動時には有効化せず、
;; autoloads が custom-theme-load-path へ登録するだけに留める。
(use-package cyberpunk-theme
  :defer t)                             ; cyberpunk

(use-package spacemacs-theme
  :defer t)                             ; spacemacs-dark / spacemacs-light

(use-package ef-themes
  :defer t)                             ; ef-dark / ef-light / ef-night など

(use-package catppuccin-theme
  :straight (catppuccin-theme :type git :host github :repo "catppuccin/emacs")
  :defer t
  :custom
  (catppuccin-flavor 'mocha))           ; latte / frappe / macchiato / mocha

;; kanagawa は org-hide へ :inherit org-indent を張るが、org-indent.el の既定
;; spec は org-indent へ :inherit org-hide を張る（upstream 側の不具合）。
;; org-indent が読み込み済みで既定 spec のまま kanagawa を有効化すると、
;; org-hide が org-indent より先に再計算されるため、その時点で輪になり
;; enable-theme が "Face inheritance results in inheritance cycle" で止まる。
;; テーマ face 表はマクロ内にあり事前に差し替えられないので、有効化の直前に
;; org-indent の継承を外し、直後に spec から再計算して本来の値へ戻す。
(defun my/enable-theme-break-org-indent-cycle (orig &rest args)
  "ORIG(`enable-theme') の間だけ org-indent の継承を外す。"
  (if (not (facep 'org-indent))
      (apply orig args)
    (set-face-attribute 'org-indent nil :inherit 'unspecified)
    (unwind-protect
        (apply orig args)
      (dolist (frame (frame-list))
        (face-spec-recalc 'org-indent frame)))))
(advice-add 'enable-theme :around #'my/enable-theme-break-org-indent-cycle)

;; 起動時のテーマ。
(use-package kanagawa-themes
  :straight (kanagawa-themes :type git :host github :repo "Fabiokleis/kanagawa-emacs")
  :demand t                             ; kanagawa-wave / kanagawa-dragon / kanagawa-lotus
  :config
  (load-theme 'kanagawa-wave t))

(use-package atom-one-dark-theme
  :straight (atom-one-dark-theme :type git :host github :repo "jonathanchu/atom-one-dark-theme")
  :defer t)                             ; atom-one-dark

;; 自作テーマ（cyberdream.nvim の Emacs 移植）。別リポジトリから取得する。
(use-package cyberdream
  :straight (cyberdream :type git :host github :repo "wtnqk/cyberdream.el")
  :defer t)                             ; cyberdream / cyberdream-light

;; themes/ をテーマの読み込み先に加える（下のブロックがここへ tangle される）。
(add-to-list 'custom-theme-load-path
             (expand-file-name "themes" user-emacs-directory))

(use-package nerd-icons)
(use-package doom-modeline
  :demand t
  :custom
  (doom-modeline-icon (display-graphic-p))
  (doom-modeline-height 28)
  :config (doom-modeline-mode 1))

(use-package nerd-icons-completion
  :after marginalia
  :config (nerd-icons-completion-mode 1))

(when (display-graphic-p)
  (let* ((size (if my/is-mac 12 14))
         (ascii-font (cond
                      ;; macOS: Hack Nerd Font があれば優先、無ければ Menlo（標準）。
                      (my/is-mac
                       (if (find-font (font-spec :name "Hack Nerd Font"))
                           (format "Hack Nerd Font-%d" size)
                         (format "Menlo-%d" size)))
                      ;; Linux/WSL: HackGen Console NF → Hack。
                      ((find-font (font-spec :name "HackGen Console NF"))
                       (format "HackGen Console NF-%d" size))
                      ((find-font (font-spec :name "Hack"))
                       (format "Hack-%d" size))
                      ;; いずれも無い環境では既定フォントを維持（エラー回避）。
                      (t nil)))
         (jp-font (cond
                   (my/is-mac "Hiragino Sans")
                   ((find-font (font-spec :family "HackGen Console NF"))
                    "HackGen Console NF")
                   ((find-font (font-spec :family "Hack"))
                    "Hack")
                   (t nil))))
    (when ascii-font
      (set-frame-font ascii-font nil t))
    (when jp-font
      (dolist (charset '(japanese-jisx0208 japanese-jisx0212 katakana-jisx0201))
        (set-fontset-font t charset
                          (font-spec :family jp-font)
                          nil 'append)))))

(use-package dimmer
  :straight (dimmer :type git :host github :repo "gonewest818/dimmer.el")
  :demand t
  :custom
  (dimmer-fraction 0.3)
  ;; 前景色だけ落とす。背景を塗るモードだとdoom-modelineや
  ;; 他パッケージのペイン配色と喧嘩する。
  (dimmer-adjustment-mode :foreground)
  (dimmer-use-colorspace :cielab)
  :config
  (dimmer-mode t))

(use-package focus
  :straight (focus :type git :host github :repo "larstvei/Focus")
  :custom
  ;; カーソル移動のたびに再計算せず、少しまとめて更新させる。
  ;; 既定では無効。必要時は =M-x focus-mode= で buffer単位のトグル。
  (focus-update-idle-delay 0.2))

(use-package highlight-indent-guides
  :straight (highlight-indent-guides :type git :host github
                                     :repo "DarthFennec/highlight-indent-guides")
  ;; 常時表示はせず、見たいときに M-x で入れる。
  :commands highlight-indent-guides-mode
  :custom
  ;; 画像で描くので、行の高さが文字より大きくても線が途切れない。
  (highlight-indent-guides-method 'bitmap)
  (highlight-indent-guides-bitmap-function
   #'highlight-indent-guides--bitmap-line)
  ;; カーソル行のブロックのガイドだけ色を変える。
  (highlight-indent-guides-responsive 'top)
  ;; 自動配色はdaemonでは走らず、テーマの指定がそのまま残る。
  (highlight-indent-guides-auto-enabled nil)
  :config
  (defun my/highlight-indent-guides-set-faces (&rest _)
    "Color the indent guides from the current theme's syntax faces."
    ;; kanagawaはcharacter-faceの前景を背景色にしていて線が見えないので、
    ;; 通常の線はコメント色、カーソル行のブロックの線はキーワード色にする。
    (set-face-foreground 'highlight-indent-guides-character-face
                         (face-foreground 'font-lock-comment-face nil t))
    (set-face-foreground 'highlight-indent-guides-top-character-face
                         (face-foreground 'font-lock-keyword-face nil t)))
  (my/highlight-indent-guides-set-faces)
  (add-hook 'enable-theme-functions #'my/highlight-indent-guides-set-faces))

(when my/is-mac
  (setq mac-command-modifier 'meta
        mac-option-modifier 'super))

(use-package vertico
  :demand t
  :custom (vertico-cycle t)
  :config (vertico-mode 1))

(use-package orderless
  :demand t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion)))))

(use-package marginalia :demand t :config (marginalia-mode 1))

(use-package consult
  :bind (("C-s" . consult-line)
         ("C-x b" . consult-buffer)
         ("M-y" . consult-yank-pop))
  :config
  ;; consult-theme のプレビューは minibuffer の post-command-hook で動く。
  ;; その中でエラーが出ると Emacs がフックごと外し、同じ minibuffer セッションでは
  ;; 以降プレビューが一切効かなくなる。エラーを *Messages* に原因付きで記録し、
  ;; フックを外させない。M-x view-echo-area-messages で確認できる。
  (defun my/consult-theme-guard (orig theme &rest args)
    "ORIG(`consult-theme') を実行し、エラーはバックトレース付きで記録して握る。"
    (condition-case nil
        (handler-bind
            ((error (lambda (err)
                      (message "consult-theme(%s) 失敗: %S\n%s" theme err
                               (with-output-to-string
                                 (let ((standard-output standard-output))
                                   (backtrace)))))))
          (apply orig theme args))
      (error nil)))
  (advice-add 'consult-theme :around #'my/consult-theme-guard))
(use-package embark
  :bind (("C-." . embark-act)
         ("C-;" . embark-dwim)
         ("C-h B" . embark-bindings))
  :config
  ;; 候補をウィンドウを選んで開く / 分割して開くアクション（takeokunn流）
  (defmacro my/embark-ace-action (fn)
    `(defun ,(intern (concat "my/embark-ace-" (symbol-name fn))) ()
       (interactive)
       (with-demoted-errors "%s"
         (aw-switch-to-window (aw-select nil))
         (call-interactively (symbol-function ',fn)))))

  (defmacro my/embark-split-action (fn split-type)
    `(defun ,(intern (concat "my/embark-"
                             (symbol-name fn)
                             "-"
                             (car (last (split-string
                                         (symbol-name split-type) "-"))))) ()
       (interactive)
       (funcall #',split-type)
       (call-interactively #',fn)))

  ;; ace-window: 候補を任意ウィンドウへ
  (define-key embark-file-map     (kbd "o") (my/embark-ace-action find-file))
  (define-key embark-buffer-map   (kbd "o") (my/embark-ace-action switch-to-buffer))
  (define-key embark-bookmark-map (kbd "o") (my/embark-ace-action bookmark-jump))

  ;; split window (2: 下に分割、3: 右に分割)
  (define-key embark-file-map     (kbd "2") (my/embark-split-action find-file split-window-below))
  (define-key embark-buffer-map   (kbd "2") (my/embark-split-action switch-to-buffer split-window-below))
  (define-key embark-bookmark-map (kbd "2") (my/embark-split-action bookmark-jump split-window-below))

  (define-key embark-file-map     (kbd "3") (my/embark-split-action find-file split-window-right))
  (define-key embark-buffer-map   (kbd "3") (my/embark-split-action switch-to-buffer split-window-right))
  (define-key embark-bookmark-map (kbd "3") (my/embark-split-action bookmark-jump split-window-right)))
(use-package embark-consult :after (embark consult))
(use-package affe :commands (affe-find affe-grep))

;; wgrep: *grep*バッファを直接編集し、変更を各ファイルへ一括適用できるようにする。
;; grep-modeの起動時にwgrep-setupでwgrep-modeを有効化する。
(use-package wgrep
  :hook (grep-setup-hook . wgrep-setup))

;; TODOコメント: todo-comments.nvim相当。hl-todoでハイライトし、consult-todoで絞り込み検索する。
(use-package hl-todo
  :hook ((prog-mode text-mode conf-mode) . hl-todo-mode)
  :custom
  (hl-todo-keyword-faces
   '(("TODO"  . "#FF8800")
     ("FIXME" . "#FF0000")
     ("HACK"  . "#AA66CC")
     ("NOTE"  . "#2E9AFE")
     ("PERF"  . "#00BFA5")
     ("WARN"  . "#FFC107")
     ("XXX"   . "#FF0000"))))
(use-package consult-todo
  :after (consult hl-todo)
  :commands (consult-todo consult-todo-all consult-todo-project consult-todo-dir))

(use-package corfu
  :demand t
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.2)
  (corfu-cycle t)
  (corfu-on-exact-match nil)
  (corfu-preselect 'prompt)
  :config
  (global-corfu-mode 1))
(use-package cape
  :demand t
  :init
  (add-to-list 'completion-at-point-functions #'cape-file)
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)
  (add-to-list 'completion-at-point-functions #'cape-elisp-block)
  (add-to-list 'completion-at-point-functions #'cape-history)
  (add-to-list 'completion-at-point-functions #'cape-keyword))

(use-package prescient
  :demand t
  :custom (prescient-aggressive-file-save t)
  :config (prescient-persist-mode 1))

(use-package kind-icon
  :after corfu
  :config
  (add-to-list 'corfu-margin-formatters #'kind-icon-margin-formatter))

(setq tab-always-indent 'complete)

(use-package project :straight nil)
(use-package magit
  :commands magit-status
  :custom
  (magit-diff-refine-hunk 'all)
  (magit-diff-paint-whitespace 'untrailing)
  (magit-display-buffer-function #'magit-display-buffer-fullcolumn-most-v1)
  :config
  ;; pushメニューの表示レベルを5にし、-u（--set-upstream）と-o（--push-option）を出す
  (setf (alist-get t (alist-get 'magit-push transient-levels)) 5))
(use-package difftastic
  :demand t
  :custom (difftastic-executable (or (executable-find "difft") "difft"))
  :config
  (require 'difftastic-bindings)
  (difftastic-bindings-mode 1))
(use-package git-modes)
(use-package majutsu
  :straight (:host github :repo "0WD0/majutsu")
  :commands (majutsu majutsu-log))
(use-package magit-gitflow
  :after magit)
(use-package magit-todos
  :after magit
  :config (magit-todos-mode 1))
(use-package git-messenger
  :commands git-messenger)
(use-package git-link
  :commands git-link)
(declare-function diff-hl-magit-post-refresh "diff-hl-magit")

(use-package diff-hl
  :hook ((prog-mode . diff-hl-mode)
         (dired-mode . diff-hl-dired-mode))
  :config
  (with-eval-after-load 'magit
    (when (require 'diff-hl-magit nil t)
      (add-hook 'magit-post-refresh-hook #'diff-hl-magit-post-refresh))))
(use-package git-timemachine
  :commands git-timemachine)

;; Ediff: 操作パネルは別フレームに出し、比較は左右に並べる。
;; merge（コンフリクト解消）では、左に A と B を上下に重ね、右にマージ結果 C を
;; 縦いっぱいに置く（lisp/my-ediff.el）。
;; 終了時は Ediff を始める前のウィンドウ配置へ戻す。
(defvar my/ediff-saved-window-configuration nil
  "Ediff を始める前のウィンドウ配置。")
(use-package my-ediff
  :straight nil
  :commands my/ediff-setup-windows-merge-right)
(use-package ediff
  :straight nil
  :custom
  (ediff-window-setup-function #'my/ediff-setup-windows-merge-right)
  (ediff-split-window-function #'split-window-horizontally)
  (ediff-merge-split-window-function #'split-window-vertically)
  :config
  ;; ediff-quit-hook は既定値に ediff-cleanup-mess を持つため、読み込み後に
  ;; 足す（:hook で先に足すと既定値が入らない）。後片付けの後に戻すよう末尾に置く。
  (add-hook 'ediff-before-setup-hook
            (lambda ()
              (setq my/ediff-saved-window-configuration
                    (current-window-configuration))))
  (add-hook 'ediff-quit-hook
            (lambda ()
              (when (window-configuration-p my/ediff-saved-window-configuration)
                (set-window-configuration my/ediff-saved-window-configuration)
                (setq my/ediff-saved-window-configuration nil)))
            90))

;; コミットメッセージ生成: magit の git-commit バッファと majutsu の説明編集バッファで
;; C-c C-g（C-u でモデルを都度指定）。実装は lisp/my-git-commit.el。
(use-package my-git-commit
  :straight nil
  :commands (my/git-commit-generate-message my/jj-describe-generate-message))

(with-eval-after-load 'git-commit
  (keymap-set git-commit-mode-map "C-c C-g" #'my/git-commit-generate-message))
(with-eval-after-load 'majutsu-jjdescription
  (keymap-set majutsu-jjdescription-mode-map "C-c C-g" #'my/jj-describe-generate-message))

(use-package tramp
  :straight nil
  :custom (tramp-default-method "ssh"))

;; docker-trampは廃止。Tramp 2.7以降に tramp-container として統合され、
;; Emacs 31同梱のTramp 2.8.2なら /usr/share/emacs/31.1/lisp/net/tramp-container.elc
;; がそのまま使える（docker/podman/kubectl/nerdctl/docker-compose）。
;; 接続文字列の意味が変わった点に注意:
;;   旧: /docker:HOST/CONTAINER:   （docker-tramp式）
;;   新: /docker:CONTAINER@HOST:   （tramp-container式。例 /docker:mybox@localhost:）

(use-package consult-tramp
  :straight (:host github :repo "Ladicle/consult-tramp")
  :after consult
  :commands consult-tramp
  :custom
  ;; consult-trampのコンテナ一覧は廃止済みdocker-tramp APIに依存するため無効化。
  ;; コンテナ内ファイルは /docker:名前@ホスト: を直接M-x find-fileする。
  (consult-tramp-enable-docker nil))

(defvar my/hidden-tool-config-regexp
  (rx bos (or ".rumdl.toml" "rumdl.toml"
              ".yamllint" ".yamllint.yaml" ".yamllint.yml"
              (seq (? ".") "markdownlint" (* nonl))
              ".gitleaks.toml" ".taplo.toml" "taplo.toml"
              (seq ".golangci." (or "yml" "yaml" "toml" "json")))
      eos)
  "dired で表示しない、ツール用の設定ファイル名の正規表現。")

(use-package dired
  :straight nil
  :custom
  (dired-dwim-target t)
  (dired-hide-details-hide-symlink-targets nil)
  (dired-listing-switches "-alh")
  (dired-recursive-copies 'always)
  (dired-use-ls-dired nil)
  :hook (dired-mode . (lambda () (display-line-numbers-mode -1))))

;; oil.nvim 風の dired 構成（素の dired ＋小さな拡張）。
;; 以前は dirvish を使っていたが、/ の絞り込み（dirvish-narrow）で一覧が
;; 横にずれる上流バグを設定側で回避できなかったため、2026-11 に外した。
;; 編集→一括適用（d / r / w / q）は下の wdired 設定が担う。
;; - 詳細列（権限・所有者・日付）は既定で隠し、ファイル名中心に表示する
;;   （( で表示切替）。
;; - / はファイル名だけを対象に isearch して行を消さずにジャンプする
;;   （oil の /。C-s で次の一致、RET で確定）。
;; - - で親ディレクトリへ（oil の -。dired 既定の ^ も使える）。
;;   dired 既定の - は negative-argument だが、dired ではほぼ使わない。
;; - 別ディレクトリを開くと元の dired バッファは閉じる（バッファを溜めない）。
(with-eval-after-load 'dired
  (setopt dired-kill-when-opening-new-dired-buffer t)
  (add-hook 'dired-mode-hook #'dired-hide-details-mode)
  (keymap-set dired-mode-map "/" #'dired-isearch-filenames)
  (keymap-set dired-mode-map "-" #'dired-up-directory)
  ;; ディレクトリ作成が +（dired既定）なので、対応するファイル作成。
  ;; dired-create-empty-file は Emacs 31 でも既定未バインド。
  (keymap-set dired-mode-map "C-c i" #'dired-create-empty-file)
  ;; lint などのツール設定ファイルは一覧に出さない（C-x M-o で表示切替）。
  (require 'dired-x)
  (setopt dired-omit-verbose nil)
  (setopt dired-omit-files
          (concat dired-omit-files "\\|" my/hidden-tool-config-regexp))
  (add-hook 'dired-mode-hook #'dired-omit-mode))

;; dired-preview: カーソル位置のファイルを別窓に自動プレビューする
;; （Protesilaos 作、GNU ELPA）。dirvish のプレビューペインの代わり。
;; 大きいファイルやバイナリは既定の除外設定でプレビューしない。
;; プレビューは dired-preview-trigger-commands のコマンド（n/p/C-n/↓ などの
;; 行移動）の後にだけ出る。開いた直後はカーソルが見出し行にあるので出ない。
;; / の検索ジャンプ（isearch-exit）、- の親ディレクトリ移動、TAB の展開後
;; にも出るよう、トリガーに追加する。
(use-package dired-preview
  :hook (dired-mode . dired-preview-mode)
  :custom (dired-preview-delay 0.3)
  :config
  (dolist (cmd '(isearch-exit dired-up-directory dired-subtree-toggle))
    (add-to-list 'dired-preview-trigger-commands cmd)))

;; nerd-icons-dired: dired のファイル名の前にアイコンを出す。
(use-package nerd-icons-dired
  :hook (dired-mode . nerd-icons-dired-mode))

;; dired-subtree: TAB でサブディレクトリをその場に展開・折り畳みする。
(use-package dired-subtree
  :after dired
  :bind (:map dired-mode-map
              ("TAB" . dired-subtree-toggle)))

;; wdired: Diredバッファでファイル名やpermissionを直接編集できるようにする。
;; Emacs標準機能のため取得は不要。diredで「r」を押すと編集モードに入る。
;; oil.nvim型の「ステージ→一括適用」モデル:
;;   d = その行に打ち消し線で削除をステージ（この時点ではまだディスクは無傷。
;;       wdired外で押すと自動でwdiredに入り、以降 r/rename/a/新規作成も
;;       同じくステージ扱いになる）
;;   w = 削除・リネーム・新規作成を一括適用（oilの:w相当）
;;   q = 何も適用せず破棄して閉じる（oilのq相当）
(use-package wdired
  :straight nil
  :custom (wdired-allow-to-change-permissions 'advanced)
  :init
  ;; Emacs 31では confirm-kill-processes が廃止され、プロセス生存バッファの
  ;; killが常時yes/no確認になった（subr.elのprocess-kill-buffer-query-
  ;; function）。diff-hl等の内部一時バッファ（先頭が空白の名前）は
  ;; 無確認で殺し、shell等の目に見えるバッファは従来どおり確認する。
  (defun my/kill-buffer-process-query ()
    "内部（空白始まり名）バッファの確認を省略するkill確認関数。"
    (let ((process (get-buffer-process (current-buffer))))
      (or (not process)
          (not (memq (process-status process) '(run stop open listen)))
          (not (process-query-on-exit-flag process))
          (let ((name (buffer-name (current-buffer))))
            (or (eq ?\s (aref name 0))
                (yes-or-no-p
                 (format "Buffer %s has a running process; kill it? "
                         name)))))))
  (when (fboundp 'process-kill-buffer-query-function)
    (remove-hook 'kill-buffer-query-functions
                 #'process-kill-buffer-query-function)
    (add-hook 'kill-buffer-query-functions
              #'my/kill-buffer-process-query))
  (defface my/oil-strike '((t :inherit dired-flagged :strike-through t))
    "`my/oil-flag-delete' がステージした削除行の表示。"
    :group 'dired-faces)
  (defvar-local my/oil--deletes nil
    "`my/oil-flag-delete' が打った打ち消し線overlayのリスト（バッファローカル）。")
  (defun my/oil--any-flagged-p ()
    "バッファにdiredの削除フラグ（先頭 ?D）が1つでもあればt。"
    (save-excursion
      (goto-char (point-min))
      (catch 'hit
        (while (progn (skip-chars-forward " \t\n\r") (not (eobp)))
          (when (eq ?D (char-after (line-beginning-position)))
            (throw 'hit t))
          (forward-line 1))
        nil)))
  (defun my/oil-flag-delete ()
    "カーソル行のエントリをoil.nvim風に削除ステージする。
画面に打ち消し線が出るだけで、ディスクはまだ何も変わらない。同じ行で
もう一度押すと取消。wdired以外で押した場合は自動でwdired編集に入るため、
rename（行のテキスト編集）や a（ファイル作成）も同じ「w で一括適用」に
載る。適用は `my/wdired-apply'。"
    (interactive)
    (unless (or (derived-mode-p 'dired-mode) (eq major-mode 'wdired-mode))
      (user-error "Dired バッファでのみ使えます"))
    ;; Emacs 31のwdiredは minor-mode変数を持たない（major-modeを
    ;; 'wdired-modeに差し替える実装）ため、状態はmajor-modeで見る。
    (unless (eq major-mode 'wdired-mode)
      (wdired-change-to-wdired-mode))
    (let* ((bol (line-beginning-position))
           (live (seq-filter #'overlay-buffer my/oil--deletes))
           (hit (seq-find (lambda (o)
                            (and (<= (overlay-start o) bol)
                                 (< bol (overlay-end o))))
                          live)))
      (if hit
          (progn
            (delete-overlay hit)
            (setq my/oil--deletes (delq hit my/oil--deletes)))
        (let ((name (dired-get-filename 'no-dir t))
              (file (dired-get-filename nil t)))
          (cond
           ((null file) (user-error "この行にファイル名がありません"))
           ((member name '("." "..")) (user-error "%s は削除できません" name))
           (t
            ;; 絶対パスをステージ時点での名前としてオーバーレイに保持。
            ;; 適用前に同じ行をリネームしても、削除対象は元の名のまま。
            (let ((o (make-overlay bol (line-end-position) nil t t)))
              (overlay-put o 'face 'my/oil-strike)
              (overlay-put o 'priority 90)
              (overlay-put o 'my/oil-file file)
              (push o my/oil--deletes))))))))
  (defun my/wdired-apply ()
    "wdired バッファでステージされた変更をまとめて適用する（oilの:w）。
打ち消し線ステージ分の削除を先に実ファイルへ適用し、続けて
`wdired-finish-edit' を走らせるので、削除とリネームと新規作成が1回のwで
同時に効く。wdired外では、diredフラグ（?D）が残っていれば
`dired-do-flagged-delete'、無ければ本来の
`dired-copy-filename-as-kill'（ファイル名コピー）にフォールバックする。"
    (interactive)
    (cond
     ((eq major-mode 'wdired-mode)
      ;; Emacs 31のwdiredは「行そのものの削除」を削除として検出しない
      ;; （ファイル名テキストの空欄化のみが files-deleted に入り、
      ;; さらに finish-edit 中の revert で行が復活する）。そのため
      ;; 削除はここで dired の削除機構を直接適用してしまう。
      ;; ステージ時の絶対パスをオーバーレイから取るため、適用前に
      ;; 行をリネームしていても削除対象は元のファイル名のまま。
      (let ((fails 0))
        (dolist (ov (sort (seq-filter #'overlay-buffer my/oil--deletes)
                          (lambda (a b) (> (overlay-start a) (overlay-start b)))))
          (when-let ((file (overlay-get ov 'my/oil-file)))
            (condition-case err
                (dired-delete-file file dired-recursive-deletes
                                   delete-by-moving-to-trash)
              ((debug error)
               (cl-incf fails)
               (dired-log "Failed to delete %s:\n%s\n"
                          file (error-message-string err)))))
          (delete-overlay ov))
        (setq my/oil--deletes nil)
        (when (> fails 0)
          (message "%d 件の削除に失敗（*Dired log* 参照）" fails)))
      (wdired-finish-edit))
     ((my/oil--any-flagged-p)
      (dired-do-flagged-delete))
     (t
      (call-interactively #'dired-copy-filename-as-kill))))
  (defun my/wdired-abort-quit ()
    "変更を一切適用せず破棄して閉じる（oilのq）。
ステージ済みの削除・リネーム・新規作成はすべてディスクに触れずに消える。
窓が1つなら dired バッファを奥へ下げ、そうでなければ窓を閉じる。"
    (interactive)
    (unless (eq major-mode 'wdired-mode)
      (user-error "wdired 編集モードではありません"))
    (dolist (ov my/oil--deletes)
      (when (overlay-buffer ov)
        (delete-overlay ov)))
    (setq my/oil--deletes nil)
    (wdired-abort-changes)
    (cond
     ((one-window-p t) (bury-buffer))
     (t (quit-window 'kill))))
  :bind (:map dired-mode-map
              ("r" . wdired-change-to-wdired-mode)
              ("d" . my/oil-flag-delete)
              ("w" . my/wdired-apply))
       (:map wdired-mode-map
              ("d" . my/oil-flag-delete)
              ("w" . my/wdired-apply)
              ("q" . my/wdired-abort-quit)
              ("a" . dired-create-empty-file)))

(use-package diredfl
  :config (diredfl-global-mode 1))

(use-package symon
  :demand t
  :custom (symon-delay 2)
  :config (symon-mode 1))

;; winner-mode: ウィンドウ分割・サイズ変更の履歴を undo/redo する（Emacs標準）。
(use-package winner
  :straight nil
  :demand t
  :config
  (winner-mode 1)
  (global-set-key (kbd "C-c <left>")  #'winner-undo)
  (global-set-key (kbd "C-c <right>") #'winner-redo))

;; ace-window: 番号/キーで任意のウィンドウへ高速移動。標準の C-x o（次ウィンドウ）を置き換える。
(use-package ace-window
  :bind (("C-x o" . ace-window))
  :custom
  (aw-dispatch-always t)
  (aw-scope 'frame)
  (aw-keys '(?a ?s ?d ?f ?g ?h ?j ?k ?l))
  (aw-minibuffer-flag t))

;; zoom-window: 現在のウィンドウを一時的に最大化する。
(use-package zoom-window
  :commands zoom-window-zoom
  :bind (("C-c C-z" . zoom-window-zoom)))

;; tab-bar: プロジェクト単位でタブ（ワークスペース）を管理し、タブをプロジェクト名で自動リネームする。
(use-package tab-bar
  :straight nil
  :demand t
  :bind-keymap (("C-x C-t" . tab-prefix-map))
  :custom
  (tab-bar-close-button-show nil)
  (tab-bar-close-last-tab-choice nil)
  (tab-bar-close-tab-select 'left)
  (tab-bar-new-tab-choice "*scratch*")
  (tab-bar-new-button-show nil)
  (tab-bar-tab-name-truncated-max 12)
  (tab-bar-separator " | ")
  :config
  (tab-bar-mode 1)
  (defun my/tab-bar-rename-tab (&rest _)
    (interactive)
    (let ((proj-name (if-let ((proj (project-current)))
                         (project-name proj)
                       "-")))
      (tab-bar-rename-tab proj-name)))
  (add-hook 'window-selection-change-functions #'my/tab-bar-rename-tab)
  (define-key tab-prefix-map (kbd "r") #'my/tab-bar-rename-tab))

(use-package flycheck
  :demand t
  :custom
  (flycheck-check-syntax-automatically '(save mode-enabled))
  (flycheck-display-errors-delay 0.3)
  :config
  (global-flycheck-mode 1))

(use-package flycheck-pos-tip
  :after flycheck
  :demand t
  :config
  (flycheck-pos-tip-mode 1))

;; consult-flycheck: consult repo 同梱の診断一覧（vertico/orderless/marginalia 乗り）。
;; leader =e f= の非LSPバッファ側フォールバックで使う。
(use-package consult-flycheck :straight t :defer t)

;; leader =e f= の診断一覧。LSP バッファも flycheck に診断が出るので consult-flycheck で足りる。
(defun my/lsp-diag-list ()
  "診断一覧を出す（flycheck の診断を consult で選ぶ）。"
  (interactive)
  (consult-flycheck))

;; nvimのK相当: カーソル位置のドキュメントを出す。LSP のバッファでは lsp-ui-doc の
;; フロート（カーソル位置）を出す（次の操作で消える）。
;; それ以外は通常のウィンドウ（*Help* / eldoc のバッファ）で、q で閉じる。
;; 優先順は LSP hover → elispの完全ドキュメント → eldoc → 無しメッセージ。
;; describe-symbolを全モードで拾うとpythonのlist/map等がelispのdocと
;; 衝突して誤爆するので、elisp派生モードに限定する。
(defun my/doc-symbol ()
  "elisp派生モードでsymbol-at-pointの完全docを出す。無ければnil。"
  (when (derived-mode-p 'emacs-lisp-mode)
    ;; thing-at-pointは文字列を返す。describe-symbolはsymbol必須なので
    ;; fbound/bound実在チェック後にinternする。
    (when-let* ((name (thing-at-point 'symbol 'no-properties))
                (sym (intern-soft name))
                ((or (fboundp sym) (boundp sym))))
      (condition-case nil
          (progn (describe-symbol sym) t)
        ((debug user-error) nil)))))

(defun my/doc-at-point ()
  "カーソル位置のホバー情報を表示する（nvimのK代替）。"
  (interactive)
  (cond
   ;; glance は次の操作で消える（lsp-ui-doc-show / toggle は、show-with-cursor が
   ;; nil だとカーソル移動で消えない）。フロートの中には入らない。
   ((bound-and-true-p lsp-mode) (lsp-ui-doc-glance))
   ((my/doc-symbol))
   ((condition-case nil (progn (eldoc-doc-buffer t) t) (user-error nil)))
   (t (message "カーソル位置のドキュメントはありません"))))

;; 注意: printable文字のKをグローバルバインドすると、Kを明示バインドしていない
;; モード（python/ts/org/elisp等）で大文字Kのタイピングがホバーになる。
;; 競合監査の結果、printableでない =C-c h= に決定。
(global-set-key (kbd "C-c h") #'my/doc-at-point)
(use-package yasnippet
  :demand t
  :custom (yas-snippet-dirs
           (list (expand-file-name "snippets" user-emacs-directory)))
  :config (yas-global-mode 1))
(use-package yasnippet-snippets :after yasnippet)
(use-package consult-yasnippet
  :demand t
  :bind (("C-c y" . consult-yasnippet)
         ("C-c C-y" . consult-yasnippet)))
(declare-function global-treesit-auto-mode "treesit-auto")

(use-package treesit-auto
  :custom (treesit-auto-install 'prompt)
  :config (global-treesit-auto-mode 1))
;; Pkl: tree-sitter ベースのメジャーモード。文法は初回だけ
;; M-x treesit-install-language-grammar RET pkl RET で入れる（git と C コンパイラが必要）。
(use-package pkl-ts-mode
  :straight (pkl-ts-mode :type git :host github
                         :repo "in-the-mood-for-mov/pkl-ts-mode")
  :mode "\\.pkl\\'")
;; 保存時の整形は Apheleia に任せる。oxfmt と mermaid-formatter の登録は
;; 「Markdown と Mermaid の整形」節を参照（TypeScript、Markdown、Mermaid が対象）。
(use-package apheleia
  :commands (apheleia-mode apheleia-global-mode apheleia-format-buffer)
  :hook (after-init . apheleia-global-mode)
  :config
  (let* ((oxfmt (my/resolve-command
                 "oxfmt" (my/mise-bin "oxfmt" "node") (my/bun-bin "oxfmt")))
         ;; mermaid ブロックの整形は vendoring 済みの node スクリプト
         ;; （var/formatters/）。mise の絶対パスを優先し、GUI Emacs の PATH
         ;; 問題の影響を受けないようにする。
         (node (my/resolve-command "node" (my/mise-bin "node")))
         (mermaid-md (expand-file-name "var/formatters/md-mermaid.mjs"
                                       user-emacs-directory))
         (mermaidfmt (expand-file-name
                      "var/formatters/node_modules/.bin/mermaidfmt"
                      user-emacs-directory))
         (use-mermaid-md (and node (file-exists-p mermaid-md))))
    ;; Apheleia 既定の prettier より優先させるため、先頭へ追加する。
    (when oxfmt
      (setf (alist-get 'oxfmt apheleia-formatters)
            (list oxfmt "--stdin-filepath" 'filepath))
      (setf (alist-get 'typescript-mode apheleia-mode-alist) 'oxfmt)
      (dolist (mode '(markdown-ts-mode))
        (setf (alist-get mode apheleia-mode-alist)
              (if use-mermaid-md '(oxfmt mermaid-md) 'oxfmt))))
    (when use-mermaid-md
      (setf (alist-get 'mermaid-md apheleia-formatters)
            (list node mermaid-md)))
    (when (file-executable-p mermaidfmt)
      (setf (alist-get 'mermaidfmt apheleia-formatters) (list mermaidfmt))
      (setf (alist-get 'mermaid-mode apheleia-mode-alist) 'mermaidfmt))))

(use-package f :straight t :defer t)
(use-package markdown-mode :straight t :defer t)

(use-package lsp-mode
  :commands (lsp lsp-deferred)
  :custom
  (lsp-keymap-prefix "C-c l")
  ;; 大規模リポジトリで負荷になりやすいファイル監視は切る。
  (lsp-enable-file-watchers nil)
  ;; 補完 UI は Corfu に任せる（lsp-mode 既定の company を使わない）。
  (lsp-completion-provider :none)
  (lsp-headerline-breadcrumb-enable t)
  (lsp-diagnostics-provider :flycheck)
  (lsp-idle-delay 0.2)
  (lsp-log-io nil)
  ;; gopls の hover は lsp-mode の既定だとコメントの最初の 1 文だけ。全文を出す。
  (lsp-go-hover-kind "FullDocumentation")
  :init
  (defun my/lsp-mode-setup-completion ()
    "lsp-mode の補完候補も Orderless で絞り込む。"
    (setf (alist-get 'styles (alist-get 'lsp-capf completion-category-defaults))
          '(orderless)))
  :hook (lsp-completion-mode . my/lsp-mode-setup-completion))

;; emacs-lsp-booster: lsp-mode とサーバーの間に挟み、JSON を Emacs が速く読める
;; bytecode に変換する外部プログラム（mise の github:blahgeek/emacs-lsp-booster）。
;; 設定は https://github.com/blahgeek/emacs-lsp-booster#configure-lsp-mode のとおり。
;; plist 表現（lsp-use-plists）が前提なので、early-init で LSP_USE_PLISTS を立てている。
(defun lsp-booster--advice-json-parse (old-fn &rest args)
  "Try to parse bytecode instead of json."
  (or
   (when (equal (following-char) ?#)
     (let ((bytecode (read (current-buffer))))
       (when (byte-code-function-p bytecode)
         (funcall bytecode))))
   (apply old-fn args)))

(advice-add (if (progn (require 'json)
                       (fboundp 'json-parse-buffer))
                'json-parse-buffer
              'json-read)
            :around
            #'lsp-booster--advice-json-parse)

(defun lsp-booster--advice-final-command (old-fn cmd &optional test?)
  "Prepend emacs-lsp-booster command to lsp CMD."
  (let ((orig-result (funcall old-fn cmd test?)))
    (if (and (not test?)                             ;; for check lsp-server-present?
             (not (file-remote-p default-directory)) ;; see lsp-resolve-final-command, it would add extra shell wrapper
             lsp-use-plists
             (not (functionp 'json-rpc-connection))  ;; native json-rpc
             (executable-find "emacs-lsp-booster"))
        (progn
          (when-let* ((command-from-exec-path (executable-find (car orig-result))))  ;; resolve command from exec-path (in case not found in $PATH)
            (setcar orig-result command-from-exec-path))
          (message "Using emacs-lsp-booster for %s!" orig-result)
          (cons "emacs-lsp-booster" orig-result))
      orig-result)))

(advice-add 'lsp-resolve-final-command :around #'lsp-booster--advice-final-command)

(use-package lsp-ui
  :after lsp-mode
  :hook (lsp-mode . lsp-ui-mode)
  ;; peek を M-. / M-? に Ctrl を足したキーに置く（移動 / その場でのぞく、の対）。
  ;; lsp-ui のバッファだけの割り当てなので、他のモードの C-M-.（xref-find-apropos）は変わらない。
  ;; LSP のバッファでシンボルを名前で探すのは C-c SPC l s（consult-lsp-symbols）。
  :bind (:map lsp-ui-mode-map
         ("C-M-." . lsp-ui-peek-find-definitions)
         ("C-M-?" . lsp-ui-peek-find-references))
  :custom
  ;; 【実験】hover は lsp-ui-doc のフロート（子フレーム）をカーソル位置に出す。
  ;; カーソル移動だけでは出さず、C-c h（my/doc-at-point）で出す。
  ;; WSLg の pgtk では子フレームが崩れることがあったので、様子を見て判断する。
  (lsp-ui-doc-enable t)
  (lsp-ui-doc-show-with-cursor nil)
  (lsp-ui-doc-show-with-mouse nil)
  (lsp-ui-doc-position 'at-point)
  (lsp-ui-doc-include-signature t)
  ;; 大きさは中身に合わせて変わる。中に入ってスクロールしなくて済むよう、高さの上限は広めにする。
  (lsp-ui-doc-max-width 100)
  (lsp-ui-doc-max-height 40)
  ;; sideline: カーソル行の診断と code action だけを行の右端に出す。hover は出さない。
  (lsp-ui-sideline-enable t)
  (lsp-ui-sideline-show-diagnostics t)
  (lsp-ui-sideline-show-code-actions t)
  (lsp-ui-sideline-show-hover nil)
  (lsp-ui-sideline-delay 0.3)
  ;; peek: 呼び出したときだけ使う（M-. / M-? は Consult の一覧のまま）。
  (lsp-ui-peek-enable t)
  (lsp-ui-peek-always-show t))

;; ワークスペースのシンボル（consult-lsp-symbols）と診断一覧（consult-lsp-diagnostics）。
(use-package consult-lsp
  :after (lsp-mode consult)
  :commands (consult-lsp-symbols consult-lsp-diagnostics consult-lsp-file-symbols))

;; Python は mise で入れた pyright を使う（lsp-mode 本体には pyright の定義が無い）。
(use-package lsp-pyright
  :after lsp-mode
  :demand t)

;; xref 結果（定義/参照/実装/apropos）は Consult 一覧で出す。
(with-eval-after-load 'xref
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref))

(use-package flymake-proc)

(with-eval-after-load 'flycheck
  ;; textlint は npm 系ツール。npx の代わりに bun の bunx で起動する
  ;; （~/.bun/bin は exec-path 節で追加済み）。textlint 自体は
  ;; `bun add -g textlint' で導入する。
  (flycheck-define-checker textlint
    "A linter for prose."
    :command ("bunx" "textlint" "--format" "unix" source-inplace)
    :error-patterns
    ((warning line-start (file-name) ":" line ":" column ": "
              (id (one-or-more (not (any " "))))
              (message (one-or-more not-newline)
                       (zero-or-more "\n" (any " ") (one-or-more not-newline)))
              line-end))
    :modes (org-mode))
  (add-to-list 'flycheck-checkers 'textlint))

(use-package flycheck-elsa
  :after flycheck
  :demand t
  :config
  (with-eval-after-load 'elisp-mode
    (add-hook 'emacs-lisp-mode-hook #'flycheck-elsa-setup)))

(use-package flycheck-projectile
  :after (flycheck projectile)
  :commands flycheck-projectile-list-errors)

(use-package cfn-mode
  :commands cfn-mode
  :config
  (add-to-list 'magic-mode-alist
               '("\\(?:---\\n\\)?AWSTemplateFormatVersion:" . cfn-mode)))

(use-package flycheck-cfn
  :after cfn-mode
  :commands flycheck-cfn-setup
  :hook (cfn-mode . flycheck-cfn-setup))

(use-package avy
  :bind (("M-g c" . avy-goto-char-timer)
         ("M-g w" . avy-goto-word-1)
         ("M-g l" . avy-goto-line)))

(use-package avy-zap
  :after avy
  :bind (("M-z" . avy-zap-to-char)
         ("M-Z" . avy-zap-up-to-char)))

(use-package expand-region
  :bind (("C-=" . er/expand-region)
         ("C--" . er/contract-region)))

(use-package multiple-cursors
  :bind (("C->" . mc/mark-next-like-this)
         ("C-<" . mc/mark-previous-like-this)
         ("C-c C-<" . mc/mark-all-like-this)
         ("C-c C-RET" . mc/edit-lines)))

(use-package smartparens)

;; :bind-keymap は初回のキー入力でパッケージを読み込み、そのキー列を再送する。
;; God mode では再送されるキー列が g ' になってしまい正しく動かないので、
;; 起動時に読み込んでキーマップを直接割り当てる（小さなパッケージなので遅延不要）。
(use-package surround
  :demand t
  :config
  (keymap-global-set "M-'" surround-keymap))

;; 以前は smart-jump を挟んでいたが、smart-jump は LSP 以前のパッケージで、
;; go-mode では godef（未導入）を「成功」扱いにして xref まで届かなかった。
;; M-. / M-, / M-? は Emacs 標準の xref コマンドのままにする。
;; xref-find-references は既定で識別子を聞き返すので、定義ジャンプと同じく
;; カーソル位置の語をそのまま使うようにする（Nvim の gr と同じ 1 打鍵）。
(with-eval-after-load 'xref
  (setq xref-prompt-for-identifier
        '(not xref-find-definitions
              xref-find-definitions-other-window
              xref-find-definitions-other-frame
              xref-find-references)))

(use-package python :straight nil :hook (python-ts-mode . lsp-deferred))
;; go-mode は C-c C-j / C-c C-d を godef（gopls 以前の道具で、未導入）に割り当てている。
;; 同じキーで LSP の定義ジャンプと説明表示が動くようにつなぎ替える。
(use-package go-mode :mode "\\.go\\'" :hook (go-mode . lsp-deferred)
  :bind (:map go-mode-map
         ("C-c C-j" . xref-find-definitions)
         ("C-c C-d" . my/doc-at-point)))
(use-package rust-mode
  :mode "\\.rs\\'"
  :custom (rust-format-on-save t)
  :hook (rust-mode . lsp-deferred))

(use-package typescript-mode
  :mode "\\.ts\\'"
  :hook (typescript-mode . lsp-deferred))
(use-package web-mode
  :mode (("\\.tsx\\'" . web-mode)
         ("\\.jsx\\'" . web-mode)
         ("\\.svelte\\'" . web-mode))
  :hook (web-mode . lsp-deferred))
(use-package svelte-mode :mode "\\.svelte\\'" :hook (svelte-mode . lsp-deferred))

(use-package yaml-mode :mode "\\.ya?ml\\'" :hook (yaml-mode . lsp-deferred))
(use-package toml-mode :mode "\\.toml\\'" :hook (toml-mode . lsp-deferred))
(use-package json-mode :mode "\\.json\\'" :hook (json-mode . lsp-deferred))
(use-package lua-mode :mode "\\.lua\\'" :hook (lua-mode . lsp-deferred))

(use-package erlang :mode "\\.erl\\'" :hook (erlang-mode . lsp-deferred))
(use-package elixir-mode :mode "\\.exs?\\'" :hook (elixir-mode . lsp-deferred))
(use-package gleam-ts-mode :mode "\\.gleam\\'" :hook (gleam-ts-mode . lsp-deferred))
(use-package haskell-mode :mode "\\.hs\\'" :hook (haskell-mode . lsp-deferred))
(use-package tuareg :mode "\\.mli?\\'" :hook (tuareg-mode . lsp-deferred))
(use-package fsharp-mode
  :mode "\\.fs[ix]?\\'"
  :hook (fsharp-mode . lsp-deferred)
  :init
  ;; Markdown のフェンスは言語名 + "-mode" で解決されるため ```fsharp は
  ;; そのまま fsharp-mode になる。よく使われる別名 ```fs / ```fsx / ```f# を足す。
  (with-eval-after-load 'markdown-ts-mode
    (dolist (lang '(fs fsx f\#))
      (add-to-list 'markdown-ts-code-block-modes (list lang 'fsharp-mode)))))
(use-package kotlin-mode :mode "\\.kts?\\'" :hook (kotlin-mode . lsp-deferred))

(use-package sql :straight nil :hook (sql-mode . lsp-deferred))
(use-package typst-ts-mode :mode "\\.typ\\'" :hook (typst-ts-mode . lsp-deferred))

;; Emacs 31.1 未満には内蔵 markdown-ts-mode が無く、require に失敗する。
(when (version<= "31.1" emacs-version)
  ;; 内蔵モードへ .md を割り当てる。
  (use-package markdown-ts-mode
    :straight nil
    :mode "\\.md\\'"
    :hook (markdown-ts-mode . lsp-deferred))
  (use-package markdown-ts-appear
    :straight (:host github :repo "Thysrael/markdown-ts-appear")
    :hook (markdown-ts-mode . markdown-ts-appear-mode)
    :config
    ;; Mermaid図プレビュー。mmdc は bun グローバル。
    ;; Puppeteer はこの環境変数で既存 Chrome を使う（SVG出力は実機確認済み）。
    ;; パスは OS 別コマンド解決経由で実在時のみ設定する。
    (when-let ((chrome (my/resolve-command
                        "google-chrome"
                        (when my/is-mac
                          "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome")
                        "/usr/sbin/google-chrome"
                        "/usr/bin/google-chrome-stable")))
      (setenv "PUPPETEER_EXECUTABLE_PATH" chrome))
    (setopt markdown-ts-appear-diagram-renderers
            (list (cons "mermaid"
                        (lambda (language code theme callback)
                          (markdown-ts-appear-diagram-mmdc
                           language code theme callback
                           (my/resolve-command
                            "mmdc" (my/bun-bin "mmdc")))))))
    ;; 行番号欄の分だけ本文領域は狭いが、パッケージは window-body-width
    ;; （行番号欄を含む幅）を画像の最大幅にする。global-display-line-numbers-mode
    ;; 下では画像が行番号幅ぶん右へはみ出すため、最大幅から行番号幅を引く。
    (defun my/markdown-ts-appear--line-number-width (window)
      "WINDOW に表示中の行番号欄の幅（ピクセル）を返す。"
      (if (and display-line-numbers (window-live-p window))
          (with-selected-window window (line-number-display-width t))
        0))
    (defun my/markdown-ts-appear-diagram-windows-fit (windows)
      "`markdown-ts-appear-diagram--windows' の WINDOWS 幅から行番号幅を引く。"
      (mapcar (lambda (entry)
                (if (numberp (nth 1 entry))
                    (let ((copy (copy-sequence entry)))
                      (setf (nth 1 copy)
                            (max 1 (- (nth 1 entry)
                                      (my/markdown-ts-appear--line-number-width
                                       (car entry)))))
                      copy)
                  entry))
              windows))
    (defun my/markdown-ts-appear-image-widths-fit (widths)
      "`markdown-ts-appear-image--window-widths' の WIDTHS から行番号幅を引く。"
      (mapcar (lambda (entry)
                (if (and (car entry) (numberp (cdr entry)))
                    (cons (car entry)
                          (max 1 (- (cdr entry)
                                    (my/markdown-ts-appear--line-number-width
                                     (car entry)))))
                  entry))
              widths))
    (advice-add 'markdown-ts-appear-diagram--windows :filter-return
                #'my/markdown-ts-appear-diagram-windows-fit)
    (advice-add 'markdown-ts-appear-image--window-widths :filter-return
                #'my/markdown-ts-appear-image-widths-fit)
    ;; wrapped テーブル内のリンクを開けるようにする。
    ;; テーブルのセルは描画用の文字列で、リンクの文字には face / mouse-face /
    ;; help-echo（URL）しか付かず、クリックしても何も起きない。さらに表内では
    ;; RET が次の行への移動になる。そこで、(1) 描画文字列へクリックで開く
    ;; keymap を足し、(2) C-c C-o でカーソル行（表の行）のリンクを開く。
    (defun my/markdown-ts-open-url (url)
      "URL を markdown-ts-mode のリンクボタンと同じ規則で開く。"
      (let ((case-fold-search nil))
        (cond
         ((string-prefix-p "#" url)
          (markdown-ts--follow-fragment (substring url 1)))
         ((string-match-p "\\`mailto:" url)
          (funcall url-mail-command
                   (replace-regexp-in-string "\\`mailto:" "" url)))
         ((string-match-p "\\`[a-z]+:" url) (browse-url url))
         (t (find-file url)))))
    (defun my/markdown-ts-appear-table-link-click (event url)
      "クリックされた EVENT のウィンドウで URL を開く。"
      (let ((window (posn-window (event-start event))))
        (with-selected-window (if (window-live-p window) window (selected-window))
          (my/markdown-ts-open-url url))))
    (defun my/markdown-ts-appear-table-inline-link (original node text)
      "`markdown-ts-appear-table--inline' のリンク文字にクリックで開く keymap を付ける。"
      (let ((result (funcall original node text)))
        (when (and (equal (treesit-node-type node) "inline_link")
                   (> (length result) 0))
          (when-let* ((url (get-text-property 0 'help-echo result)))
            (let ((map (make-sparse-keymap)))
              (define-key map [mouse-1]
                          (lambda (event)
                            (interactive "e")
                            (my/markdown-ts-appear-table-link-click event url)))
              (add-text-properties 0 (length result)
                                   (list 'keymap map 'follow-link t) result))))
        result))
    (advice-add 'markdown-ts-appear-table--inline :around
                #'my/markdown-ts-appear-table-inline-link)
    (defun my/markdown-ts-open-link-at-point ()
      "カーソル位置、なければカーソル行のリンクを開く。複数あれば選ぶ。

表のセルには markdown-inline パーサが無いため、行を正規表現で走査する。"
      (interactive)
      (let ((point (point)) links at-point)
        (save-excursion
          (goto-char (line-beginning-position))
          (while (re-search-forward
                  "\\[\\([^]\n]*\\)\\](\\(?:<\\([^>\n]*\\)>\\|\\([^) \t\n]+\\)\\)[^)\n]*)"
                  (line-end-position) t)
            (unless (eq (char-before (match-beginning 0)) ?!)
              (let ((link (list (match-beginning 0) (match-end 0)
                                (format "%s → %s" (match-string-no-properties 1)
                                        (or (match-string-no-properties 2)
                                            (match-string-no-properties 3)))
                                (or (match-string-no-properties 2)
                                    (match-string-no-properties 3)))))
                (push link links)
                (when (<= (car link) point (cadr link))
                  (setq at-point link))))))
        (setq links (nreverse links))
        (let ((url (cond
                    (at-point (nth 3 at-point))
                    ((null links) (user-error "この行にリンクがありません"))
                    ((null (cdr links)) (nth 3 (car links)))
                    (t (let ((choices (mapcar (lambda (l) (cons (nth 2 l) (nth 3 l)))
                                              links)))
                         (cdr (assoc (completing-read "開くリンク: " choices nil t)
                                     choices)))))))
          (my/markdown-ts-open-url url))))
    (keymap-set markdown-ts-mode-map "C-c C-o" #'my/markdown-ts-open-link-at-point)
    ;; 数式プレビューの手順（既定無効。TeX が入っていない状態での有効化不可）:
    ;; 1. sudo dnf install texlive-latex dvisvgm   (既定エンジン)
    ;; 2. (use-package latex-to-svg-for-markdown :straight t :defer t)
    ;;    で MELPA 版 (>= 0.22.2) を導入
    ;; 3. (setopt markdown-ts-appear-enable-math-preview t)
    ;;    して markdown-ts-appear-mode を入れ直す
    ))

(use-package zig-mode
  :mode "\\.zig\\'"
  :custom (zig-format-on-save nil)
  :hook (zig-mode . lsp-deferred))

(defun my/ansible-maybe-enable ()
  "Enable Ansible support for YAML files in conventional Ansible paths."
  (when (and buffer-file-name
             (string-match-p
              (rx (or "playbook" "/roles/" "/ansible/"))
              (downcase buffer-file-name)))
    (ansible-mode 1)))

(use-package ansible
  :hook (yaml-mode . my/ansible-maybe-enable))
(use-package ansible-doc :after ansible)

(use-package apache-mode
  :mode (("/\\.htaccess\\'" . apache-mode)
         ("/apache2/.*\\.conf\\'" . apache-mode)
         ("/httpd/conf/.*\\.conf\\'" . apache-mode)))
(use-package bazel :mode (("/BUILD\\(?:\\.bazel\\)?\\'" . bazel-mode)
                          ("/WORKSPACE\\'" . bazel-mode)
                          ("\\.bzl\\'" . bazel-mode)))
(use-package conf-mode :straight nil :mode ("\\.cnf\\'" . conf-mode))
(use-package csv-mode :mode (("\\.csv\\'" . csv-mode) ("\\.tsv\\'" . csv-mode)))

(use-package docker-compose-mode
  :mode (("compose\\.ya?ml\\'" . docker-compose-mode)
         ("docker-compose.*\\.ya?ml\\'" . docker-compose-mode)))
(use-package dockerfile-mode
  :mode (("Dockerfile.*\\'" . dockerfile-mode)
         ("\\.dockerfile\\'" . dockerfile-mode)))
(use-package elm-mode :mode "\\.elm\\'" :hook (elm-mode . lsp-deferred))
(use-package fish-mode :mode (("\\.fish\\'" . fish-mode) ("/config\\.fish\\'" . fish-mode)))

(use-package ghostel
  :commands (ghostel ghostel-project ghostel-compile)
  :custom
  (ghostel-module-directory (expand-file-name "var/ghostel/" user-emacs-directory))
  (ghostel-module-auto-install 'download))

;; プロジェクトのルートでターミナルを開くキー（ghostel-project の docstring にある設定）。
;; C-x p t で今のプロジェクト、C-x p p のメニューでは t で選んだプロジェクトのルートに開く。
(with-eval-after-load 'project
  (keymap-set project-prefix-map "t" #'ghostel-project)
  (add-to-list 'project-switch-commands '(ghostel-project "Terminal" ?t) t))

(use-package prism
  :commands (prism-mode prism-whitespace-mode))

(use-package hcl-mode :mode (("\\.hcl\\'" . hcl-mode) ("\\.tfvars\\'" . hcl-mode)))
(use-package ini-mode :mode "\\.ini\\'")
(use-package just-mode :mode (("/[Jj]ustfile\\'" . just-mode) ("\\.just\\'" . just-mode)))

(use-package k8s-mode
  :mode (("/k8s/.*\\.ya?ml\\'" . k8s-mode)
         ("/kubernetes/.*\\.ya?ml\\'" . k8s-mode)
         ("/manifests/.*\\.ya?ml\\'" . k8s-mode))
  :init
  (add-to-list 'magic-mode-alist
               '("\\(?:---[[:space:]]*\\)?apiVersion:[[:space:]]" . k8s-mode))
  :custom (k8s-indent-offset 2)
  :hook ((k8s-mode . yas-minor-mode)
         (k8s-mode . lsp-deferred)))

(defun my/helm-template-maybe-enable ()
  "Enable Go template highlighting inside a Helm chart."
  (when (and buffer-file-name
             (locate-dominating-file buffer-file-name "Chart.yaml"))
    (go-template-helper-mode 1)))

(use-package go-template-helper-mode
  :hook ((yaml-mode . my/helm-template-maybe-enable)
         (k8s-mode . my/helm-template-maybe-enable)))
(use-package kubernetes-helm
  :commands (kubernetes-helm-template kubernetes-helm-install
             kubernetes-helm-upgrade kubernetes-helm-status))
(use-package kubernetes :commands kubernetes-overview)

(use-package mermaid-mode :mode (("\\.mmd\\'" . mermaid-mode) ("\\.mermaid\\'" . mermaid-mode)))
(use-package make-mode :straight nil :mode ("\\.mk\\'" . makefile-mode))
(use-package nginx-mode
  :mode (("nginx\\.conf\\'" . nginx-mode)
         ("/nginx/.*\\.conf\\'" . nginx-mode)))
(use-package scss-mode :mode (("\\.scss\\'" . scss-mode) ("\\.sass\\'" . scss-mode)))

(use-package ssh-config-mode
  :mode (("/\\.ssh/config\\(?:\\.d/.*\\.conf\\)?\\'" . ssh-config-mode)
         ("/sshd?_config\\(?:\\.d/.*\\.conf\\)?\\'" . ssh-config-mode)
         ("/known_hosts\\'" . ssh-known-hosts-mode)
         ("/authorized_keys2?\\'" . ssh-authorized-keys-mode)))
(use-package syslog-mode :mode "\\.log\\'")
(use-package systemd
  :mode (("\\.\\(?:service\\|timer\\|socket\\|mount\\|target\\|path\\|slice\\|scope\\|nspawn\\)\\'"
          . systemd-mode)))
(use-package terraform-mode :mode "\\.tf\\'" :hook (terraform-mode . lsp-deferred))
(use-package tmux-mode :mode (("\\.tmux\\.conf\\'" . tmux-mode) ("/tmux\\.conf\\'" . tmux-mode)))

(use-package org
  :straight nil
  :mode ("\\.org\\'" . org-mode)
  :custom
  (org-directory (expand-file-name "~/00.orgs"))
  (org-agenda-files (list org-directory))
  (org-default-notes-file (expand-file-name "inbox.org" org-directory))
  (org-log-done 'time)
  (org-startup-indented t)
  (org-hide-emphasis-markers t)
  (org-return-follows-link t)
  (org-clock-into-drawer t)
  (org-clock-out-when-done t)
  (org-clock-persist 'history)
  :config
  (org-clock-persistence-insinuate)
  (setq org-capture-templates
        '(("t" "Todo" entry (file+headline org-default-notes-file "Inbox")
           "* TODO %?\n  %U\n  %a")
          ("n" "Note" entry (file+headline org-default-notes-file "Notes")
           "* %?\n  %U\n  %a"))))

(use-package ox-gfm
  :after ox
  :demand t)

(use-package ox-confluence-html
  :straight (ox-confluence-html
             :type git
             :host github
             :repo "Gchouchou/ox-confluence-html")
  :after ox
  :demand t)

(use-package org-modern
  :hook ((org-mode . org-modern-mode)
         (org-agenda-finalize . org-modern-agenda)))

(use-package org-roam
  :custom
  (org-roam-directory (file-truename (expand-file-name "roam" org-directory)))
  (org-roam-db-location (expand-file-name "org-roam.db" no-littering-var-directory))
  :bind (("C-c n f" . org-roam-node-find)
         ("C-c n i" . org-roam-node-insert)
         ("C-c n c" . org-roam-capture))
  :config (org-roam-db-autosync-mode 1))

(defun my/org-roam-rg ()
  "Search all Org-roam notes using ripgrep and Consult."
  (interactive)
  (consult-ripgrep org-roam-directory))

(use-package elfeed
  :commands elfeed
  :custom
  (elfeed-db-directory (expand-file-name "elfeed" no-littering-var-directory))
  (elfeed-show-entry-switch #'display-buffer))
(use-package elfeed-org
  :after elfeed
  :demand t
  :custom (rmh-elfeed-org-files (list (expand-file-name "feeds.org" (or (bound-and-true-p org-directory) "~/00.orgs"))))
  :config (elfeed-org))

(defun my/dashboard-feeds-collect (limit)
  "Return (UNREAD ARTICLES RELEASES ENTRIES) from the Elfeed DB.
ENTRIES holds up to LIMIT newest unread entries without the `releases' tag."
  (let ((unread 0) (releases 0) (entries nil) (n 0))
    (elfeed-db-visit (entry _feed)
      (when (elfeed-tagged-p 'unread entry)
        (cl-incf unread)
        (if (elfeed-tagged-p 'releases entry)
            (cl-incf releases)
          (when (< n limit)
            (push entry entries)
            (cl-incf n)))))
    (list unread (- unread releases) releases (nreverse entries))))

(defun my/dashboard-feeds-open (id)
  "Open the Elfeed entry whose database ID is ID."
  (require 'elfeed)
  (if-let* ((entry (elfeed-db-get-entry id)))
      (elfeed-show-entry entry)
    (user-error "Entry no longer exists")))

(defun my/dashboard-insert-feeds (list-size)
  "Insert unread Elfeed entries (excluding `releases') into the dashboard."
  (when (and (require 'elfeed-db nil t)
             (file-exists-p (expand-file-name "index" elfeed-db-directory)))
    (pcase-let ((`(,unread ,articles ,releases ,entries)
                 (my/dashboard-feeds-collect list-size)))
      (dashboard-insert-section
       (format "Feeds (未読 %d / 記事 %d / releases %d):" unread articles releases)
       entries
       list-size
       'feeds
       (dashboard-get-shortcut 'feeds)
       `(lambda (&rest _) (my/dashboard-feeds-open ',(elfeed-entry-id el)))
       (format "%s  %s  %s"
               (format-time-string "%m/%d" (elfeed-entry-date el))
               (if-let* ((feed (elfeed-entry-feed el)))
                   (truncate-string-to-width (or (elfeed-feed-title feed) "") 20 nil nil "…")
                 "")
               (truncate-string-to-width (or (elfeed-entry-title el) "") 60 nil nil "…"))))))

(use-package dashboard
  :demand t
  :custom
  (dashboard-startup-banner 'logo)
  (dashboard-center-content t)
  (dashboard-items '((recents . 8) (projects . 5) (agenda . 5) (feeds . 5)))
  :config
  (add-to-list 'dashboard-item-generators '(feeds . my/dashboard-insert-feeds))
  (add-to-list 'dashboard-item-shortcuts '(feeds . "f"))
  (dashboard-setup-startup-hook)
  ;; emacs --daemon では引数があるため上の hook が登録されない。
  ;; emacsclient -c で開いたフレームにも dashboard を表示する。
  (setq initial-buffer-choice #'dashboard-open))

(when my/is-wsl
  (setq browse-url-generic-program "wslview"
        browse-url-browser-function
        (if (executable-find "wslview") #'browse-url-generic #'browse-url-default-browser)))

(when my/is-windows
  (setq w32-pass-lwindow-to-system nil
        w32-lwindow-modifier 'super))

(my/clipboard-setup)

(add-hook 'emacs-startup-hook
          (lambda ()
            (message "Emacs ready in %.2fs with %d GCs"
                     (float-time (time-subtract after-init-time before-init-time))
                     gcs-done)))

(let ((site-init (expand-file-name "site/site.el" user-emacs-directory)))
  (when (file-exists-p site-init)
    (condition-case err
        (load site-init nil 'nomessage)
      (error
       (display-warning 'site
                        (format "%s の読み込みに失敗しました: %s"
                                site-init (error-message-string err))
                        :error)))))

;;; init.el ends here
