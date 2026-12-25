#!/bin/bash
# convert-lib.sh - helpers for the CONVERT TO window's tests (GUI/TEXTCONV.BM; source it after dock-lib.sh).
# <dump>.tconv: TCC name x y w h dis (a control), TCR x y w h (the options' column, it scrolls),
# TCH name d (that control is d px below (+) / above (-) what the column shows).
TC_F="$DK_DUMP.tconv"
tcd() { grep -m1 '^TCD ' "$TC_F" 2>/dev/null | cut -d' ' -f2-; } # open result kind cols rows gw gh bg ms sat con
tc_show() { # CONTROL: scroll the column until it shows (the wheel at its left edge, off the sliders)
    local n i d x y w h now was same
    for n in 1 2 3 4 5 6 7 8; do
        d=$(awk -v c="$1" '$1 == "TCH" && $2 == c {print $3; exit}' "$TC_F" 2>/dev/null); [[ -n "$d" ]] || return 0
        read -r _ x y w h <<< "$(grep -m1 '^TCR ' "$TC_F")"
        if (( d < 0 )); then scroll_up $(( x + 3 )) $(( y + h / 2 )); else scroll_down $(( x + 3 )) $(( y + h / 2 )); fi
        was=""; same=0
        for i in {1..20}; do # (the column glides, and starts late: until it stands still for 0.3 s)
            wait_real 0.1 "scroll to $1"; now=$(grep -m1 "^TCC $1 " "$TC_F")
            if [[ "$now" == "$was" ]]; then same=$(( same + 1 )); else same=0; was="$now"; fi
            (( same >= 3 )) && break
        done
    done
}
tc_mid() { # CONTROL: its middle as "x y"
    local l x y w h; tc_show "$1" >&2
    l=$(grep -m1 "^TCC $1 " "$TC_F" 2>/dev/null) || { fail "CONVERT: no control $1"; return 1; }
    read -r _ _ x y w h _ <<< "$l"; echo "$(( x + w / 2 )) $(( y + h / 2 ))"
}
tc_click() { local mx my; read -r mx my <<< "$(tc_mid "$1")"; [[ -n "$my" ]] || return 1; click "$mx" "$my"; wait_for 0.6 "click $1"; }
tc_type() { # CONTROL VALUE: type into its field, Tab leaves it
    tc_click "$1"; key ctrl+a; type_text "$2"; wait_for 0.3 "typed"; key Tab; wait_for 0.8 "typed $2"
}
