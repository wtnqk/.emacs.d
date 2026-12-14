;;; my-ediff.el --- Ediff の merge で、マージ結果 C を右側に置く。 -*- lexical-binding: t; -*-

;; この設定ディレクトリ専用の自作ロジック。init.org から読み込まれる。
;; 識別子は `my/' 接頭辞のまま。パッケージ化する際は接頭辞を
;; `my-ediff-' へ改名すること。

;;; Commentary:

;; 標準の Ediff は、merge でマージ結果 C を A・B の下（multiframe では
;; 条件しだいで別フレーム）に置く。横長のモニターでは C を右側に縦いっぱいに置きたいので、
;; merge のときだけ次の配置にする。merge 以外の比較は標準の multiframe に任せる。
;;
;;   ┌────────┬────────┐
;;   │   A    │        │
;;   ├────────┤   C    │
;;   │   B    │        │
;;   ├────────┤        │
;;   │Ancestor│        │   ← `/' で表示したときだけ
;;   └────────┴────────┘
;;   操作パネルは標準の multiframe と同じく別フレームに出す。
;;
;; 左側の A と B の並べ方は `ediff-merge-split-window-function' に従い、
;; セッション中は `|' で上下と左右を切り替えられる。
;; C の幅は `ediff-merge-window-share' に従う（フレーム幅に対する割合）。

;;; Code:

(require 'ediff)
(require 'ediff-wind)

(defun my/ediff-setup-windows-merge-right (buf-A buf-B buf-C control-buffer)
  "Ediff のウィンドウを並べる。merge では C を右側に置く。
操作パネルは標準の multiframe と同じく別フレームに出す。
BUF-A、BUF-B、BUF-C、CONTROL-BUFFER は `ediff-window-setup-function' の引数。"
  (cond
   ;; 端末では別フレームを作れないので標準の plain に任せる。
   ((not (display-graphic-p))
    (ediff-setup-windows-plain buf-A buf-B buf-C control-buffer))
   ;; merge 以外の比較は標準の multiframe に任せる。
   ((not (with-current-buffer control-buffer ediff-merge-job))
    (ediff-setup-windows-multiframe buf-A buf-B buf-C control-buffer))
   (t
    (my/ediff--setup-merge-right buf-A buf-B buf-C control-buffer))))

(defun my/ediff--setup-merge-right (buf-A buf-B buf-C control-buffer)
  "merge のウィンドウを、左に A・B（・Ancestor）、右に C と並べる。
操作パネルは別フレームに出す。引数は `my/ediff-setup-windows-merge-right' と同じ。"
  (let ((window-min-height 1)
        split-window-function share show-ancestor buf-Ancestor
        old-wind-A ctl-frame frame wind-A wind-B wind-C wind-Ancestor)
    (with-current-buffer control-buffer
      (setq ediff-multiframe t
            ;; merge では、コントロールバッファの局所値に
            ;; `ediff-merge-split-window-function' が入っている。
            split-window-function ediff-split-window-function
            share ediff-merge-window-share
            show-ancestor (and ediff-merge-with-ancestor-job
                               ediff-show-ancestor)
            buf-Ancestor ediff-ancestor-buffer
            old-wind-A ediff-window-A
            ctl-frame ediff-control-frame))
    ;; 並べ直し（`|' など）は操作パネルのフレームから呼ばれるので、
    ;; 前回 A を出したフレームを使う。初回は選択中のフレームを使う。
    (setq frame (cond ((window-live-p old-wind-A) (window-frame old-wind-A))
                      ((not (eq (selected-frame) ctl-frame)) (selected-frame))
                      (t (next-frame ctl-frame))))
    (select-frame frame)
    (select-window (frame-first-window frame))
    (delete-other-windows)
    (set-window-dedicated-p (selected-window) nil)
    (switch-to-buffer buf-A)
    (setq wind-A (selected-window))
    ;; フレームを左右に分け、右を C にする。
    (setq wind-C (split-window wind-A
                               (- (max window-min-width
                                       (round (* (window-total-width wind-A)
                                                 share))))
                               'right))
    (set-window-buffer wind-C buf-C)
    ;; 左を A と B（と Ancestor）に分ける。
    (setq wind-B (with-selected-window wind-A
                   (funcall split-window-function)))
    (set-window-buffer wind-B buf-B)
    (when (and show-ancestor (buffer-live-p buf-Ancestor))
      (setq wind-Ancestor (split-window wind-B nil 'below))
      (set-window-buffer wind-Ancestor buf-Ancestor))
    ;; 左側の A、B（、Ancestor）を同じ大きさにそろえる。
    (balance-windows (window-parent wind-A))
    (with-current-buffer control-buffer
      (setq ediff-window-A wind-A
            ediff-window-B wind-B
            ediff-window-C wind-C
            ediff-window-Ancestor wind-Ancestor))
    (ediff-setup-control-frame control-buffer
                               (window-frame (minibuffer-window frame)))))

(provide 'my-ediff)
;;; my-ediff.el ends here
