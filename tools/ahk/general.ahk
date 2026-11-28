#Requires AutoHotkey v2.0
#SingleInstance Force

SendMode "Input"
SetWorkingDir A_ScriptDir

; Keep NumLock on
SetNumLockState "AlwaysOn"


; -----------------------------
; Mac-style Alt+Tab
; SC029 = backtick / tilde key
; -----------------------------

LAlt & Tab::AltTab
LAlt & SC029::ShiftAltTab


; -----------------------------
; CapsLock symbol layer
; -----------------------------

; Disable normal CapsLock tap behavior
CapsLock::return

; CapsLock + / -> \
CapsLock & /::Send "{\}"

; CapsLock + J/K -> ( )
CapsLock & j::Send "{(}"
CapsLock & k::Send "{)}"

; CapsLock + U/I -> [ ]
CapsLock & u::Send "{[}"
CapsLock & i::Send "{]}"

; CapsLock + L/: -> { }
CapsLock & l::Send "{{}"

; SC027 = physical ;/: key on a US keyboard
CapsLock & SC027::Send "{}}"

; CapsLock + O/P/M/E/R -> _ + - = |
CapsLock & o::Send "{_}"
CapsLock & p::Send "{+}"
CapsLock & m::Send "{-}"
CapsLock & e::Send "{=}"
CapsLock & r::Send "{|}"

; CapsLock + T -> ~
CapsLock & t::Send "{~}"

; CapsLock + W -> Ctrl+W
CapsLock & w::Send "^w"

; CapsLock + N -> Esc
CapsLock & n::Send "{Esc}"

; CapsLock + . -> -> 
CapsLock & .::SendText "->"

; CapsLock + , -> <-
CapsLock & ,::SendText "<-"

; CapsLock + - -> — (em-dash)
CapsLock & -::SendText "—"


; CapsLock + Left Ctrl -> toggle actual CapsLock state
CapsLock & LCtrl::{
    if GetKeyState("CapsLock", "T")
        SetCapsLockState "Off"
    else
        SetCapsLockState "On"
}