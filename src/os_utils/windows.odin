package os_utils

import "base:runtime"
import win32 "core:sys/windows"
import "core:thread"
import "core:image"

// Add local llm integration too
// LLM: ^llm.llm = nil

set_keyboard_hook :: proc() {
	win32.SetWindowsHookExW(win32.WH_KEYBOARD_LL, keyboard_hook, nil, 0)
}

on_copilot_key: proc(t: ^thread.Thread)
set_on_copilot_key :: proc(new_func: proc(t: ^thread.Thread)) {
	on_copilot_key = new_func
}

task_thread: ^thread.Thread
// For now the keystrokes are hardcoded maybe make it configurable later
keystrokes: uint = 0
copilot_key_down := false
keyboard_hook :: proc "std" (
	code: i32,
	wparam: win32.WPARAM,
	lparam: win32.LPARAM,
) -> win32.LRESULT {
	context = runtime.default_context()

	if code < 0 {
		return win32.CallNextHookEx(nil, code, wparam, lparam)
	}
	if wparam == win32.WM_SYSKEYDOWN || wparam == win32.WM_SYSKEYUP {
		return win32.CallNextHookEx(nil, code, wparam, lparam)
	}

	kbd := (^win32.KBDLLHOOKSTRUCT)(uintptr(lparam))
	shift_by: uint
	if (kbd.vkCode == 91) {
		shift_by = 0
	} else if (kbd.vkCode == 160) {
		shift_by = 1
	} else if (kbd.vkCode == 134) {
		shift_by = 2
	} else {
		return win32.CallNextHookEx(nil, code, wparam, lparam)
	}

	if wparam == win32.WM_KEYDOWN {
		keystrokes |= (1 << shift_by)
	} else {
		keystrokes &= ~(1 << shift_by)
	}

	if (keystrokes == 0b111) {
		copilot_key_down = true
		if task_thread == nil || thread.is_done(task_thread) {
			task_thread = thread.create(on_copilot_key)
			thread.start(task_thread)
		}
		return 1
	} else if (copilot_key_down && keystrokes == 0b000) {
		copilot_key_down = false
		return 1
	}

	return win32.CallNextHookEx(nil, code, wparam, lparam)
}

get_clipboard_text :: proc() -> cstring {
	if !win32.OpenClipboard(nil) {
		return ""
	}
	defer win32.CloseClipboard()

	handle := win32.GetClipboardData(win32.CF_TEXT)
	if handle == nil {
		return ""
	}

	text := cstring(win32.GlobalLock(win32.HGLOBAL(handle)))
	if text == nil {
		return ""
	}
	win32.GlobalUnlock(win32.HGLOBAL(handle))

	return text
}

send_text_input :: proc(input: string) {
    inputs: [2]win32.INPUT

    inputs[0].type = .KEYBOARD
    inputs[0].ki.wVk = 0
    inputs[0].ki.dwFlags = 0x0004
    inputs[0].ki.time = 0
    inputs[0].ki.dwExtraInfo = 0

    inputs[1] = inputs[0]

    for c in input {
        if c == '\n' {
            inputs[0].ki.wVk = 0x0D
            inputs[0].ki.wScan = 0
            inputs[0].ki.dwFlags = 0

            inputs[1] = inputs[0]
            inputs[1].ki.dwFlags = 0x0002

        } else {
            inputs[0].ki.wVk = 0
            inputs[0].ki.wScan = u16(c)
            inputs[0].ki.dwFlags = 0x0004

            inputs[1] = inputs[0]
            inputs[1].ki.dwFlags = 0x0004 | 0x0002
        }

        win32.SendInput(len(inputs), &inputs[0], size_of(win32.INPUT))
    }
}
