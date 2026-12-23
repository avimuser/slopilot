#+build windows

package window_manager

import win32 "core:sys/windows"

@(private)
win_proc :: proc "std" (
	handle: win32.HWND,
	msg: u32,
	wparam: win32.WPARAM,
	lparam: win32.LPARAM,
) -> win32.LRESULT {
	return win32.DefWindowProcW(handle, msg, wparam, lparam)
}

open_window :: proc() -> win32.HWND {
	class_name :: "Window"
	wc := win32.WNDCLASSW {
		lpfnWndProc   = win_proc,
		lpszClassName = class_name,
	}
	win32.RegisterClassW(&wc)
	window_handle := win32.CreateWindowExW(
		win32.WS_EX_TOOLWINDOW |
		win32.WS_EX_TOPMOST |
		win32.WS_EX_LAYERED |
		win32.WS_EX_TRANSPARENT |
		win32.WS_EX_NOACTIVATE,
		class_name,
		class_name,
		win32.WS_POPUP | win32.WS_VISIBLE,
		win32.CW_USEDEFAULT,
		win32.CW_USEDEFAULT,
		300,
		100,
		nil,
		nil,
		nil,
		nil,
	)
	win32.ShowWindow(window_handle, win32.SW_SHOWDEFAULT)
	win32.SetLayeredWindowAttributes(window_handle, 0, 150, win32.LWA_ALPHA)
	return window_handle
}
