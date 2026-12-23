#+build windows

package clipboard

import "core:strings"
import win32 "core:sys/windows"

get_text :: proc() -> string {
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
	defer win32.GlobalUnlock(win32.HGLOBAL(handle))

	return strings.clone_from_cstring(text)
}
