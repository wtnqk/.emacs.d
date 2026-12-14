;;; early-init.el --- Generated from init.org -*- lexical-binding: t; -*-

(setq package-enable-at-startup nil
      load-prefer-newer t
      frame-inhibit-implied-resize t
      gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)

(setenv "LSP_USE_PLISTS" "true")

;; WSLg はフレームサイズが文字グリッドの倍数からずれると、端数ピクセル分が
;; 白帯として描画されることがある。pixelwise なリサイズを許可することで、
;; フレームを画面（ワークエリア）のピクセルサイズに厳密に合わせられるようにする。
(setq frame-resize-pixelwise t
      window-resize-pixelwise t)

(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)

(add-to-list 'default-frame-alist '(vertical-scroll-bars . nil))
(add-to-list 'default-frame-alist '(menu-bar-lines . 0))
(add-to-list 'default-frame-alist '(tool-bar-lines . 0))

(setq inhibit-startup-screen t
      inhibit-startup-echo-area-message user-login-name)

;; 読み込み時に出る lexical-binding クッキー欠落警告だけを抑制する。
;; 早期起動の警告は warning-inhibit-types、初期化後の警告は
;; warning-suppress-types が照合される。 旧Emacsには warnings.el も
;; これらの変数も無いので無視される。
;; 通常起動では site-start.d/*.el の警告も after-init まで遅延されるので
;; ここで抑制できる。
(require 'warnings nil t)
(when (boundp 'warning-inhibit-types)
  (add-to-list 'warning-inhibit-types '(files missing-lexbind-cookie))
  (add-to-list 'warning-suppress-types '(files missing-lexbind-cookie)))

;; デーモン起動では遅延されず、early-init より前の site-start 読み込み中に
;; *Warnings* へ即時出力される。 ここでその警告エントリだけを消し、
;; 空になったバッファは削除する。
;; warnings.el はデーモン起動中の警告を、最初のフレーム作成時に表示するよう
;; after-make-frame-functions へ無名関数で予約している。 バッファだけ消すと
;; その予約が削除済みバッファを表示しようとして make-frame がエラーになり、
;; emacsclient -c が別ディスプレイ（:0）で再接続して窓が2つ開く。 そのため
;; バッファを消すときは予約も外す。 この時点のフックにある無名関数は
;; warnings.el の予約だけである。
(when (daemonp)
  (when-let* ((buf (get-buffer "*Warnings*")))
    (with-current-buffer buf
      (let ((inhibit-read-only t))
        (goto-char (point-min))
        (while (re-search-forward
                "^.*Warning (files): Missing .lexical-binding. cookie in " nil t)
          (let ((beg (line-beginning-position)))
            (if (re-search-forward "^for more information\\.\n?" nil t)
                (delete-region beg (point))
              (delete-region beg (point-max)))
            (goto-char beg)))))
    (when (string-match-p "\\`[ \t\n]*\\'" (with-current-buffer buf (buffer-string)))
      (kill-buffer buf)
      (dolist (fn after-make-frame-functions)
        (unless (symbolp fn)
          (remove-hook 'after-make-frame-functions fn))))))

(when (getenv "WSL_DISTRO_NAME")
  (let* ((fcitx (executable-find "fcitx5"))
         (im (if fcitx "fcitx" "ibus"))
         (daemon (if fcitx "fcitx5" "ibus-daemon"))
         ;; WSLg の Weston は input_method の bind を拒否し、Fcitx5 は
         ;; Wayland 接続ごと落ちて終了する。Wayland アドオンを外して X11 と
         ;; D-Bus（GTK/Qt の IM モジュールの接続先）だけで動かす。
         ;; clipboard アドオンも外す。既定の C-; を embark-dwim から奪ううえ、
         ;; クリップボードは Emacs が clip.exe / Get-Clipboard で直接扱うので不要。
         (args (if fcitx '("-d" "--disable=wayland,waylandim,clipboard") '("-drx"))))
    (setenv "GTK_IM_MODULE" im)
    (setenv "QT_IM_MODULE" im)
    (setenv "XMODIFIERS" (concat "@im=" im))
    (when (and (executable-find daemon)
               (not (eq 0 (call-process "pgrep" nil nil nil "-x" daemon))))
      (apply #'call-process daemon nil 0 nil args))))

;;; early-init.el ends here
