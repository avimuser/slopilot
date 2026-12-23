#+feature dynamic-literals
package main

import "./codex"
import "./os/clipboard"
import "./os/screenshot"
import "./os/shortcuts"
import "./os/automation"
import wm "./os/window_manager"

import "core:strings"
import "core:sync"
import "core:thread"
import "core:time"

import win32 "core:sys/windows"

visible_text: string
text_drawn: sync.Mutex
text_mutex: sync.Mutex

set_visible_text :: proc(text: string) {
	sync.mutex_lock(&text_mutex)
	visible_text = text
	sync.mutex_unlock(&text_drawn)
	sync.mutex_unlock(&text_mutex)
}

hwnd: win32.HWND
image := false
last_time_pressed: time.Time
change_output_method := false
type_output := false

string_bool :: proc(a: bool) -> string {
	return a ? "true" : "false"
}

current_status_string :: proc() -> string {
	builder: strings.Builder
	strings.builder_init(&builder)
	defer strings.builder_destroy(&builder)
	strings.write_string(&builder, "image: ")
	strings.write_string(&builder, string_bool(image))
	strings.write_string(&builder, " type_output: ")
	strings.write_string(&builder, string_bool(type_output))
	return strings.clone(strings.to_string(builder))
}

change_input_mode :: proc(t: ^thread.Thread) {
	if last_time_pressed != {} &&
	   time.diff(last_time_pressed, time.now()) < time.Millisecond * 200 {
		return
	}
	last_time_pressed = time.now()
	change_output_method = !change_output_method
	if change_output_method {
		type_output = !type_output
	} else {
		image = !image
	}
	set_visible_text(current_status_string())
}

slopilot :: proc(t: ^thread.Thread) {
	codex_query_fn := image ? codex.query : codex.query_image
	screenshot_path := "C:/Users/avimuser/Pictures/Screenshots/blah.png"
	codex_query: string
	if image {
		screenshot.take_screenshot(0, 219, 1920, 897, screenshot_path)
		codex_query = screenshot_path
	} else {
		codex_query = string(clipboard.get_text())
	}
	resp, err := codex_query_fn(codex_query)
	if type_output {
	    automation.send_text_input(resp)
	} else {
	    set_visible_text(resp)
	}
}

main :: proc() {
	shortcuts.init_manager()
	slopilot_shortcut := map[u32]bool {
		91  = true,
		160 = true,
		134 = true,
	}
	change_input_shortcut := map[u32]bool {
		255 = true,
	}
	shortcuts.register_shortcut(slopilot_shortcut, slopilot)
	shortcuts.register_shortcut(change_input_shortcut, change_input_mode)

	hwnd = wm.open_window()

	visible_text = current_status_string()

	render_thread = thread.create(render)
	thread.start(render_thread)

	msg: win32.MSG
	for win32.GetMessageW(&msg, nil, 0, 0) != 0 {
		if msg.message == win32.WM_QUIT {
			return
		}
		win32.TranslateMessage(&msg)
		win32.DispatchMessageW(&msg)
	}
}

render_thread: ^thread.Thread

render :: proc(t: ^thread.Thread) {
	for {
		sync.mutex_lock(&text_drawn)
		window_dc := win32.GetDC(hwnd)
		defer win32.ReleaseDC(hwnd, window_dc)

		r: win32.RECT
		win32.GetClientRect(hwnd, &r)

		width := r.right
		height := r.bottom

		memory_dc := win32.CreateCompatibleDC(window_dc)
		defer win32.DeleteDC(memory_dc)

		bitmap := win32.CreateCompatibleBitmap(window_dc, width, height)
		defer win32.DeleteObject(win32.HGDIOBJ(bitmap))

		old_bitmap := win32.SelectObject(memory_dc, win32.HGDIOBJ(bitmap))
		defer win32.SelectObject(memory_dc, old_bitmap)

		// Draw everything onto memory_dc.
		win32.PatBlt(memory_dc, 0, 0, width, height, win32.WHITENESS)

		sync.mutex_lock(&text_mutex)
		text_copy := strings.clone(visible_text, context.temp_allocator)
		sync.mutex_unlock(&text_mutex)

		wide_text := win32.utf8_to_wstring_alloc(text_copy, context.temp_allocator)
		win32.TextOutW(memory_dc, 10, 10, wide_text, i32(len(wide_text)))

		free_all(context.temp_allocator)

		// Present the completed frame.
		win32.BitBlt(window_dc, 0, 0, width, height, memory_dc, 0, 0, win32.SRCCOPY)
	}
}
