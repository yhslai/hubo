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
; Search the current Explorer folder in Everything
; -----------------------------

#HotIf WinActive("ahk_class CabinetWClass ahk_exe explorer.exe")
!e::SearchExplorerFolder()
#HotIf

SearchExplorerFolder() {
    hwnd := WinActive("ahk_class CabinetWClass ahk_exe explorer.exe")
    if !hwnd
        return

    ; On Windows 11, several tabs can share the same top-level HWND.
    activeTab := 0
    try activeTab := ControlGetHwnd("ShellTabWindowClass1", "ahk_id " hwnd)

    for window in ComObject("Shell.Application").Windows {
        try {
            if window.HWND != hwnd
                continue
            if activeTab {
                iid := "{000214E2-0000-0000-C000-000000000046}"
                browser := ComObjQuery(window, iid, iid)
                ComCall(3, browser, "ptr*", &tabHwnd := 0) ; IOleWindow::GetWindow
                if tabHwnd != activeTab
                    continue
            }
            folder := window.Document.Folder.Self.Path
            if !DirExist(folder)
                return ; Home, This PC, and other virtual folders have no filesystem path.

            ; Escape trailing backslashes before the closing argument quote.
            folder := RegExReplace(folder, "(\\+)$", "$1$1")
            Run '"C:\Program Files\Everything\Everything.exe" -path "' folder '"'
            return
        }
    }
}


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

; Zed and Rider: physical Ctrl+W -> Ctrl+F4 (their keymaps close the tab with it)
#HotIf WinActive("ahk_exe Zed.exe") || WinActive("ahk_exe rider64.exe")
$^w::Send "^{F4}"
#HotIf

; CapsLock + N -> Esc
CapsLock & n::Send "{Esc}"

; CapsLock + . -> => 
CapsLock & .::SendText "=>"

; CapsLock + , -> <=
CapsLock & ,::SendText "<="

; CapsLock + - -> — (em-dash)
CapsLock & -::SendText "—"


; CapsLock + Left Ctrl -> toggle actual CapsLock state
CapsLock & LCtrl::{
    if GetKeyState("CapsLock", "T")
        SetCapsLockState "Off"
    else
        SetCapsLockState "On"
}

CapsLock & a::TerminalSlot(1)
CapsLock & s::TerminalSlot(2)
CapsLock & d::TerminalSlot(3)
CapsLock & f::TerminalSlot(3)

TerminalSlot(slot) {
    static windows := Map()

    if GetKeyState("Shift", "P") {
        if hwnd := WinExist("A")
            windows[slot] := hwnd
        return
    }

    if windows.Has(slot) && WinExist("ahk_id " windows[slot])
        WinActivate("ahk_id " windows[slot])
}
