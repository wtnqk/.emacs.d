;;; my-git-commit.el --- 差分から pi でコミットメッセージを生成する。 -*- lexical-binding: t; -*-

;; この設定ディレクトリ専用の自作ロジック。init.org から読み込まれる。
;; 識別子は `my/' 接頭辞のまま。パッケージ化する際は接頭辞を
;; `my-git-commit-' へ改名すること。

;;; Commentary:

;; 差分から pi でコミットメッセージを生成し、編集中のバッファ先頭に挿入する。

;; 使い方（init.org ではどちらも C-c C-g に割り当てる。C-u でモデルを都度指定）:
;; - magit の git-commit バッファ: `M-x my/git-commit-generate-message'
;;   （stage 済みの差分を使う）
;; - majutsu の説明編集バッファ: `M-x my/jj-describe-generate-message'
;;   （説明を書いているリビジョンの差分を使う）
;; Emacs 側で差分を一時ファイルに書き出し、pi -p に @ファイル で添付する。
;; pi がリポジトリを覗いたり設定を読んだりしないよう、ツール・拡張・
;; コンテキストファイルを無効にし、空の一時ディレクトリで実行する。
;; 外部コマンド pi が必要。

;;; Code:

(declare-function magit-toplevel "magit-git")
(declare-function majutsu-jjdescription--change-id "majutsu-jjdescription")
(declare-function majutsu-jjdescription--bind-repository-root "majutsu-jjdescription")

