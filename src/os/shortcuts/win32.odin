#+build windows

// Shitty shortcut system specifically to manage esoteric keys
package shortcuts

import "base:runtime"

import win32 "core:sys/windows"

import "core:thread"

@(private)
Shortcut :: struct {
	key_strokes: map[u32]bool,
	func:        proc(t: ^thread.Thread),
	cur_strokes: u32,
}

@(private)
Manager :: struct {
	keyboard_hook: win32.HHOOK,
	recording:     bool,
	recorded:      map[u32]bool,
	shortcuts:     [dynamic]^Shortcut,
}

@(private)
manager: ^Manager

@(private)
Key_State :: enum {
	UP,
	DOWN,
}

@(private)
binary_ones :: proc(n: u32) -> u32 {
	return (1 << n) - 1
}

@(private)
shortcut_pressed :: proc(shortcut: ^Shortcut, key_code: u32, key_state: Key_State) -> bool {
	shift_by: uint
	for key in shortcut.key_strokes {
		if key == key_code {
			break
		}
		shift_by += 1
	}
	if key_state == .DOWN {
		shortcut.cur_strokes |= (1 << shift_by)
	} else {
		shortcut.cur_strokes &= ~(1 << shift_by)
	}
	if shortcut.cur_strokes == binary_ones(u32(len(shortcut.key_strokes))) {
		return true
	}
	return false
}

@(private)
task_thread: ^thread.Thread

@(private)
on_key :: proc(key_code: u32, key_state: Key_State) -> bool {
	if manager.recording {
		manager.recorded[key_code] = true
		return false
	} else {
		for shortcut in manager.shortcuts {
			if key_code in shortcut.key_strokes {
				if shortcut_pressed(shortcut, key_code, key_state) {
					// shortcut.func()
					if task_thread == nil || thread.is_done(task_thread) {
						task_thread = thread.create(shortcut.func)
						thread.start(task_thread)
					}
					return true
				}
			}
		}
	}
	return false
}

init_manager :: proc() {
	record_proc :: proc "std" (
		code: i32,
		wparam: win32.WPARAM,
		lparam: win32.LPARAM,
	) -> win32.LRESULT {
		context = runtime.default_context()
		if code >= 0 {
			kbd := (^win32.KBDLLHOOKSTRUCT)(uintptr(lparam))
			key_code := kbd.vkCode
			key_state := Key_State.UP
			if wparam == win32.WM_KEYUP {
				key_state = .UP
			} else if wparam == win32.WM_KEYDOWN {
				key_state = .DOWN
			}
			if on_key(key_code, key_state) {
				return 1
			}
		}
		return win32.CallNextHookEx(nil, code, wparam, lparam)
	}

	manager = new(Manager)
	manager.recording = false
	manager.keyboard_hook = win32.SetWindowsHookExW(win32.WH_KEYBOARD_LL, record_proc, nil, 0)
}

start_recording :: proc() {
	clear(&manager.recorded)
	manager.recording = true
}

// Returns recorded key strokes
stop_recording :: proc() -> map[u32]bool {
	manager.recording = false
	key_strokes: map[u32]bool
	for key, value in manager.recorded {
		key_strokes[key] = value
	}
	return key_strokes
}

register_shortcut :: proc(key_strokes: map[u32]bool, func: proc(t: ^thread.Thread)) {
	shortcut := new(Shortcut)
	shortcut.func = func
	shortcut.key_strokes = key_strokes
	append(&manager.shortcuts, shortcut)
}
