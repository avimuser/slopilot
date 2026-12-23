#+feature dynamic-literals
package main

import "./ai/agy"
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
text_drawn: sync.Sema
text_mutex: sync.Mutex

set_visible_text :: proc(text: string) {
	sync.mutex_lock(&text_mutex)
	delete(visible_text)
	visible_text = strings.clone(text)
	sync.mutex_unlock(&text_mutex)
	sync.sema_post(&text_drawn)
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
	return strings.concatenate({"image: ", string_bool(image), " type_output: ", string_bool(type_output)})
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
	status := current_status_string()
	defer delete(status)
	set_visible_text(status)
}

slopilot :: proc(t: ^thread.Thread) {
	ai_query_fn := image ? agy.query_image : agy.query
	screenshot_path := "C:/Users/avimuser/Pictures/Screenshots/blah.png"
	ai_query: string
	if image {
        set_visible_text("screenshot")
		if !screenshot.take_screenshot(0, 0, 1920, 1200, screenshot_path) {
		    set_visible_text("screenshot failed")
		    return
		}
		ai_query = screenshot_path
	} else {
		ai_query = clipboard.get_text()
	}
	defer if !image {
		delete(ai_query)
	}
	set_visible_text("thinking")
	resp, ok := ai_query_fn(ai_query)
	defer delete(resp)
	if !ok {
        set_visible_text(resp)
        return
	}
	if type_output {
	    set_visible_text("writing")
	    automation.send_text_input(resp)
	    set_visible_text("done")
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

	status := current_status_string()
	set_visible_text(status)
	delete(status)

	render_thread = thread.create(render)
	thread.start(render_thread)

	msg: win32.MSG
	for win32.GetMessageW(&msg, nil, 0, 0) > 0 {
		win32.TranslateMessage(&msg)
		win32.DispatchMessageW(&msg)
	}
}

render_thread: ^thread.Thread

render :: proc(t: ^thread.Thread) {
	for {
		sync.sema_wait(&text_drawn)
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