(defgroup my-git-commit nil
  "pi によるコミットメッセージ生成。"
  :group 'tools)

(defcustom my/commit-message-model nil
  "コミットメッセージ生成に使う pi のモデル (provider/model 形式)。
nil なら実行のたびにモデルを入力する。"
  :type '(choice (const :tag "実行時に入力" nil) string)
  :group 'my-git-commit)

(defcustom my/commit-message-prompt
  "添付した git diff に対するコミットメッセージを書いてください。1行目は50字程度の要約、空行、必要なら本文。コードブロックや前置きを付けずにメッセージ本体だけを出力すること。"
  "コミットメッセージ生成用プロンプト。"
  :type 'string
  :group 'my-git-commit)

(defcustom my/commit-message-timeout 90
  "コミットメッセージ生成を打ち切るまでの秒数。"
  :type 'integer
  :group 'my-git-commit)

(defcustom my/commit-message-max-diff-size 50000
  "pi へ渡す差分の最大文字数。超えた分は切り捨てる。"
  :type 'integer
  :group 'my-git-commit)

(defun my/commit-message--write-diff (file dir program &rest args)
  "DIR で PROGRAM ARGS を実行し、その出力（差分）を FILE へ書き出す。
最大 `my/commit-message-max-diff-size' 文字。シェルのパイプに依存しないので、
Windows でも動く。PROGRAM が失敗したら `user-error' にする。"
  (let ((default-directory dir))
    (with-temp-buffer
      (let* ((coding-system-for-read 'utf-8)
             (status (apply #'call-process program nil t nil args)))
        (unless (eql status 0)
          (user-error "%s が失敗しました (%s): %s" program status
                      (string-trim (buffer-string)))))
      (when (> (buffer-size) my/commit-message-max-diff-size)
        (delete-region (1+ my/commit-message-max-diff-size) (point-max)))
      (let ((coding-system-for-write 'utf-8-unix))
        (write-region (point-min) (point-max) file nil 'silent)))))

(defun my/commit-message--generate (write-diff empty-message choose-model)
  "差分から pi でコミットメッセージを生成し、現在のバッファ先頭に挿入する。
WRITE-DIFF は書き出し先のファイル名を受け取り、差分を書き出す関数。
差分が空なら EMPTY-MESSAGE で `user-error' にする。
CHOOSE-MODEL が non-nil なら、その場でモデルを入力する。"
  (let* ((buf (current-buffer))
         (model (if (or choose-model (null my/commit-message-model))
                    (read-string "Model (provider/model): " my/commit-message-model)
                  my/commit-message-model))
         (work-dir (make-temp-file "pi-commit-" t))
         ;; 添付ファイルは作業ディレクトリ内に置き、@ からの相対パスで渡す
         (diff-file (expand-file-name "staged.diff" work-dir))
         (out (generate-new-buffer " *pi-commit*"))
         (err-buf (get-buffer-create " *pi-commit-stderr*"))
         (cleanup (lambda ()
                    (ignore-errors (delete-directory work-dir t))
                    (when (buffer-live-p out) (kill-buffer out)))))
    (condition-case e
        (funcall write-diff diff-file)
      (error (funcall cleanup) (signal (car e) (cdr e))))
    (when (zerop (file-attribute-size (file-attributes diff-file)))
      (funcall cleanup)
      (user-error "%s" empty-message))
    (with-current-buffer err-buf (erase-buffer))
    (message "コミットメッセージを生成中 (%s)..." model)
    (let* ((default-directory (file-name-as-directory work-dir))
           ;; Emacsの環境には http_proxy だけがあり、https_proxy と no_proxy が無い。
           ;; シェルと同じく localhost を除外し、https_proxy も補う。
           (process-environment
            (append
             (list "no_proxy=localhost,127.0.0.1,::1"
                   "NO_PROXY=localhost,127.0.0.1,::1")
             (when-let* ((proxy (getenv "http_proxy"))
                         ((not (getenv "https_proxy"))))
               (list (concat "https_proxy=" proxy)
                     (concat "HTTPS_PROXY=" proxy)))
             process-environment))
           (timed-out nil)
           (proc
            (make-process
             :name "pi-commit"
             :buffer out
             :stderr err-buf
             :connection-type 'pipe
             :coding 'utf-8
             ;; -p: 最終応答だけを stdout に出して終了する。
             ;; ツール・拡張・スキル・テンプレート・MCP・AGENTS.md を無効にし、
             ;; 添付した差分だけから書かせる。セッションも保存しない。
             :command (list "pi" "-p" "--no-session" "--no-tools"
                            "-ne" "-ns" "-np" "-nc" "--no-mcp"
                            "--model" model
                            "@staged.diff" "--" my/commit-message-prompt)
             :sentinel
             (lambda (p _event)
               (when (memq (process-status p) '(exit signal))
                 (let ((msg (string-trim (with-current-buffer out (buffer-string)))))
                   (cond
                    ((not (buffer-live-p buf))
                     (message "編集バッファが閉じられたため破棄しました"))
                    ((and (zerop (process-exit-status p)) (not (string-empty-p msg)))
                     (with-current-buffer buf
                       (save-excursion
                         (goto-char (point-min))
                         (insert msg "\n")))
                     (message "コミットメッセージを生成しました (%s)" model))
                    (t
                     (message "生成に失敗しました: %s（詳細は *pi-commit-stderr* を参照）"
                              (if timed-out
                                  (format "%d秒でタイムアウト" my/commit-message-timeout)
                                (format "exit %s" (process-exit-status p)))))))
                 (funcall cleanup))))))
      (process-send-eof proc)
      (run-at-time my/commit-message-timeout nil
                   (lambda ()
                     (when (process-live-p proc)
                       (setq timed-out t)
                       (kill-process proc)))))))

(defun my/git-commit-generate-message (&optional choose-model)
  "Stage済みの差分から pi でコミットメッセージを生成し、バッファ先頭に挿入する。
前置引数 CHOOSE-MODEL があれば、その場でモデルを入力する。"
  (interactive "P")
  (let ((dir (or (and (fboundp 'magit-toplevel) (magit-toplevel))
                 default-directory)))
    (my/commit-message--generate
     (lambda (file)
       (my/commit-message--write-diff file dir
                                      "git" "diff" "--cached" "--no-color"))
     "Stageされた変更がありません"
     choose-model)))

(defun my/jj-describe-generate-message (&optional choose-model)
  "説明を書いている jj のリビジョンの差分から、pi で説明を生成して先頭に挿入する。
majutsu の説明編集バッファで使う。リビジョンはバッファ内の Change ID から決め、
見つからなければ @ を使う。前置引数 CHOOSE-MODEL があれば、その場でモデルを入力する。"
  (interactive "P")
  (let ((dir (or (majutsu-jjdescription--bind-repository-root)
                 (user-error "このバッファに対応する jj リポジトリが分かりません")))
        (rev (or (majutsu-jjdescription--change-id) "@")))
    (my/commit-message--generate
     (lambda (file)
       (my/commit-message--write-diff file dir
                                      "jj" "--no-pager" "--ignore-working-copy"
                                      "diff" "-r" rev "--git" "--color=never"))
     (format "%s に変更がありません" rev)
     choose-model)))

(provide 'my-git-commit)
;;; my-git-commit.el ends here
