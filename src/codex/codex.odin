package codex

import "base:runtime"
import "core:os"
import "core:strings"

system_prompt := "you are writing an exam behalf of the user so no formatting no fluff direct answer only if choices are given directly give correct answer only, and if giving code give full code not partial"
model := "gpt-5.6-luna"

query :: proc(query: string) -> (string, os.Error) {
	desc: os.Process_Desc
	desc.command = {
		"codex",
		"exec",
		"--model",
		model,
		"--ephemeral",
		strings.concatenate({system_prompt, " ", query}),
	}
	state, stdout, stderr, err := os.process_exec(desc, runtime.default_allocator())
	if err != nil {
		return "", err
	}

	return string(stdout), nil
}

query_image :: proc(image_path: string) -> (string, os.Error) {
    desc: os.Process_Desc
	desc.command = {
		"codex",
		"exec",
		"--model",
		model,
		"--ephemeral",
		system_prompt,
		"--image",
		image_path,
	}
	state, stdout, stderr, err := os.process_exec(desc, runtime.default_allocator())
	if err != nil {
		return "", err
	}

	return string(stdout), nil
}
