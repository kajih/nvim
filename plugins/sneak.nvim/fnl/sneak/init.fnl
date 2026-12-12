;; sneak.nvim: a minimal two-character motion in the spirit of vim-sneak.
;;
;; Source of truth is this file. lua/sneak/init.lua is generated from it with
;; `make` (needs the `fennel` binary), and is committed so Neovim needs nothing
;; but Lua at runtime.
;;
;;   s{a}{b}   jump forward to the next "ab"          (normal, visual)
;;   S{a}{b}   jump backward                          (normal)
;;   Z{a}{b}   jump backward                          (visual, operator-pending)
;;   z{a}{b}   forward motion for operators, e.g. dzab (operator-pending)
;;   ; ,       repeat the last sneak, or the last f/t/F/T, whichever came last
;;
;; Counts work ({count}sab goes to the count'th match). Matching is smartcase:
;; case-insensitive unless an uppercase character is typed. Esc cancels.

(local api vim.api)
(local ns (api.nvim_create_namespace :sneak))

(local M {})

;; The last sneak, and whether ; and , currently belong to sneak or to f/t.
(local state {:chars nil :backward false :owner :ft})

(fn pattern [chars]
  (.. "\\V" (if (chars:find "%u") "\\C" "\\c") (vim.fn.escape chars "\\")))

(fn clear-highlights [buf]
  (when (api.nvim_buf_is_valid buf)
    (api.nvim_buf_clear_namespace buf ns 0 -1)))

(fn highlight [pat]
  "Highlight every visible match until the cursor moves away from this spot."
  (let [buf (api.nvim_get_current_buf)
        here (api.nvim_win_get_cursor 0)
        group (api.nvim_create_augroup :sneak-highlight {:clear true})]
    (clear-highlights buf)
    (each [_ m (ipairs (vim.fn.matchbufline buf pat (vim.fn.line :w0)
                                            (vim.fn.line :w$)))]
      (api.nvim_buf_set_extmark buf ns (- m.lnum 1) m.byteidx
                                {:end_col (+ m.byteidx (length m.text))
                                 :hl_group :Sneak}))
    (api.nvim_create_autocmd [:CursorMoved :InsertEnter :WinLeave :BufLeave]
                             {: group
                              :callback (fn [ev]
                                          (if (and (= ev.event :CursorMoved)
                                                   (vim.deep_equal (api.nvim_win_get_cursor 0)
                                                                   here))
                                              false
                                              (do
                                                (clear-highlights buf)
                                                true)))})))

(fn M.jump [bytes backward count]
  "Move to the count'th match of the characters given as a list of bytes."
  (let [chars (table.concat (icollect [_ b (ipairs bytes)] (string.char b)))
        pat (pattern chars)
        mode (. (api.nvim_get_mode) :mode)
        flags (if backward :bW :W)]
    (when (= mode :n)
      (vim.cmd "normal! m'"))
    (var found 0)
    (for [_ 1 count]
      (when (> (vim.fn.search pat flags) 0)
        (set found (+ found 1))))
    (if (= found 0)
        (api.nvim_echo [[(.. "sneak: \"" chars "\" not found") :WarningMsg]]
                       false {})
        (not (vim.startswith mode :no))
        (highlight pat))))

(fn command [chars backward count]
  "Keys that perform a jump. Operator-pending mode records <Cmd> for `.`, so
  the characters are baked in as bytes (digits are safe from keycode parsing)."
  (string.format "<Cmd>lua require('sneak').jump({%s}, %s, %d)<CR>"
                 (table.concat [(chars:byte 1 -1)] ",") (tostring backward)
                 count))

(fn read-char []
  (let [(ok c) (pcall vim.fn.getcharstr)]
    (when (and ok (not= c (string.char 27)))
      c)))

(fn sneak-expr [backward cancel]
  (fn []
    (let [c1 (read-char)
          c2 (and c1 (read-char))]
      (if c2
          (let [chars (.. c1 c2)]
            (set state.chars chars)
            (set state.backward backward)
            (set state.owner :sneak)
            (command chars backward vim.v.count1))
          cancel))))

(fn repeat-expr [reverse native]
  (fn []
    (if (and (= state.owner :sneak) state.chars)
        (command state.chars (not= state.backward reverse) vim.v.count1)
        native)))

(fn ft-expr [key]
  (fn []
    (set state.owner :ft)
    key))

(fn M.setup []
  (api.nvim_set_hl 0 :Sneak {:link :Search :default true})
  (let [map (fn [modes lhs rhs desc]
              (vim.keymap.set modes lhs rhs {:expr true : desc}))]
    (map :n :s (sneak-expr false "") "Sneak forward")
    (map :n :S (sneak-expr true "") "Sneak backward")
    (map :x :s (sneak-expr false "") "Sneak forward")
    (map :x :Z (sneak-expr true "") "Sneak backward")
    (map :o :z (sneak-expr false :<Esc>) "Sneak forward")
    (map :o :Z (sneak-expr true :<Esc>) "Sneak backward")
    (map [:n :x :o] ";" (repeat-expr false ";") "Repeat sneak or f/t")
    (map [:n :x :o] "," (repeat-expr true ",")
         "Repeat sneak or f/t, reversed")
    (each [_ key (ipairs [:f :F :t :T])]
      (map [:n :x :o] key (ft-expr key) nil))))

M
