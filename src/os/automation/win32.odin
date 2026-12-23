package automation

import win32 "core:sys/windows"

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
