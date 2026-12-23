package agy

import "base:runtime"
import "core:fmt"
import "core:os"
import "core:strings"

system_prompt := "you are writing an exam behalf of the user so no formatting no fluff direct answer only if choices are given directly give correct answer only, and if giving code give full code not partial"
model := "gemini-helium-low"

query :: proc(query: string) -> (string, bool) {
	prompt := strings.concatenate({system_prompt, ": ", query})
	defer delete(prompt)

	desc: os.Process_Desc
	desc.command = {
		"agy",
		"--model",
		model,
		"-p",
		prompt,
	}
	state, stdout, stderr, err := os.process_exec(desc, runtime.default_allocator())
	if err != nil {
		delete(stdout)
		delete(stderr)
		return strings.clone(os.error_string(err)), false
	}
	if !state.exited || state.exit_code != 0 {
		delete(stdout)
		if len(stderr) > 0 {
			return string(stderr), false
		}
		delete(stderr)
		return fmt.aprintf("agy exited with code %d", state.exit_code), false
	}

	delete(stderr)
	return string(stdout), true
}

query_image :: proc(image_path: string) -> (string, bool) {
	dir, filename := os.split_path(image_path)
	prompt := strings.concatenate({system_prompt, " image: ", filename})
	defer delete(prompt)

	desc: os.Process_Desc
	desc.command = {
		"agy",
		"--add-dir",
		dir,
		"--model",
		model,
		"-p",
		prompt,
	}
	state, stdout, stderr, err := os.process_exec(desc, runtime.default_allocator())
	if err != nil {
		delete(stdout)
		delete(stderr)
		return strings.clone(os.error_string(err)), false
	}
	if !state.exited || state.exit_code != 0 {
		delete(stdout)
		if len(stderr) > 0 {
			return string(stderr), false
		}
		delete(stderr)
		return fmt.aprintf("agy exited with code %d", state.exit_code), false
	}

	delete(stderr)
	return string(stdout), true
}
