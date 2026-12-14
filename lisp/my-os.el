;;; my-os.el --- OS 判定、外部コマンド解決、システムクリップボード連携。 -*- lexical-binding: t; -*-

;; この設定ディレクトリ専用の自作ロジック。init.org から読み込まれる。
;; 識別子は `my/' 接頭辞のまま。パッケージ化する際は接頭辞を
;; `my-os-' へ改名すること。

;;; Commentary:

;; OS 判定、外部コマンド解決、システムクリップボード連携。

;;; Code:

(require 'seq)

;;; OS 判定

(defconst my/is-mac (eq system-type 'darwin))
(defconst my/is-windows (eq system-type 'windows-nt))
(defconst my/is-linux (eq system-type 'gnu/linux))
(defconst my/is-wsl
  (and my/is-linux
       (or (getenv "WSL_DISTRO_NAME")
           (string-match-p "microsoft"
                          (downcase (with-no-warnings operating-system-release))))))

;;; コマンド解決

(defun my/resolve-command (command &rest path-candidates)
  "Resolve COMMAND to an existing executable path.
(1) `executable-find' on COMMAND、(2) 各 PATH-CANDIDATE を順に試し、
最初に実在する実行ファイルの絶対パスを返す。無ければ nil。"
  (or (executable-find command)
      (seq-some (lambda (p) (and (file-executable-p p) p))
                path-candidates)))

(defun my/mise-bin (tool &optional package)
  "Return the mise-installed absolute path for TOOL, or TOOL when absent.
PACKAGE defaults to TOOL.  mise のインストール先は、ツールによって
latest/TOOL と latest/bin/TOOL のどちらかになる。実在する方を返す。
どちらも無ければ TOOL をそのまま返し、呼び出し側の `executable-find'
フォールバックに委ねる。"
  (let* ((pkg (or package tool))
         (base (format "~/.local/share/mise/installs/%s/latest" pkg))
         (candidates (list (expand-file-name tool base)
                           (expand-file-name (format "bin/%s" tool) base))))
    (or (seq-some (lambda (p) (and (file-executable-p p) p)) candidates)
        tool)))

(defun my/bun-bin (tool)
  "Return the bun global bin path for TOOL, or TOOL when absent.
npm系ツール（oxfmt / typescript-language-server / mmdc / textlint）は
`bun add -g' で ~/.bun/bin に置かれる。実在すればその絶対パスを返し、
無ければ TOOL を返して `executable-find' フォールバックに委ねる。"
  (let ((candidate (expand-file-name tool "~/.bun/bin")))
    (if (file-executable-p candidate) candidate tool)))

;;; 実行ファイルの検索パス

(defun my/add-exec-path (directory)
  "Add DIRECTORY to both `exec-path' and PATH when it exists."
  (when (file-directory-p directory)
    (add-to-list 'exec-path directory)
    (setenv "PATH" (concat directory path-separator (getenv "PATH")))))

;;; クリップボード

;; WSL では WSLg の Wayland⇔Windows クリップボード中継が途中で止まることがある
;; （pgtk の `gui-select-text' も wl-copy もこの中継を通る）。中継を経由せず、
;; Windows 側のコマンドで直接読み書きする。
;; clip.exe は入力の先頭バイトでエンコーディングを判定するため、BOM なしの
;; UTF-16LE は ANSI (CP932 等) と誤判定されて日本語が化ける。UTF-16 であること
;; を伝える BOM を必ず付けてコピーし、BOM が文字として残るためペースト側で
;; 除去する（nvim の lua/config/clipboard.lua と同じ方式）。

(defvar my/clipboard--last-copy nil
  "`my/clipboard-copy' が最後にシステムへ渡した文字列。
貼り付け時に自分のコピーを kill ring へ二重登録しないために使う。")

(defun my/clipboard--wsl-clip ()
  "Return the path of Windows clip.exe, or nil."
  (my/resolve-command "clip.exe" "/mnt/c/Windows/System32/clip.exe"))

(defun my/clipboard--wsl-powershell ()
  "Return the path of Windows powershell.exe, or nil."
  (my/resolve-command
   "powershell.exe"
   "/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe"))

(defun my/clipboard--wsl-copy (text)
  "Send TEXT to the Windows clipboard through clip.exe asynchronously.
clip.exe は UTF-16 を BOM 付きで渡さないと ANSI (CP932 等) と誤判定して
日本語が化けるため、`utf-16le-with-signature-dos'（BOM 付き UTF-16LE・CRLF）
で送る。BOM は文字としてクリップボードに残るのでペースト側で除去する。
非同期にして M-w を待たせない。"
  (when-let* ((clip (my/clipboard--wsl-clip)))
    (let ((proc (make-process :name "my/clipboard-copy"
                              :command (list clip)
                              :connection-type 'pipe
                              :coding 'utf-16le-with-signature-dos
                              :noquery t
                              :sentinel #'ignore)))
      (process-send-string proc text)
      (process-send-eof proc))))

(defun my/clipboard--wsl-paste ()
  "Return the Windows clipboard text via powershell.exe, or nil.
clip.exe 経由でコピーした場合、先頭の U+FEFF (BOM) が文字として残るので
除去して返す。"
  (when-let* ((ps (my/clipboard--wsl-powershell)))
    (with-temp-buffer
      (let* ((coding-system-for-read 'utf-8-dos)
             (status (ignore-errors
                       (call-process
                        ps nil t nil "-NoProfile" "-NonInteractive" "-Command"
                        (concat "[Console]::OutputEncoding=[Text.Encoding]::UTF8;"
                                "$c=Get-Clipboard -Raw;"
                                "if ($c) { [Console]::Out.Write($c) }")))))
        (when (and (eql status 0) (> (buffer-size) 0))
          (let ((text (buffer-string)))
            (if (string-prefix-p (string #xFEFF) text)
                (substring text 1)
              text)))))))

(defun my/clipboard-copy (text &optional _push)
  "Copy TEXT to the system clipboard without affecting the kill ring.
WSL: Windows の clip.exe、macOS: pbcopy へ TEXT を渡す。
コマンドが無い場合は Emacs 標準の `gui-select-text' に委ねる。"
  (when (stringp text)
    (let ((plain (substring-no-properties text)))
      (setq my/clipboard--last-copy plain)
      (cond
       ((and my/is-wsl (my/clipboard--wsl-clip))
        (my/clipboard--wsl-copy plain))
       (my/is-mac
        (with-temp-buffer
          (insert plain)
          (ignore-errors
            (call-process-region (point-min) (point-max) "pbcopy" nil 0 nil))))
       (t (gui-select-text text))))))

(defun my/clipboard-paste ()
  "Return system clipboard contents, or nil when unavailable.
WSL: powershell.exe の Get-Clipboard、macOS: pbpaste から取得する。
内容が直前に自分でコピーしたものと同じなら nil を返し、kill ring の重複を防ぐ。
コマンドが無い場合は Emacs 標準の `gui-selection-value' に委ねる。"
  (let ((text
         (cond
          ((and my/is-wsl (my/clipboard--wsl-powershell))
           (my/clipboard--wsl-paste))
          (my/is-mac
           (with-temp-buffer
             (when (eql 0 (ignore-errors (call-process "pbpaste" nil t nil)))
               (buffer-string))))
          (t (gui-selection-value)))))
    (unless (or (null text) (string-empty-p text)
                (equal text my/clipboard--last-copy))
      text)))

(defun my/clipboard-setup ()
  "OS のクリップボードコマンドが使える環境で、kill ring と同期させる。
WSL と macOS が対象。それ以外の環境では何もしない。"
  (when (or my/is-wsl my/is-mac)
    (setq interprogram-cut-function #'my/clipboard-copy
          interprogram-paste-function #'my/clipboard-paste)))

(provide 'my-os)
;;; my-os.el ends here
