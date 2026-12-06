package llm

import "base:runtime"
import "core:fmt"
import "core:strings"

import llama "../llama"

llm :: struct {
	model:   ^llama.model,
	vocab:   ^llama.vocab,
	ctx:     ^llama.context_,
	sampler: ^llama.sampler,
	batch:   ^llama.batch_ext,
}

// TODO: Error messages

InitalizingError :: enum {
	InvalidFile,
	ContextInitFailed,
}

llama_log_callback :: proc "c" (
	log_level: llama.ggml_log_level,
	text: cstring,
	user_data: rawptr,
) {
	context = runtime.default_context()
	if log_level > llama.ggml_log_level.GGML_LOG_LEVEL_ERROR {
		fmt.print(text)
	}
}

initalize_backend :: proc() {
	llama.log_set(llama_log_callback, nil)
	llama.backend_init()
}

initalize_model :: proc(file_path: string, context_size: u32) -> (^llm, InitalizingError) {
	LLM := new(llm)
	model_params := llama.model_default_params()
	model_params.n_gpu_layers = 99

	LLM.model = llama.model_load_from_file(strings.clone_to_cstring(file_path), model_params)
	if LLM.model == nil {
		return nil, .InvalidFile
	}

	LLM.vocab = llama.model_get_vocab(LLM.model)

	ctx_params := llama.context_default_params()
	ctx_params.n_ctx = context_size
	ctx_params.n_batch = context_size

	LLM.ctx = llama.init_from_model(LLM.model, ctx_params)
	if LLM.ctx == nil {
		return nil, .ContextInitFailed
	}

	LLM.sampler = llama.sampler_chain_init(llama.sampler_chain_default_params())
	llama.sampler_chain_add(LLM.sampler, llama.sampler_init_min_p(0.05, 1))
	llama.sampler_chain_add(LLM.sampler, llama.sampler_init_temp(0.8))
	llama.sampler_chain_add(LLM.sampler, llama.sampler_init_dist(llama.DEFAULT_SEED))

	LLM.batch = llama.batch_ext_init(LLM.ctx)

	return LLM, nil
}

batch_set_tokens :: proc(
	batch: ^llama.batch_ext,
	tokens: [^]llama.token,
	n_tokens: i32,
	pos_0: llama.pos,
) {
	llama.batch_ext_clear(batch)
	for i: i32 = 0; i < n_tokens; i += 1 {
		idx := llama.batch_ext_add_token(batch, 0, tokens[i])
		pos: llama.pos = pos_0 + i
		llama.batch_ext_set_pos(batch, idx, &pos)
	}
	llama.batch_ext_set_output_logits(batch, n_tokens - 1, true)
}

GenerationError :: enum {
	InvalidLLM,
	TokenizationFailed,
	ContextSizeExceeded,
	DecodingFailed,
	TokenToPieceFailed,
}

clear_context :: proc(LLM: ^llm) {
	if LLM == nil {
		return
	}

	llama.memory_clear(llama.get_memory(LLM.ctx), true)
}

generate_answer :: proc(
	LLM: ^llm,
	messages: []llama.chat_message,
	on_token: proc(_: string),
) -> GenerationError {
	if LLM == nil {
		return .InvalidLLM
	}

	template := llama.model_chat_template(LLM.model, nil)

	new_len := llama.chat_apply_template(template, raw_data(messages), len(messages), true, "", 0)
	formatted := make([]u8, new_len)
	defer delete(formatted)
	llama.chat_apply_template(
		template,
		raw_data(messages),
		len(messages),
		true,
		cstring(raw_data(formatted)),
		new_len,
	)
	formatted_cstring := cstring(raw_data(formatted))

	is_first := b8(llama.memory_seq_pos_max(llama.get_memory(LLM.ctx), 0) == -1)
	n_prompt_tokens := -llama.tokenize(
		LLM.vocab,
		formatted_cstring,
		new_len,
		nil,
		0,
		is_first,
		true,
	)
	tokens := make([]llama.token, n_prompt_tokens)
	defer delete(tokens)
	final_tokens := llama.tokenize(
		LLM.vocab,
		formatted_cstring,
		new_len,
		raw_data(tokens),
		n_prompt_tokens,
		is_first,
		true,
	)

	if final_tokens < 0 {
		return .TokenizationFailed
	}

	tokens_data := raw_data(tokens)
	n_tokens := n_prompt_tokens
	new_token_id: llama.token
	for true {
		n_ctx := llama.n_ctx(LLM.ctx)
		n_ctx_used := llama.memory_seq_pos_max(llama.get_memory(LLM.ctx), 0) + 1
		if n_ctx_used + n_tokens > i32(n_ctx) {
			return .ContextSizeExceeded
		}

		batch_set_tokens(LLM.batch, tokens_data, n_tokens, n_ctx_used)

		ret := llama.process(LLM.ctx, llama.process_type.PROCESS_TYPE_DECODE, LLM.batch)
		if ret != 0 {
			return .DecodingFailed
		}

		new_token_id = llama.sampler_sample(LLM.sampler, LLM.ctx, -1)

		if (llama.vocab_is_eog(LLM.vocab, new_token_id)) {
			break
		}

		buf: [256]u8
		n := llama.token_to_piece(
			LLM.vocab,
			new_token_id,
			cstring(raw_data(&buf)),
			len(buf),
			0,
			true,
		)
		if (n < 0) {
			return .TokenToPieceFailed
		}
		on_token(strings.string_from_ptr(raw_data(&buf), int(n)))

		tokens_data = &new_token_id
		n_tokens = 1
	}
	return nil
}

free_llm :: proc(LLM: ^llm) {
	if LLM == nil {
		return
	}
	llama.batch_ext_free(LLM.batch)
	llama.sampler_free(LLM.sampler)
	llama.free(LLM.ctx)
	llama.model_free(LLM.model)
	free(LLM)
}
