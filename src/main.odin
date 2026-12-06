package main

import "core:fmt"
import "core:strings"
import "core:sync"
import win32 "core:sys/windows"
import "core:thread"

import "codex"
import "os_utils"
import "window"

visible_text: string
text_drawn: sync.Mutex
text_mutex: sync.Mutex

set_visible_text :: proc(text: string) {
	sync.mutex_lock(&text_mutex)
	visible_text = text
	sync.mutex_unlock(&text_drawn)
	sync.mutex_unlock(&text_mutex)
}

screenshot_path :: "C:/Users/avimuser/Pictures/Screenshots/blah.png"
on_copilot_key :: proc(t: ^thread.Thread) {
	// os_utils.send_text_input(string(os_utils.get_clipboard_text()))
	if !os_utils.take_screenshot(0, 219, 1920, 897, screenshot_path) {
		return
	}
	set_visible_text("thinking...")
	response, err := codex.query_image(screenshot_path)
	if err != nil {
		set_visible_text(fmt.tprint(err))
		return
	}
	set_visible_text("typing")
	os_utils.send_text_input(response)
	set_visible_text("done")
}

hwnd: win32.HWND

main :: proc() {
	hwnd = window.open_window()
	os_utils.set_on_copilot_key(on_copilot_key)
	os_utils.set_keyboard_hook()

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
