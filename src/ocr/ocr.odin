package ocr

import "../llama"

import "core:strings"

OCR_Model :: struct {
	llama_model: ^llama.model,
	ctx:         ^llama.context_,
	vision_ctx:  ^llama.mtmd_context,
	sampler:     ^llama.sampler,
}

image_to_text :: proc (ocr_model : OCR_Model) {

}

InitalizingError :: enum {
	InvalidFile,
	ContextInitFailed,
	VisionContextInitFailed,
}

model_init :: proc(
	model_path, mmproj_path: string,
	ctx_size: u32,
) -> (
	^OCR_Model,
	InitalizingError,
) {
	ocr_model := new(OCR_Model)
	params := llama.model_default_params()
	ocr_model.llama_model = llama.model_load_from_file(
		strings.clone_to_cstring(model_path),
		params,
	)
	if ocr_model.llama_model == nil {
		return nil, .InvalidFile
	}

	ctx_params := llama.context_default_params()
	ctx_params.n_ctx = ctx_size
	ocr_model.ctx = llama.init_from_model(ocr_model.llama_model, ctx_params)
	if ocr_model.ctx == nil {
		return nil, .ContextInitFailed
	}

	vision_params := llama.mtmd_context_params_default()
	ocr_model.vision_ctx = llama.mtmd_init_from_file(
		strings.clone_to_cstring(mmproj_path),
		ocr_model.llama_model,
		vision_params,
	)
	if ocr_model.vision_ctx == nil {
		return nil, .VisionContextInitFailed
	}

	ocr_model.sampler = llama.sampler_init_greedy()

	return ocr_model, nil
}

free_model :: proc(ocr_model : ^OCR_Model) {
    if ocr_model == nil {
        return
    }
    llama.sampler_free(ocr_model.sampler)
    llama.mtmd_free(ocr_model.vision_ctx)
    llama.free(ocr_model.ctx)
    llama.model_free(ocr_model.llama_model)
    free(ocr_model)
}
