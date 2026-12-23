#+build windows

package screenshot

import "core:fmt"
import "core:image"
import "core:image/png"

import win "core:sys/windows"

foreign import gdi32 "system:Gdi32.lib"

@(default_calling_convention = "system")
foreign gdi32 {
	GdiFlush :: proc() -> win.BOOL ---
}

take_screenshot :: proc(x, y, width, height: i32, path: string) -> bool {
	if width <= 0 || height <= 0 || path == "" {
		return false
	}
	if width > win.GetSystemMetrics(win.SM_CXSCREEN) ||
	   height > win.GetSystemMetrics(win.SM_CYSCREEN) ||
	   i64(width) * i64(height) > image.MAX_DIMENSIONS {
		return false
	}

	screen_dc := win.GetDC(nil)
	if screen_dc == nil {
		return false
	}
	defer win.ReleaseDC(nil, screen_dc)

	// A negative height makes the bitmap rows run from top to bottom.
	info := win.BITMAPINFO {
		bmiHeader = win.BITMAPINFOHEADER {
			biSize = u32(size_of(win.BITMAPINFOHEADER)),
			biWidth = width,
			biHeight = -height,
			biPlanes = 1,
			biBitCount = 32,
			biCompression = win.BI_RGB,
		},
	}

	bits: rawptr
	bitmap := win.CreateDIBSection(screen_dc, &info, win.DIB_RGB_COLORS, &bits, nil, 0)
	if bitmap == nil {
		return false
	}
	defer win.DeleteObject(win.HGDIOBJ(bitmap))

	memory_dc := win.CreateCompatibleDC(screen_dc)
	if memory_dc == nil {
		return false
	}
	defer win.DeleteDC(memory_dc)

	previous := win.SelectObject(memory_dc, win.HGDIOBJ(bitmap))
	if previous == nil {
		return false
	}
	defer win.SelectObject(memory_dc, previous)

	if !win.BitBlt(memory_dc, 0, 0, width, height, screen_dc, x, y, win.SRCCOPY | win.CAPTUREBLT) {
		return false
	}
	if !GdiFlush() {
		return false
	}

	// Convert GDI's BGRX pixels to opaque RGBA.
	pixel_count := int(width) * int(height)
	byte_count := pixel_count * 4

	pixels := make([dynamic]u8, byte_count)
	defer delete(pixels)
	src := (cast([^]u8)bits)[:byte_count]

	for i in 0 ..< pixel_count {
		offset := i * 4
		pixels[offset] = src[offset + 2]
		pixels[offset + 1] = src[offset + 1]
		pixels[offset + 2] = src[offset]
		pixels[offset + 3] = 255
	}

	img := image.Image {
		width  = int(width),
		height = int(height),
		channels = 4,
		depth = 8,
		pixels = pixels,
	}

	err := png.save_to_file(path, &img)
	if err != nil {
		fmt.println(err)
		return false
	}

	return true
}
