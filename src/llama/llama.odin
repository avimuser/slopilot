package llama

when ODIN_OS == .Windows {
    foreign import llama {
        "windows/ggml-base.lib",
        "windows/ggml-cpu.lib",
        "windows/ggml-vulkan.lib",
        "windows/ggml.lib",
        "windows/llama-common.lib",
        "windows/llama.lib",
        "windows/mtmd.lib",

        "system:ucrt.lib",
        "system:Advapi32.lib",
        "system:User32.lib",

        "system:vulkan-1.lib",
    }
}

memory_i :: rawptr
memory_t :: ^memory_i
pos :: i32
token :: i32
seq_id :: i32
vocab_type :: enum u32 {VOCAB_TYPE_NONE = 0, VOCAB_TYPE_SPM = 1, VOCAB_TYPE_BPE = 2, VOCAB_TYPE_WPM = 3, VOCAB_TYPE_UGM = 4, VOCAB_TYPE_RWKV = 5, VOCAB_TYPE_PLAMO2 = 6, VOCAB_TYPE_TEST = 7, VOCAB_TYPE_PLAMO3 = 8 }
rope_type :: enum i32 {ROPE_TYPE_NONE = -1, ROPE_TYPE_NORM = 0, ROPE_TYPE_NEOX = 2, ROPE_TYPE_MROPE = 8, ROPE_TYPE_IMROPE = 40, ROPE_TYPE_VISION = 24 }
token_type :: enum u32 {TOKEN_TYPE_UNDEFINED = 0, TOKEN_TYPE_NORMAL = 1, TOKEN_TYPE_UNKNOWN = 2, TOKEN_TYPE_CONTROL = 3, TOKEN_TYPE_USER_DEFINED = 4, TOKEN_TYPE_UNUSED = 5, TOKEN_TYPE_BYTE = 6 }
token_attr :: enum u32 {TOKEN_ATTR_UNDEFINED = 0, TOKEN_ATTR_UNKNOWN = 1, TOKEN_ATTR_UNUSED = 2, TOKEN_ATTR_NORMAL = 4, TOKEN_ATTR_CONTROL = 8, TOKEN_ATTR_USER_DEFINED = 16, TOKEN_ATTR_BYTE = 32, TOKEN_ATTR_NORMALIZED = 64, TOKEN_ATTR_LSTRIP = 128, TOKEN_ATTR_RSTRIP = 256, TOKEN_ATTR_SINGLE_WORD = 512 }
ftype :: enum u32 {FTYPE_ALL_F32 = 0, FTYPE_MOSTLY_F16 = 1, FTYPE_MOSTLY_Q4_0 = 2, FTYPE_MOSTLY_Q4_1 = 3, FTYPE_MOSTLY_Q8_0 = 7, FTYPE_MOSTLY_Q5_0 = 8, FTYPE_MOSTLY_Q5_1 = 9, FTYPE_MOSTLY_Q2_K = 10, FTYPE_MOSTLY_Q3_K_S = 11, FTYPE_MOSTLY_Q3_K_M = 12, FTYPE_MOSTLY_Q3_K_L = 13, FTYPE_MOSTLY_Q4_K_S = 14, FTYPE_MOSTLY_Q4_K_M = 15, FTYPE_MOSTLY_Q5_K_S = 16, FTYPE_MOSTLY_Q5_K_M = 17, FTYPE_MOSTLY_Q6_K = 18, FTYPE_MOSTLY_IQ2_XXS = 19, FTYPE_MOSTLY_IQ2_XS = 20, FTYPE_MOSTLY_Q2_K_S = 21, FTYPE_MOSTLY_IQ3_XS = 22, FTYPE_MOSTLY_IQ3_XXS = 23, FTYPE_MOSTLY_IQ1_S = 24, FTYPE_MOSTLY_IQ4_NL = 25, FTYPE_MOSTLY_IQ3_S = 26, FTYPE_MOSTLY_IQ3_M = 27, FTYPE_MOSTLY_IQ2_S = 28, FTYPE_MOSTLY_IQ2_M = 29, FTYPE_MOSTLY_IQ4_XS = 30, FTYPE_MOSTLY_IQ1_M = 31, FTYPE_MOSTLY_BF16 = 32, FTYPE_MOSTLY_TQ1_0 = 36, FTYPE_MOSTLY_TQ2_0 = 37, FTYPE_MOSTLY_MXFP4_MOE = 38, FTYPE_MOSTLY_NVFP4 = 39, FTYPE_MOSTLY_Q1_0 = 40, FTYPE_MOSTLY_Q2_0 = 41, FTYPE_MOSTLY_F8_E4M3 = 42, FTYPE_GUESSED = 1024 }
rope_scaling_type :: enum i32 {ROPE_SCALING_TYPE_UNSPECIFIED = -1, ROPE_SCALING_TYPE_NONE = 0, ROPE_SCALING_TYPE_LINEAR = 1, ROPE_SCALING_TYPE_YARN = 2, ROPE_SCALING_TYPE_LONGROPE = 3, ROPE_SCALING_TYPE_MAX_VALUE = 3 }
pooling_type :: enum i32 {POOLING_TYPE_UNSPECIFIED = -1, POOLING_TYPE_NONE = 0, POOLING_TYPE_MEAN = 1, POOLING_TYPE_CLS = 2, POOLING_TYPE_LAST = 3, POOLING_TYPE_RANK = 4 }
attention_type :: enum i32 {ATTENTION_TYPE_UNSPECIFIED = -1, ATTENTION_TYPE_CAUSAL = 0, ATTENTION_TYPE_NON_CAUSAL = 1 }
flash_attn_type :: enum i32 {FLASH_ATTN_TYPE_AUTO = -1, FLASH_ATTN_TYPE_DISABLED = 0, FLASH_ATTN_TYPE_ENABLED = 1 }
split_mode :: enum u32 {SPLIT_MODE_NONE = 0, SPLIT_MODE_LAYER = 1, SPLIT_MODE_ROW = 2, SPLIT_MODE_TENSOR = 3 }
load_mode :: enum i32 {LOAD_MODE_AUTO = -1, LOAD_MODE_NONE = 0, LOAD_MODE_MMAP = 1, LOAD_MODE_MLOCK = 2, LOAD_MODE_MMAP_MLOCK = 3, LOAD_MODE_DIRECT_IO = 4 }
lazy_mode :: enum u32 {LAZY_MODE_OFF = 0, LAZY_MODE_AUTO = 1, LAZY_MODE_ON = 2 }
context_type :: enum u32 {CONTEXT_TYPE_DEFAULT = 0, CONTEXT_TYPE_MTP = 1 }
token_data :: struct {
    id: token,
    logit: f32,
    p: f32,
}
token_data_array :: struct {
    data: ^token_data,
    size: uint,
    selected: i64,
    sorted: b8,
}
progress_callback :: #type proc "c" (progress: f32, user_data: rawptr) -> b8
batch :: struct {
    n_tokens: i32,
    token_m: ^token,
    embd_m: ^f32,
    pos_m: ^pos,
    n_seq_id: ^i32,
    seq_id_m: ^^seq_id,
    logits: [^]i8,
}
model_kv_override_type :: enum u32 {KV_OVERRIDE_TYPE_INT = 0, KV_OVERRIDE_TYPE_FLOAT = 1, KV_OVERRIDE_TYPE_BOOL = 2, KV_OVERRIDE_TYPE_STR = 3 }
model_meta_key :: enum u32 {MODEL_META_KEY_SAMPLING_SEQUENCE = 0, MODEL_META_KEY_SAMPLING_TOP_K = 1, MODEL_META_KEY_SAMPLING_TOP_P = 2, MODEL_META_KEY_SAMPLING_MIN_P = 3, MODEL_META_KEY_SAMPLING_XTC_PROBABILITY = 4, MODEL_META_KEY_SAMPLING_XTC_THRESHOLD = 5, MODEL_META_KEY_SAMPLING_TEMP = 6, MODEL_META_KEY_SAMPLING_PENALTY_LAST_N = 7, MODEL_META_KEY_SAMPLING_PENALTY_REPEAT = 8, MODEL_META_KEY_SAMPLING_MIROSTAT = 9, MODEL_META_KEY_SAMPLING_MIROSTAT_TAU = 10, MODEL_META_KEY_SAMPLING_MIROSTAT_ETA = 11 }
process_type :: enum u32 {PROCESS_TYPE_ENCODE = 0, PROCESS_TYPE_DECODE = 1 }
model_kv_override :: struct {
    tag: model_kv_override_type,
    key: [128]i8,
}
ggml_backend_buffer_type :: rawptr
ggml_backend_buffer_type_t :: ^ggml_backend_buffer_type
model_tensor_buft_override :: struct {
    pattern: cstring,
    buft: ggml_backend_buffer_type_t,
}
ggml_backend_device :: rawptr
ggml_backend_dev_t :: ^ggml_backend_device
model_params :: struct {
    devices: [^]ggml_backend_dev_t,
    tensor_buft_overrides: [^]model_tensor_buft_override,
    n_gpu_layers: i32,
    split_mode_m: split_mode,
    load_mode_m: load_mode,
    lazy_mode_m: lazy_mode,
    main_gpu: i32,
    tensor_split: ^f32,
    progress_callback_m: progress_callback,
    progress_callback_user_data: rawptr,
    kv_overrides: [^]model_kv_override,
    vocab_only: b8,
    check_tensors: b8,
    use_extra_bufts: b8,
    no_host: b8,
    no_alloc: b8,
    load_mtp: b8,
}
sampler_context_t :: rawptr
sampler :: struct {
    iface: ^sampler_i,
    ctx: sampler_context_t,
}
sampler_seq_config :: struct {
    seq_id_m: seq_id,
    sampler_m: ^sampler,
}
ggml_type :: enum u32 {GGML_TYPE_F32 = 0, GGML_TYPE_F16 = 1, GGML_TYPE_Q4_0 = 2, GGML_TYPE_Q4_1 = 3, GGML_TYPE_Q5_0 = 6, GGML_TYPE_Q5_1 = 7, GGML_TYPE_Q8_0 = 8, GGML_TYPE_Q8_1 = 9, GGML_TYPE_Q2_K = 10, GGML_TYPE_Q3_K = 11, GGML_TYPE_Q4_K = 12, GGML_TYPE_Q5_K = 13, GGML_TYPE_Q6_K = 14, GGML_TYPE_Q8_K = 15, GGML_TYPE_IQ2_XXS = 16, GGML_TYPE_IQ2_XS = 17, GGML_TYPE_IQ3_XXS = 18, GGML_TYPE_IQ1_S = 19, GGML_TYPE_IQ4_NL = 20, GGML_TYPE_IQ3_S = 21, GGML_TYPE_IQ2_S = 22, GGML_TYPE_IQ4_XS = 23, GGML_TYPE_I8 = 24, GGML_TYPE_I16 = 25, GGML_TYPE_I32 = 26, GGML_TYPE_I64 = 27, GGML_TYPE_F64 = 28, GGML_TYPE_IQ1_M = 29, GGML_TYPE_BF16 = 30, GGML_TYPE_TQ1_0 = 34, GGML_TYPE_TQ2_0 = 35, GGML_TYPE_MXFP4 = 39, GGML_TYPE_NVFP4 = 40, GGML_TYPE_Q1_0 = 41, GGML_TYPE_Q2_0 = 42, GGML_TYPE_F8_E4M3 = 43, GGML_TYPE_COUNT = 44 }
ggml_backend_buffer :: struct #packed {}
ggml_op :: enum u32 {GGML_OP_NONE = 0, GGML_OP_DUP = 1, GGML_OP_ADD = 2, GGML_OP_ADD_ID = 3, GGML_OP_ACC = 4, GGML_OP_SUB = 5, GGML_OP_MUL = 6, GGML_OP_DIV = 7, GGML_OP_SQR = 8, GGML_OP_SQRT = 9, GGML_OP_LOG = 10, GGML_OP_SIN = 11, GGML_OP_COS = 12, GGML_OP_SUM = 13, GGML_OP_SUM_ROWS = 14, GGML_OP_CUMSUM = 15, GGML_OP_MEAN = 16, GGML_OP_ARGMAX = 17, GGML_OP_COUNT_EQUAL = 18, GGML_OP_REPEAT = 19, GGML_OP_REPEAT_BACK = 20, GGML_OP_CONCAT = 21, GGML_OP_SILU_BACK = 22, GGML_OP_NORM = 23, GGML_OP_RMS_NORM = 24, GGML_OP_RMS_NORM_BACK = 25, GGML_OP_GROUP_NORM = 26, GGML_OP_L2_NORM = 27, GGML_OP_MUL_MAT = 28, GGML_OP_MUL_MAT_ID = 29, GGML_OP_OUT_PROD = 30, GGML_OP_SCALE = 31, GGML_OP_SET = 32, GGML_OP_CPY = 33, GGML_OP_CONT = 34, GGML_OP_RESHAPE = 35, GGML_OP_VIEW = 36, GGML_OP_PERMUTE = 37, GGML_OP_TRANSPOSE = 38, GGML_OP_GET_ROWS = 39, GGML_OP_GET_ROWS_BACK = 40, GGML_OP_SET_ROWS = 41, GGML_OP_DIAG = 42, GGML_OP_SOFT_MAX = 43, GGML_OP_SOFT_MAX_BACK = 44, GGML_OP_ROPE = 45, GGML_OP_ROPE_BACK = 46, GGML_OP_CLAMP = 47, GGML_OP_CONV_TRANSPOSE_1D = 48, GGML_OP_IM2COL = 49, GGML_OP_IM2COL_BACK = 50, GGML_OP_IM2COL_3D = 51, GGML_OP_COL2IM_1D = 52, GGML_OP_CONV_2D = 53, GGML_OP_CONV_3D = 54, GGML_OP_CONV_2D_DW = 55, GGML_OP_CONV_TRANSPOSE_2D = 56, GGML_OP_POOL_1D = 57, GGML_OP_POOL_2D = 58, GGML_OP_POOL_2D_BACK = 59, GGML_OP_UPSCALE = 60, GGML_OP_PAD = 61, GGML_OP_PAD_REFLECT_1D = 62, GGML_OP_ROLL = 63, GGML_OP_ARANGE = 64, GGML_OP_TIMESTEP_EMBEDDING = 65, GGML_OP_ARGSORT = 66, GGML_OP_TOP_K = 67, GGML_OP_LEAKY_RELU = 68, GGML_OP_TRI = 69, GGML_OP_FILL = 70, GGML_OP_FLASH_ATTN_EXT = 71, GGML_OP_FLASH_ATTN_BACK = 72, GGML_OP_SSM_CONV = 73, GGML_OP_SSM_SCAN = 74, GGML_OP_WIN_PART = 75, GGML_OP_WIN_UNPART = 76, GGML_OP_GET_REL_POS = 77, GGML_OP_ADD_REL_POS = 78, GGML_OP_RWKV_WKV6 = 79, GGML_OP_GATED_LINEAR_ATTN = 80, GGML_OP_RWKV_WKV7 = 81, GGML_OP_SOLVE_TRI = 82, GGML_OP_GATED_DELTA_NET = 83, GGML_OP_LIGHTNING_INDEXER = 84, GGML_OP_DSV4_HC_COMB = 85, GGML_OP_DSV4_HC_PRE = 86, GGML_OP_DSV4_HC_POST = 87, GGML_OP_TOP_K_MASK = 88, GGML_OP_UNARY = 89, GGML_OP_MAP_CUSTOM1 = 90, GGML_OP_MAP_CUSTOM2 = 91, GGML_OP_MAP_CUSTOM3 = 92, GGML_OP_CUSTOM = 93, GGML_OP_CROSS_ENTROPY_LOSS = 94, GGML_OP_CROSS_ENTROPY_LOSS_BACK = 95, GGML_OP_OPT_STEP_ADAMW = 96, GGML_OP_OPT_STEP_SGD = 97, GGML_OP_GLU = 98, GGML_OP_COUNT = 99 }
ggml_tensor :: struct {
    type: ggml_type,
    buffer: ^ggml_backend_buffer,
    ne: [4]i64,
    nb: [4]uint,
    op: ggml_op,
    op_params: [16]i32,
    flags: i32,
    src: [10]^ggml_tensor,
    view_src: ^ggml_tensor,
    view_offs: uint,
    data: rawptr,
    name: [64]i8,
    extra: rawptr,
    padding: [8]i8,
}
ggml_backend_sched_eval_callback :: #type proc "c" (t: ^ggml_tensor, ask: b8, user_data: rawptr) -> b8
ggml_abort_callback :: #type proc "c" (data: rawptr) -> b8
context_ :: rawptr
context_params :: struct {
    n_ctx: u32,
    n_batch: u32,
    n_ubatch: u32,
    n_seq_max: u32,
    n_rs_seq: u32,
    n_outputs_max: u32,
    n_outputs_max_per_seq: u32,
    n_threads: i32,
    n_threads_batch: i32,
    ctx_type: context_type,
    rope_scaling_type_m: rope_scaling_type,
    pooling_type_m: pooling_type,
    attention_type_m: attention_type,
    flash_attn_type_m: flash_attn_type,
    rope_freq_base: f32,
    rope_freq_scale: f32,
    yarn_ext_factor: f32,
    yarn_attn_factor: f32,
    yarn_beta_fast: f32,
    yarn_beta_slow: f32,
    yarn_orig_ctx: u32,
    cb_eval: ggml_backend_sched_eval_callback,
    cb_eval_user_data: rawptr,
    type_k: ggml_type,
    type_v: ggml_type,
    moe_cache_size: uint,
    moe_cache_cpu_share: f32,
    abort_callback: ggml_abort_callback,
    abort_callback_data: rawptr,
    embeddings: b8,
    offload_kqv: b8,
    no_perf: b8,
    op_offload: b8,
    swa_full: b8,
    kv_unified: b8,
    samplers: [^]sampler_seq_config,
    n_samplers: uint,
    ctx_other: ^context_,
}
model_tensor_override :: struct {
    pattern: cstring,
    type: ggml_type,
}
model_imatrix_data :: struct {
    name: cstring,
    data: ^f32,
    size: uint,
}
model_quantize_params :: struct {
    nthread: i32,
    ftype_m: ftype,
    output_tensor_type: ggml_type,
    token_embedding_type: ggml_type,
    allow_requantize: b8,
    quantize_output_tensor: b8,
    only_copy: b8,
    pure: b8,
    keep_split: b8,
    dry_run: b8,
    imatrix: ^model_imatrix_data,
    kv_overrides: [^]model_kv_override,
    tt_overrides: [^]model_tensor_override,
    prune_layers: [^]i32,
    max_buf_size: uint,
}
logit_bias :: struct {
    token_m: token,
    bias: f32,
}
sampler_chain_params :: struct {
    no_perf: b8,
}
chat_message :: struct {
    role: cstring,
    content: cstring,
}
model_set_tensor_data_t :: #type proc "c" (tensor: ^ggml_tensor, userdata: rawptr)
state_seq_flags :: u32
embd :: struct {
    data: ^f32,
    n_rows: uint,
    n_embd: uint,
}
sampler_data :: struct {
    logits: [^]ggml_tensor,
    probs: [^]ggml_tensor,
    sampled: ^ggml_tensor,
    candidates: [^]ggml_tensor,
}
name_func_ptr_anon_0 :: #type proc "c" (smpl: ^sampler) -> cstring
accept_func_ptr_anon_1 :: #type proc "c" (smpl: ^sampler, token_p: token)
apply_func_ptr_anon_2 :: #type proc "c" (smpl: ^sampler, cur_p: ^token_data_array)
reset_func_ptr_anon_3 :: #type proc "c" (smpl: ^sampler)
clone_func_ptr_anon_4 :: #type proc "c" (smpl: ^sampler) -> ^sampler
free_func_ptr_anon_5 :: #type proc "c" (smpl: ^sampler)
backend_init_func_ptr_anon_6 :: #type proc "c" (smpl: ^sampler, buft: ggml_backend_buffer_type_t, n_outputs_max_per_seq: u32) -> b8
ggml_context :: rawptr
ggml_cgraph :: rawptr
backend_accept_func_ptr_anon_7 :: #type proc "c" (smpl: ^sampler, ctx: ^ggml_context, gf: ^ggml_cgraph, selected_token: ^ggml_tensor)
backend_apply_func_ptr_anon_8 :: #type proc "c" (smpl: ^sampler, ctx: ^ggml_context, gf: ^ggml_cgraph, data: ^sampler_data)
backend_set_input_func_ptr_anon_9 :: #type proc "c" (smpl: ^sampler)
backend_reset_func_ptr_anon_10 :: #type proc "c" (smpl: ^sampler)
copy_state_func_ptr_anon_11 :: #type proc "c" (src: ^sampler, dst: ^sampler)
sampler_i :: struct {
    name: name_func_ptr_anon_0,
    accept: accept_func_ptr_anon_1,
    apply: apply_func_ptr_anon_2,
    reset: reset_func_ptr_anon_3,
    clone: clone_func_ptr_anon_4,
    free: free_func_ptr_anon_5,
    backend_init: backend_init_func_ptr_anon_6,
    backend_accept: backend_accept_func_ptr_anon_7,
    backend_apply: backend_apply_func_ptr_anon_8,
    backend_set_input: backend_set_input_func_ptr_anon_9,
    backend_reset: backend_reset_func_ptr_anon_10,
    copy_state: copy_state_func_ptr_anon_11,
}
perf_context_data :: struct {
    t_start_ms: f64,
    t_load_ms: f64,
    t_p_eval_ms: f64,
    t_eval_ms: f64,
    n_p_eval: i32,
    n_eval: i32,
    n_reused: i32,
    n_reallocs_same: i32,
    n_reallocs_diff: i32,
}
perf_sampler_data :: struct {
    t_sample_ms: f64,
    n_sample: i32,
}
opt_param_filter :: #type proc "c" (tensor: ^ggml_tensor, userdata: rawptr) -> b8
adamw_struct_anon_12 :: struct {
    alpha: f32,
    beta1: f32,
    beta2: f32,
    eps: f32,
    wd: f32,
}
sgd_struct_anon_13 :: struct {
    alpha: f32,
    wd: f32,
}
ggml_opt_optimizer_params :: struct {
    adamw: adamw_struct_anon_12,
    sgd: sgd_struct_anon_13,
}
ggml_opt_get_optimizer_params :: #type proc "c" (userdata: rawptr) -> ggml_opt_optimizer_params
ggml_opt_optimizer_type :: enum u32 {GGML_OPT_OPTIMIZER_TYPE_ADAMW = 0, GGML_OPT_OPTIMIZER_TYPE_SGD = 1, GGML_OPT_OPTIMIZER_TYPE_COUNT = 2 }
opt_params :: struct {
    n_ctx_train: u32,
    param_filter: opt_param_filter,
    param_filter_ud: rawptr,
    get_opt_pars: ggml_opt_get_optimizer_params,
    get_opt_pars_ud: rawptr,
    optimizer_type: ggml_opt_optimizer_type,
}
mtmd_input_chunk_type :: enum u32 {MTMD_INPUT_CHUNK_TYPE_TEXT = 0, MTMD_INPUT_CHUNK_TYPE_IMAGE = 1, MTMD_INPUT_CHUNK_TYPE_AUDIO = 2, MTMD_INPUT_CHUNK_TYPE_COUNT = 3 }
mtmd_video_template :: enum u32 {MTMD_VIDEO_TEMPLATE_DEFAULT = 0, MTMD_VIDEO_TEMPLATE_LFM3 = 1, MTMD_VIDEO_TEMPLATE_LFM3_OMNI = 2, MTMD_VIDEO_TEMPLATE_QWEN3VL = 3 }
mtmd_input_text :: struct {
    text: cstring,
    text_len: uint,
    add_special: b8,
    parse_special: b8,
}
mtmd_bitmap :: rawptr
mtmd_input_part :: struct {
    text: ^mtmd_input_text,
    bitmap: ^mtmd_bitmap,
}
mtmd_progress_callback :: #type proc "c" (progress: f32, user_data: rawptr) -> b8
mtmd_context_params :: struct {
    use_gpu: b8,
    device: ggml_backend_dev_t,
    print_timings: b8,
    n_threads: i32,
    image_marker: cstring,
    media_marker: cstring,
    flash_attn_type_m: flash_attn_type,
    warmup: b8,
    image_min_tokens: i32,
    image_max_tokens: i32,
    cb_eval: ggml_backend_sched_eval_callback,
    cb_eval_user_data: rawptr,
    batch_max_tokens: i32,
    progress_callback_m: mtmd_progress_callback,
    progress_callback_user_data: rawptr,
}
mtmd_video_config :: struct {
    tmpl: mtmd_video_template,
    fps: f32,
    n_frames: i32,
    frame_width: i32,
    frame_height: i32,
}
mtmd_bitmap_lazy_callback :: #type proc "c" (chunk_idx: uint, user_data: rawptr, out_bitmap: ^^mtmd_bitmap, out_text: ^cstring) -> i32
mtmd_decoder_pos :: struct {
    t: u32,
    x: u32,
    y: u32,
    z: u32,
}
mtmd_caps :: struct {
    inp_vision: b8,
    inp_audio: b8,
    gen_audio: b8,
}
mtmd_audio_stream_params :: struct {
    step_ms: i32,
    prompt: ^token,
    n_prompt: uint,
}
mtmd_gen_audio_type :: enum u32 {MTMD_GEN_AUDIO_TYPE_NONE = 0, MTMD_GEN_AUDIO_TYPE_QWEN3TTS = 1, MTMD_GEN_AUDIO_TYPE_POCKETTTS = 2, MTMD_GEN_AUDIO_TYPE_SOPRANO = 3, MTMD_GEN_AUDIO_TYPE_LFM3A = 4, MTMD_GEN_AUDIO_TYPE_CHATTERBOX = 5, MTMD_GEN_AUDIO_TYPE_DRAMA3 = 6 }
mtmd_gen_audio_info :: struct {
    type: mtmd_gen_audio_type,
    sample_rate: i32,
    model_variant: cstring,
    n_voices: i32,
}
mtmd_gen_process_type :: enum u32 {MTMD_GEN_PROCESS_TYPE_GEN_CODE = 0, MTMD_GEN_PROCESS_TYPE_GEN_WAV = 1 }
mtmd_gen_inp :: struct {
    type: mtmd_gen_process_type,
    code0: i32,
    embd_m: ^f32,
    top_k: i32,
    top_p: f32,
    temp: f32,
    penalty_repeat: f32,
    penalty_last_n: i32,
    codes: [^]i32,
    n_codes: uint,
    feats: [^]f32,
    n_feats: uint,
}
mtmd_gen_out :: struct {
    codes: [^]i32,
    n_codes: uint,
    feats: [^]f32,
    n_feats: uint,
    embd_m: ^f32,
    is_eos: b8,
    audio: ^f32,
    n_samples: uint,
}
mtmd_gen_state_params :: struct {
    seed: u32,
}
mtmd_helper_video_init_params :: struct {
    fps_target: f32,
    ffmpeg_bin_dir: cstring,
    timestamp_interval_ms: i64,
    no_soundtrack: b8,
}
mtmd_helper_init_opt :: struct {
    video_params: mtmd_helper_video_init_params,
}
mtmd_helper_video :: struct #packed {}
mtmd_helper_bitmap_wrapper :: struct {
    bitmap: ^mtmd_bitmap,
    video_ctx: ^mtmd_helper_video,
}
mtmd_helper_embd_batch :: struct {
    n_tokens: i32,
    embd_m: ^f32,
    n_embd: i32,
    pos_m: ^pos,
    n_pos: i32,
    seq_id_m: seq_id,
}
mtmd_helper_post_decode_callback :: #type proc "c" (batch_p: ^mtmd_helper_embd_batch, user_data: rawptr) -> i32
mtmd_helper_video_info :: struct {
    width: u32,
    height: u32,
    fps: f32,
    n_frames: i32,
}
mtmd_helper_cap :: struct {
    chat: b8,
    vision: b8,
    audio: b8,
    video: b8,
    audio_stream: b8,
    text_gen: b8,
    audio_gen: b8,
    audio_gen_spk_ref: b8,
}
mtmd_helper_gen_audio_outtype :: enum u32 {MTMD_HELPER_GEN_AUDIO_OUTTYPE_PCM = 0, MTMD_HELPER_GEN_AUDIO_OUTTYPE_WAV = 1 }
mtmd_helper_gen_audio_out_mode :: enum u32 {MTMD_HELPER_GEN_AUDIO_OUT_AUTO = 0, MTMD_HELPER_GEN_AUDIO_OUT_TEXT = 1, MTMD_HELPER_GEN_AUDIO_OUT_AUDIO = 2, MTMD_HELPER_GEN_AUDIO_OUT_MIXED = 3 }
mtmd_helper_gen_audio_inp :: struct {
    stream: b8,
    seq_id_m: seq_id,
    prompt: cstring,
    prompt_len: uint,
    n_past: i32,
    out_mode: mtmd_helper_gen_audio_out_mode,
    speaker_ref: ^mtmd_bitmap,
    lang: cstring,
    top_k: i32,
    top_p: f32,
    temp: f32,
    seed: u32,
    out_type: mtmd_helper_gen_audio_outtype,
}
mtmd_helper_resampler :: struct #packed {}
mtmd_helper_gen_audio :: struct #packed {}
ggml_numa_strategy :: enum u32 {GGML_NUMA_STRATEGY_DISABLED = 0, GGML_NUMA_STRATEGY_DISTRIBUTE = 1, GGML_NUMA_STRATEGY_ISOLATE = 2, GGML_NUMA_STRATEGY_NUMACTL = 3, GGML_NUMA_STRATEGY_MIRROR = 4, GGML_NUMA_STRATEGY_COUNT = 5 }
ggml_threadpool :: rawptr
ggml_threadpool_t :: ^ggml_threadpool
model :: rawptr
gguf_context :: rawptr
vocab :: rawptr
adapter_lora :: rawptr
batch_ext :: rawptr
ggml_log_level :: enum u32 {GGML_LOG_LEVEL_NONE = 0, GGML_LOG_LEVEL_DEBUG = 1, GGML_LOG_LEVEL_INFO = 2, GGML_LOG_LEVEL_WARN = 3, GGML_LOG_LEVEL_ERROR = 4, GGML_LOG_LEVEL_CONT = 5 }
ggml_log_callback :: #type proc "c" (level: ggml_log_level, text: cstring, user_data: rawptr)
ggml_opt_dataset :: rawptr
ggml_opt_dataset_t :: ^ggml_opt_dataset
ggml_opt_result :: rawptr
ggml_opt_result_t :: ^ggml_opt_result
ggml_opt_context :: rawptr
ggml_opt_context_t :: ^ggml_opt_context
ggml_opt_epoch_callback :: #type proc "c" (train: b8, opt_ctx: ggml_opt_context_t, dataset: ggml_opt_dataset_t, result: ggml_opt_result_t, ibatch: i64, ibatch_max: i64, t_start_us: i64)
mtmd_context :: rawptr
mtmd_input_chunk :: rawptr
mtmd_input_chunks :: rawptr
mtmd_image_tokens :: rawptr
mtmd_batch :: rawptr
mtmd_audio_stream :: rawptr
mtmd_gen_state :: rawptr

@(default_calling_convention = "c")
foreign llama {
    @(link_name = "llama_ftype_name")
    ftype_name :: proc(ftype_p: ftype) -> cstring ---

    @(link_name = "llama_flash_attn_type_name")
    flash_attn_type_name :: proc(flash_attn_type_p: flash_attn_type) -> cstring ---

    @(link_name = "llama_load_mode_name")
    load_mode_name :: proc(load_mode_p: load_mode) -> cstring ---

    @(link_name = "llama_load_mode_from_str")
    load_mode_from_str :: proc(str: cstring) -> load_mode ---

    @(link_name = "llama_version")
    version :: proc() -> cstring ---

    @(link_name = "llama_model_default_params")
    model_default_params :: proc() -> model_params ---

    @(link_name = "llama_context_default_params")
    context_default_params :: proc() -> context_params ---

    @(link_name = "llama_sampler_chain_default_params")
    sampler_chain_default_params :: proc() -> sampler_chain_params ---

    @(link_name = "llama_model_quantize_default_params")
    model_quantize_default_params :: proc() -> model_quantize_params ---

    @(link_name = "llama_backend_init")
    backend_init :: proc() ---

    @(link_name = "llama_backend_free")
    backend_free :: proc() ---

    @(link_name = "llama_numa_init")
    numa_init :: proc(numa: ggml_numa_strategy) ---

    @(link_name = "llama_attach_threadpool")
    attach_threadpool :: proc(ctx: ^context_, threadpool: ggml_threadpool_t, threadpool_batch: ggml_threadpool_t) ---

    @(link_name = "llama_detach_threadpool")
    detach_threadpool :: proc(ctx: ^context_) ---

    @(link_name = "llama_model_init_from_user")
    model_init_from_user :: proc(metadata: ^gguf_context, set_tensor_data: model_set_tensor_data_t, set_tensor_data_ud: rawptr, params: model_params) -> ^model ---

    @(link_name = "llama_model_load_from_file")
    model_load_from_file :: proc(path_model: cstring, params: model_params) -> ^model ---

    @(link_name = "llama_model_load_from_file_ptr")
    model_load_from_file_ptr :: proc(file: ^i32, params: model_params) -> ^model ---

    @(link_name = "llama_model_load_from_splits")
    model_load_from_splits :: proc(paths: [^]cstring, n_paths: uint, params: model_params) -> ^model ---

    @(link_name = "llama_model_save_to_file")
    model_save_to_file :: proc(model_p: ^model, path_model: cstring) ---

    @(link_name = "llama_model_free")
    model_free :: proc(model_p: ^model) ---

    @(link_name = "llama_init_from_model")
    init_from_model :: proc(model_p: ^model, params: context_params) -> ^context_ ---

    @(link_name = "llama_free")
    free :: proc(ctx: ^context_) ---

    @(link_name = "llama_time_us")
    time_us :: proc() -> i64 ---

    @(link_name = "llama_max_devices")
    max_devices :: proc() -> uint ---

    @(link_name = "llama_max_parallel_sequences")
    max_parallel_sequences :: proc() -> uint ---

    @(link_name = "llama_max_tensor_buft_overrides")
    max_tensor_buft_overrides :: proc() -> uint ---

    @(link_name = "llama_supports_mmap")
    supports_mmap :: proc() -> b8 ---

    @(link_name = "llama_supports_mlock")
    supports_mlock :: proc() -> b8 ---

    @(link_name = "llama_supports_gpu_offload")
    supports_gpu_offload :: proc() -> b8 ---

    @(link_name = "llama_supports_rpc")
    supports_rpc :: proc() -> b8 ---

    @(link_name = "llama_n_ctx")
    n_ctx :: proc(ctx: ^context_) -> u32 ---

    @(link_name = "llama_n_ctx_seq")
    n_ctx_seq :: proc(ctx: ^context_) -> u32 ---

    @(link_name = "llama_n_batch")
    n_batch :: proc(ctx: ^context_) -> u32 ---

    @(link_name = "llama_n_ubatch")
    n_ubatch :: proc(ctx: ^context_) -> u32 ---

    @(link_name = "llama_n_seq_max")
    n_seq_max :: proc(ctx: ^context_) -> u32 ---

    @(link_name = "llama_n_rs_seq")
    n_rs_seq :: proc(ctx: ^context_) -> u32 ---

    @(link_name = "llama_get_model")
    get_model :: proc(ctx: ^context_) -> ^model ---

    @(link_name = "llama_get_memory")
    get_memory :: proc(ctx: ^context_) -> memory_t ---

    @(link_name = "llama_pooling_type")
    pooling_type_f :: proc(ctx: ^context_) -> pooling_type ---

    @(link_name = "llama_model_get_vocab")
    model_get_vocab :: proc(model_p: ^model) -> ^vocab ---

    @(link_name = "llama_model_rope_type")
    model_rope_type :: proc(model_p: ^model) -> rope_type ---

    @(link_name = "llama_model_n_ctx_train")
    model_n_ctx_train :: proc(model_p: ^model) -> i32 ---

    @(link_name = "llama_model_n_embd")
    model_n_embd :: proc(model_p: ^model) -> i32 ---

    @(link_name = "llama_model_n_embd_inp")
    model_n_embd_inp :: proc(model_p: ^model) -> i32 ---

    @(link_name = "llama_model_n_embd_out")
    model_n_embd_out :: proc(model_p: ^model) -> i32 ---

    @(link_name = "llama_model_n_layer")
    model_n_layer :: proc(model_p: ^model) -> i32 ---

    @(link_name = "llama_model_n_layer_nextn")
    model_n_layer_nextn :: proc(model_p: ^model) -> i32 ---

    @(link_name = "llama_model_n_head")
    model_n_head :: proc(model_p: ^model) -> i32 ---

    @(link_name = "llama_model_n_head_kv")
    model_n_head_kv :: proc(model_p: ^model) -> i32 ---

    @(link_name = "llama_model_n_swa")
    model_n_swa :: proc(model_p: ^model) -> i32 ---

    @(link_name = "llama_model_rope_freq_scale_train")
    model_rope_freq_scale_train :: proc(model_p: ^model) -> f32 ---

    @(link_name = "llama_model_n_cls_out")
    model_n_cls_out :: proc(model_p: ^model) -> u32 ---

    @(link_name = "llama_model_cls_label")
    model_cls_label :: proc(model_p: ^model, i: u32) -> cstring ---

    @(link_name = "llama_vocab_type")
    vocab_type_f :: proc(vocab_p: ^vocab) -> vocab_type ---

    @(link_name = "llama_vocab_n_tokens")
    vocab_n_tokens :: proc(vocab_p: ^vocab) -> i32 ---

    @(link_name = "llama_model_meta_val_str")
    model_meta_val_str :: proc(model_p: ^model, key: cstring, buf: cstring, buf_size: uint) -> i32 ---

    @(link_name = "llama_model_meta_count")
    model_meta_count :: proc(model_p: ^model) -> i32 ---

    @(link_name = "llama_model_meta_key_str")
    model_meta_key_str :: proc(key: model_meta_key) -> cstring ---

    @(link_name = "llama_model_meta_key_by_index")
    model_meta_key_by_index :: proc(model_p: ^model, i: i32, buf: cstring, buf_size: uint) -> i32 ---

    @(link_name = "llama_model_meta_val_str_by_index")
    model_meta_val_str_by_index :: proc(model_p: ^model, i: i32, buf: cstring, buf_size: uint) -> i32 ---

    @(link_name = "llama_model_desc")
    model_desc :: proc(model_p: ^model, buf: cstring, buf_size: uint) -> i32 ---

    @(link_name = "llama_model_ftype")
    model_ftype :: proc(model_p: ^model) -> ftype ---

    @(link_name = "llama_model_size")
    model_size :: proc(model_p: ^model) -> u64 ---

    @(link_name = "llama_model_chat_template")
    model_chat_template :: proc(model_p: ^model, name: cstring) -> cstring ---

    @(link_name = "llama_model_n_params")
    model_n_params :: proc(model_p: ^model) -> u64 ---

    @(link_name = "llama_model_has_encoder")
    model_has_encoder :: proc(model_p: ^model) -> b8 ---

    @(link_name = "llama_model_has_decoder")
    model_has_decoder :: proc(model_p: ^model) -> b8 ---

    @(link_name = "llama_model_decoder_start_token")
    model_decoder_start_token :: proc(model_p: ^model) -> token ---

    @(link_name = "llama_model_is_recurrent")
    model_is_recurrent :: proc(model_p: ^model) -> b8 ---

    @(link_name = "llama_model_is_hybrid")
    model_is_hybrid :: proc(model_p: ^model) -> b8 ---

    @(link_name = "llama_model_is_diffusion")
    model_is_diffusion :: proc(model_p: ^model) -> b8 ---

    @(link_name = "llama_model_quantize")
    model_quantize :: proc(fname_inp: cstring, fname_out: cstring, params: [^]model_quantize_params) -> u32 ---

    @(link_name = "llama_model_dflash_selector_top_k")
    model_dflash_selector_top_k :: proc(model_p: ^model) -> i32 ---

    @(link_name = "llama_model_target_layer_ids")
    model_target_layer_ids :: proc(model_p: ^model) -> ^i32 ---

    @(link_name = "llama_model_target_layer_ids_n")
    model_target_layer_ids_n :: proc(model_p: ^model) -> u32 ---

    @(link_name = "llama_adapter_lora_init")
    adapter_lora_init :: proc(model_p: ^model, path_lora: cstring) -> ^adapter_lora ---

    @(link_name = "llama_adapter_lora_init_from_file_ptr")
    adapter_lora_init_from_file_ptr :: proc(model_p: ^model, file: ^i32) -> ^adapter_lora ---

    @(link_name = "llama_adapter_meta_val_str")
    adapter_meta_val_str :: proc(adapter: ^adapter_lora, key: cstring, buf: cstring, buf_size: uint) -> i32 ---

    @(link_name = "llama_adapter_meta_count")
    adapter_meta_count :: proc(adapter: ^adapter_lora) -> i32 ---

    @(link_name = "llama_adapter_meta_key_by_index")
    adapter_meta_key_by_index :: proc(adapter: ^adapter_lora, i: i32, buf: cstring, buf_size: uint) -> i32 ---

    @(link_name = "llama_adapter_meta_val_str_by_index")
    adapter_meta_val_str_by_index :: proc(adapter: ^adapter_lora, i: i32, buf: cstring, buf_size: uint) -> i32 ---

    @(link_name = "llama_adapter_lora_free")
    adapter_lora_free :: proc(adapter: ^adapter_lora) ---

    @(link_name = "llama_adapter_get_alora_n_invocation_tokens")
    adapter_get_alora_n_invocation_tokens :: proc(adapter: ^adapter_lora) -> u64 ---

    @(link_name = "llama_adapter_get_alora_invocation_tokens")
    adapter_get_alora_invocation_tokens :: proc(adapter: ^adapter_lora) -> ^token ---

    @(link_name = "llama_set_adapters_lora")
    set_adapters_lora :: proc(ctx: ^context_, adapters: [^]^adapter_lora, n_adapters: uint, scales: [^]f32) -> i32 ---

    @(link_name = "llama_set_adapter_cvec")
    set_adapter_cvec :: proc(ctx: ^context_, data: ^f32, len: uint, n_embd: i32, il_start: i32, il_end: i32) -> i32 ---

    @(link_name = "llama_memory_clear")
    memory_clear :: proc(mem: memory_t, data: b8) ---

    @(link_name = "llama_memory_seq_rm")
    memory_seq_rm :: proc(mem: memory_t, seq_id_p: seq_id, p0: pos, p1: pos) -> b8 ---

    @(link_name = "llama_memory_seq_cp")
    memory_seq_cp :: proc(mem: memory_t, seq_id_src: seq_id, seq_id_dst: seq_id, p0: pos, p1: pos) ---

    @(link_name = "llama_memory_seq_keep")
    memory_seq_keep :: proc(mem: memory_t, seq_id_p: seq_id) ---

    @(link_name = "llama_memory_seq_add")
    memory_seq_add :: proc(mem: memory_t, seq_id_p: seq_id, p0: pos, p1: pos, delta: pos) ---

    @(link_name = "llama_memory_seq_div")
    memory_seq_div :: proc(mem: memory_t, seq_id_p: seq_id, p0: pos, p1: pos, d: i32) ---

    @(link_name = "llama_memory_seq_pos_min")
    memory_seq_pos_min :: proc(mem: memory_t, seq_id_p: seq_id) -> pos ---

    @(link_name = "llama_memory_seq_pos_max")
    memory_seq_pos_max :: proc(mem: memory_t, seq_id_p: seq_id) -> pos ---

    @(link_name = "llama_memory_can_shift")
    memory_can_shift :: proc(mem: memory_t) -> b8 ---

    @(link_name = "llama_state_get_size")
    state_get_size :: proc(ctx: ^context_) -> uint ---

    @(link_name = "llama_state_get_data")
    state_get_data :: proc(ctx: ^context_, dst: ^u8, size: uint) -> uint ---

    @(link_name = "llama_state_set_data")
    state_set_data :: proc(ctx: ^context_, src: ^u8, size: uint) -> uint ---

    @(link_name = "llama_state_load_file")
    state_load_file :: proc(ctx: ^context_, path_session: cstring, tokens_out: ^token, n_token_capacity: uint, n_token_count_out: ^uint) -> b8 ---

    @(link_name = "llama_state_save_file")
    state_save_file :: proc(ctx: ^context_, path_session: cstring, tokens: [^]token, n_token_count: uint) -> b8 ---

    @(link_name = "llama_state_seq_get_size")
    state_seq_get_size :: proc(ctx: ^context_, seq_id_p: seq_id) -> uint ---

    @(link_name = "llama_state_seq_get_data")
    state_seq_get_data :: proc(ctx: ^context_, dst: ^u8, size: uint, seq_id_p: seq_id) -> uint ---

    @(link_name = "llama_state_seq_set_data")
    state_seq_set_data :: proc(ctx: ^context_, src: ^u8, size: uint, dest_seq_id: seq_id) -> uint ---

    @(link_name = "llama_state_seq_save_file")
    state_seq_save_file :: proc(ctx: ^context_, filepath: cstring, seq_id_p: seq_id, tokens: [^]token, n_token_count: uint) -> uint ---

    @(link_name = "llama_state_seq_load_file")
    state_seq_load_file :: proc(ctx: ^context_, filepath: cstring, dest_seq_id: seq_id, tokens_out: ^token, n_token_capacity: uint, n_token_count_out: ^uint) -> uint ---

    @(link_name = "llama_state_seq_get_size_ext")
    state_seq_get_size_ext :: proc(ctx: ^context_, seq_id_p: seq_id, flags: state_seq_flags) -> uint ---

    @(link_name = "llama_state_seq_get_data_ext")
    state_seq_get_data_ext :: proc(ctx: ^context_, dst: ^u8, size: uint, seq_id_p: seq_id, flags: state_seq_flags) -> uint ---

    @(link_name = "llama_state_seq_set_data_ext")
    state_seq_set_data_ext :: proc(ctx: ^context_, src: ^u8, size: uint, dest_seq_id: seq_id, flags: state_seq_flags) -> uint ---

    @(link_name = "llama_batch_get_one")
    batch_get_one :: proc(tokens: [^]token, n_tokens: i32) -> batch ---

    @(link_name = "llama_batch_init")
    batch_init :: proc(n_tokens: i32, embd_p: i32, n_seq_max: i32) -> batch ---

    @(link_name = "llama_batch_free")
    batch_free :: proc(batch_p: batch) ---

    @(link_name = "llama_encode")
    encode :: proc(ctx: ^context_, batch_p: batch) -> i32 ---

    @(link_name = "llama_decode")
    decode :: proc(ctx: ^context_, batch_p: batch) -> i32 ---

    @(link_name = "llama_batch_ext_init")
    batch_ext_init :: proc(ctx: ^context_) -> ^batch_ext ---

    @(link_name = "llama_batch_ext_free")
    batch_ext_free :: proc(batch_p: ^batch_ext) ---

    @(link_name = "llama_batch_ext_clear")
    batch_ext_clear :: proc(batch_p: ^batch_ext) ---

    @(link_name = "llama_batch_ext_add")
    batch_ext_add :: proc(batch_p: ^batch_ext, seq_id_p: seq_id) -> i32 ---

    @(link_name = "llama_batch_ext_add_token")
    batch_ext_add_token :: proc(batch_p: ^batch_ext, seq_id_p: seq_id, id: token) -> i32 ---

    @(link_name = "llama_batch_ext_add_embd")
    batch_ext_add_embd :: proc(batch_p: ^batch_ext, seq_id_p: seq_id, embd_p: embd) -> i32 ---

    @(link_name = "llama_batch_ext_add_seq")
    batch_ext_add_seq :: proc(batch_p: ^batch_ext, idx: i32, seq_id_p: seq_id) -> b8 ---

    @(link_name = "llama_batch_ext_set_embd_token")
    batch_ext_set_embd_token :: proc(batch_p: ^batch_ext, idx: i32, embd_p: embd) -> b8 ---

    @(link_name = "llama_batch_ext_set_embd_state")
    batch_ext_set_embd_state :: proc(batch_p: ^batch_ext, idx: i32, embd_p: embd) -> b8 ---

    @(link_name = "llama_batch_ext_add_embd_row")
    batch_ext_add_embd_row :: proc(batch_p: ^batch_ext, seq_id_p: seq_id, row: i32) -> i32 ---

    @(link_name = "llama_batch_ext_set_embd_state_row")
    batch_ext_set_embd_state_row :: proc(batch_p: ^batch_ext, idx: i32, row: i32) -> b8 ---

    @(link_name = "llama_batch_ext_set_output_embd")
    batch_ext_set_output_embd :: proc(batch_p: ^batch_ext, idx: i32, value: b8) -> b8 ---

    @(link_name = "llama_batch_ext_set_output_logits")
    batch_ext_set_output_logits :: proc(batch_p: ^batch_ext, idx: i32, value: b8) -> b8 ---

    @(link_name = "llama_batch_ext_set_pos")
    batch_ext_set_pos :: proc(batch_p: ^batch_ext, idx: i32, pos_p: ^pos) -> b8 ---

    @(link_name = "llama_process")
    process :: proc(ctx: ^context_, type: process_type, batch_p: ^batch_ext) -> i32 ---

    @(link_name = "llama_set_n_threads")
    set_n_threads :: proc(ctx: ^context_, n_threads: i32, n_threads_batch: i32) ---

    @(link_name = "llama_n_threads")
    n_threads :: proc(ctx: ^context_) -> i32 ---

    @(link_name = "llama_n_threads_batch")
    n_threads_batch :: proc(ctx: ^context_) -> i32 ---

    @(link_name = "llama_set_embeddings")
    set_embeddings :: proc(ctx: ^context_, embeddings: b8) ---

    @(link_name = "llama_set_causal_attn")
    set_causal_attn :: proc(ctx: ^context_, causal_attn: b8) ---

    @(link_name = "llama_get_causal_attn")
    get_causal_attn :: proc(ctx: ^context_) -> b8 ---

    @(link_name = "llama_set_abort_callback")
    set_abort_callback :: proc(ctx: ^context_, abort_callback: ggml_abort_callback, abort_callback_data: rawptr) ---

    @(link_name = "llama_synchronize")
    synchronize :: proc(ctx: ^context_) ---

    @(link_name = "llama_get_logits")
    get_logits :: proc(ctx: ^context_) -> ^f32 ---

    @(link_name = "llama_get_logits_ith")
    get_logits_ith :: proc(ctx: ^context_, i: i32) -> ^f32 ---

    @(link_name = "llama_get_embeddings")
    get_embeddings :: proc(ctx: ^context_) -> ^f32 ---

    @(link_name = "llama_get_embeddings_ith")
    get_embeddings_ith :: proc(ctx: ^context_, i: i32) -> ^f32 ---

    @(link_name = "llama_get_embeddings_seq")
    get_embeddings_seq :: proc(ctx: ^context_, seq_id_p: seq_id) -> ^f32 ---

    @(link_name = "llama_set_embeddings_nextn")
    set_embeddings_nextn :: proc(ctx: ^context_, value: b8, masked: b8) ---

    @(link_name = "llama_set_nextn_layer_offset")
    set_nextn_layer_offset :: proc(ctx: ^context_, offset: i32) ---

    @(link_name = "llama_get_embeddings_nextn")
    get_embeddings_nextn :: proc(ctx: ^context_) -> ^f32 ---

    @(link_name = "llama_get_embeddings_nextn_ith")
    get_embeddings_nextn_ith :: proc(ctx: ^context_, i: i32) -> ^f32 ---

    @(link_name = "llama_set_embeddings_layer_inp")
    set_embeddings_layer_inp :: proc(ctx: ^context_, lid: u32, value: b8) ---

    @(link_name = "llama_get_embeddings_layer_inp")
    get_embeddings_layer_inp :: proc(ctx: ^context_, lid: u32) -> ^f32 ---

    @(link_name = "llama_set_embeddings_layer_inp_dev")
    set_embeddings_layer_inp_dev :: proc(ctx: ^context_, value: b8) ---

    @(link_name = "llama_supports_embd_row")
    supports_embd_row :: proc(ctx: ^context_) -> b8 ---

    @(link_name = "llama_set_embeddings_nextn_dev")
    set_embeddings_nextn_dev :: proc(ctx: ^context_, value: b8) -> b8 ---

    @(link_name = "llama_get_embeddings_nextn_rows")
    get_embeddings_nextn_rows :: proc(ctx: ^context_, row0: i64, n_rows: i64, out: ^f32) -> b8 ---

    @(link_name = "llama_set_embeddings_nextn_rows")
    set_embeddings_nextn_rows :: proc(ctx: ^context_, row0: i64, n_rows: i64, data: ^f32) -> b8 ---

    @(link_name = "llama_set_ctx_state_src")
    set_ctx_state_src :: proc(ctx: ^context_, ctx_src: ^context_) -> b8 ---

    @(link_name = "llama_get_ctx_other")
    get_ctx_other :: proc(ctx: ^context_) -> ^context_ ---

    @(link_name = "llama_get_sampled_token_ith")
    get_sampled_token_ith :: proc(ctx: ^context_, i: i32) -> token ---

    @(link_name = "llama_get_sampled_probs_ith")
    get_sampled_probs_ith :: proc(ctx: ^context_, i: i32) -> ^f32 ---

    @(link_name = "llama_get_sampled_probs_count_ith")
    get_sampled_probs_count_ith :: proc(ctx: ^context_, i: i32) -> u32 ---

    @(link_name = "llama_get_sampled_logits_ith")
    get_sampled_logits_ith :: proc(ctx: ^context_, i: i32) -> ^f32 ---

    @(link_name = "llama_get_sampled_logits_count_ith")
    get_sampled_logits_count_ith :: proc(ctx: ^context_, i: i32) -> u32 ---

    @(link_name = "llama_get_sampled_candidates_ith")
    get_sampled_candidates_ith :: proc(ctx: ^context_, i: i32) -> ^token ---

    @(link_name = "llama_get_sampled_candidates_count_ith")
    get_sampled_candidates_count_ith :: proc(ctx: ^context_, i: i32) -> u32 ---

    @(link_name = "llama_vocab_get_text")
    vocab_get_text :: proc(vocab_p: ^vocab, token_p: token) -> cstring ---

    @(link_name = "llama_vocab_get_score")
    vocab_get_score :: proc(vocab_p: ^vocab, token_p: token) -> f32 ---

    @(link_name = "llama_vocab_get_attr")
    vocab_get_attr :: proc(vocab_p: ^vocab, token_p: token) -> token_attr ---

    @(link_name = "llama_vocab_is_eog")
    vocab_is_eog :: proc(vocab_p: ^vocab, token_p: token) -> b8 ---

    @(link_name = "llama_vocab_is_control")
    vocab_is_control :: proc(vocab_p: ^vocab, token_p: token) -> b8 ---

    @(link_name = "llama_vocab_bos")
    vocab_bos :: proc(vocab_p: ^vocab) -> token ---

    @(link_name = "llama_vocab_eos")
    vocab_eos :: proc(vocab_p: ^vocab) -> token ---

    @(link_name = "llama_vocab_eot")
    vocab_eot :: proc(vocab_p: ^vocab) -> token ---

    @(link_name = "llama_vocab_sep")
    vocab_sep :: proc(vocab_p: ^vocab) -> token ---

    @(link_name = "llama_vocab_nl")
    vocab_nl :: proc(vocab_p: ^vocab) -> token ---

    @(link_name = "llama_vocab_pad")
    vocab_pad :: proc(vocab_p: ^vocab) -> token ---

    @(link_name = "llama_vocab_mask")
    vocab_mask :: proc(vocab_p: ^vocab) -> token ---

    @(link_name = "llama_vocab_get_add_bos")
    vocab_get_add_bos :: proc(vocab_p: ^vocab) -> b8 ---

    @(link_name = "llama_vocab_get_add_eos")
    vocab_get_add_eos :: proc(vocab_p: ^vocab) -> b8 ---

    @(link_name = "llama_vocab_get_add_sep")
    vocab_get_add_sep :: proc(vocab_p: ^vocab) -> b8 ---

    @(link_name = "llama_vocab_get_suppress_tokens")
    vocab_get_suppress_tokens :: proc(vocab_p: ^vocab, n_suppress_tokens: [^]i32) -> ^token ---

    @(link_name = "llama_vocab_fim_pre")
    vocab_fim_pre :: proc(vocab_p: ^vocab) -> token ---

    @(link_name = "llama_vocab_fim_suf")
    vocab_fim_suf :: proc(vocab_p: ^vocab) -> token ---

    @(link_name = "llama_vocab_fim_mid")
    vocab_fim_mid :: proc(vocab_p: ^vocab) -> token ---

    @(link_name = "llama_vocab_fim_pad")
    vocab_fim_pad :: proc(vocab_p: ^vocab) -> token ---

    @(link_name = "llama_vocab_fim_rep")
    vocab_fim_rep :: proc(vocab_p: ^vocab) -> token ---

    @(link_name = "llama_vocab_fim_sep")
    vocab_fim_sep :: proc(vocab_p: ^vocab) -> token ---

    @(link_name = "llama_tokenize")
    tokenize :: proc(vocab_p: ^vocab, text: cstring, text_len: i32, tokens: [^]token, n_tokens_max: i32, add_special: b8, parse_special: b8) -> i32 ---

    @(link_name = "llama_token_to_piece")
    token_to_piece :: proc(vocab_p: ^vocab, token_p: token, buf: cstring, length: i32, lstrip: i32, special: b8) -> i32 ---

    @(link_name = "llama_detokenize")
    detokenize :: proc(vocab_p: ^vocab, tokens: [^]token, n_tokens: i32, text: cstring, text_len_max: i32, remove_special: b8, unparse_special: b8) -> i32 ---

    @(link_name = "llama_chat_apply_template")
    chat_apply_template :: proc(tmpl: cstring, chat: ^chat_message, n_msg: uint, add_ass: b8, buf: cstring, length: i32) -> i32 ---

    @(link_name = "llama_chat_builtin_templates")
    chat_builtin_templates :: proc(output: ^cstring, len: uint) -> i32 ---

    @(link_name = "llama_set_sampler")
    set_sampler :: proc(ctx: ^context_, seq_id_p: seq_id, smpl: ^sampler) -> b8 ---

    @(link_name = "llama_sampler_init")
    sampler_init :: proc(iface: ^sampler_i, ctx: sampler_context_t) -> ^sampler ---

    @(link_name = "llama_sampler_name")
    sampler_name :: proc(smpl: ^sampler) -> cstring ---

    @(link_name = "llama_sampler_accept")
    sampler_accept :: proc(smpl: ^sampler, token_p: token) ---

    @(link_name = "llama_sampler_apply")
    sampler_apply :: proc(smpl: ^sampler, cur_p: ^token_data_array) ---

    @(link_name = "llama_sampler_reset")
    sampler_reset :: proc(smpl: ^sampler) ---

    @(link_name = "llama_sampler_clone")
    sampler_clone :: proc(smpl: ^sampler) -> ^sampler ---

    @(link_name = "llama_sampler_copy")
    sampler_copy :: proc(src: ^sampler, dst: ^sampler) ---

    @(link_name = "llama_sampler_free")
    sampler_free :: proc(smpl: ^sampler) ---

    @(link_name = "llama_sampler_chain_init")
    sampler_chain_init :: proc(params: sampler_chain_params) -> ^sampler ---

    @(link_name = "llama_sampler_chain_add")
    sampler_chain_add :: proc(chain: ^sampler, smpl: ^sampler) ---

    @(link_name = "llama_sampler_chain_get")
    sampler_chain_get :: proc(chain: ^sampler, i: i32) -> ^sampler ---

    @(link_name = "llama_sampler_chain_n")
    sampler_chain_n :: proc(chain: ^sampler) -> i32 ---

    @(link_name = "llama_sampler_chain_remove")
    sampler_chain_remove :: proc(chain: ^sampler, i: i32) -> ^sampler ---

    @(link_name = "llama_sampler_init_greedy")
    sampler_init_greedy :: proc() -> ^sampler ---

    @(link_name = "llama_sampler_init_dist")
    sampler_init_dist :: proc(seed: u32) -> ^sampler ---

    @(link_name = "llama_sampler_init_top_k")
    sampler_init_top_k :: proc(k: i32) -> ^sampler ---

    @(link_name = "llama_sampler_init_top_p")
    sampler_init_top_p :: proc(p: f32, min_keep: uint) -> ^sampler ---

    @(link_name = "llama_sampler_init_min_p")
    sampler_init_min_p :: proc(p: f32, min_keep: uint) -> ^sampler ---

    @(link_name = "llama_sampler_init_typical")
    sampler_init_typical :: proc(p: f32, min_keep: uint) -> ^sampler ---

    @(link_name = "llama_sampler_init_temp")
    sampler_init_temp :: proc(t: f32) -> ^sampler ---

    @(link_name = "llama_sampler_init_temp_ext")
    sampler_init_temp_ext :: proc(t: f32, delta: f32, exponent: f32) -> ^sampler ---

    @(link_name = "llama_sampler_init_xtc")
    sampler_init_xtc :: proc(p: f32, t: f32, min_keep: uint, seed: u32) -> ^sampler ---

    @(link_name = "llama_sampler_init_top_n_sigma")
    sampler_init_top_n_sigma :: proc(n: f32) -> ^sampler ---

    @(link_name = "llama_sampler_init_mirostat")
    sampler_init_mirostat :: proc(n_vocab: i32, seed: u32, tau: f32, eta: f32, m: i32) -> ^sampler ---

    @(link_name = "llama_sampler_init_mirostat_v2")
    sampler_init_mirostat_v2 :: proc(seed: u32, tau: f32, eta: f32) -> ^sampler ---

    @(link_name = "llama_sampler_init_grammar")
    sampler_init_grammar :: proc(vocab_p: ^vocab, grammar_str: cstring, grammar_root: cstring) -> ^sampler ---

    @(link_name = "llama_sampler_init_grammar_lazy_patterns")
    sampler_init_grammar_lazy_patterns :: proc(vocab_p: ^vocab, grammar_str: cstring, grammar_root: cstring, trigger_patterns: [^]cstring, num_trigger_patterns: uint, trigger_tokens: [^]token, num_trigger_tokens: uint) -> ^sampler ---

    @(link_name = "llama_sampler_init_penalties")
    sampler_init_penalties :: proc(n_vocab: i32, penalty_last_n: i32, penalty_repeat: f32, penalty_freq: f32, penalty_present: f32) -> ^sampler ---

    @(link_name = "llama_sampler_init_dry")
    sampler_init_dry :: proc(vocab_p: ^vocab, dry_multiplier: f32, dry_base: f32, dry_allowed_length: i32, dry_penalty_last_n: i32, seq_breakers: [^]cstring, num_breakers: uint) -> ^sampler ---

    @(link_name = "llama_sampler_init_adaptive_p")
    sampler_init_adaptive_p :: proc(target: f32, decay: f32, seed: u32) -> ^sampler ---

    @(link_name = "llama_sampler_init_logit_bias")
    sampler_init_logit_bias :: proc(n_vocab: i32, n_logit_bias: i32, logit_bias_p: ^logit_bias) -> ^sampler ---

    @(link_name = "llama_sampler_init_infill")
    sampler_init_infill :: proc(vocab_p: ^vocab) -> ^sampler ---

    @(link_name = "llama_sampler_get_seed")
    sampler_get_seed :: proc(smpl: ^sampler) -> u32 ---

    @(link_name = "llama_sampler_sample")
    sampler_sample :: proc(smpl: ^sampler, ctx: ^context_, idx: i32) -> token ---

    @(link_name = "llama_split_path")
    split_path :: proc(split_path: cstring, maxlen: uint, path_prefix: cstring, split_no: i32, split_count: i32) -> i32 ---

    @(link_name = "llama_split_prefix")
    split_prefix :: proc(split_prefix: cstring, maxlen: uint, split_path: cstring, split_no: i32, split_count: i32) -> i32 ---

    @(link_name = "llama_print_system_info")
    print_system_info :: proc() -> cstring ---

    @(link_name = "llama_log_get")
    log_get :: proc(log_callback: ^ggml_log_callback, user_data: ^rawptr) ---

    @(link_name = "llama_log_set")
    log_set :: proc(log_callback: ggml_log_callback, user_data: rawptr) ---

    @(link_name = "llama_perf_context")
    perf_context :: proc(ctx: ^context_) -> perf_context_data ---

    @(link_name = "llama_perf_context_print")
    perf_context_print :: proc(ctx: ^context_) ---

    @(link_name = "llama_perf_context_reset")
    perf_context_reset :: proc(ctx: ^context_) ---

    @(link_name = "llama_perf_sampler")
    perf_sampler :: proc(chain: ^sampler) -> perf_sampler_data ---

    @(link_name = "llama_perf_sampler_print")
    perf_sampler_print :: proc(chain: ^sampler) ---

    @(link_name = "llama_perf_sampler_reset")
    perf_sampler_reset :: proc(chain: ^sampler) ---

    @(link_name = "llama_opt_param_filter_all")
    opt_param_filter_all :: proc(tensor: ^ggml_tensor, userdata: rawptr) -> b8 ---

    @(link_name = "llama_opt_init")
    opt_init :: proc(lctx: ^context_, model_p: ^model, lopt_params: opt_params) ---

    @(link_name = "llama_opt_epoch")
    opt_epoch :: proc(lctx: ^context_, dataset: ggml_opt_dataset_t, result_train: ggml_opt_result_t, result_eval: ggml_opt_result_t, idata_split: i64, callback_train: ggml_opt_epoch_callback, callback_eval: ggml_opt_epoch_callback) ---

    @(link_name = "mtmd_default_marker")
    mtmd_default_marker :: proc() -> cstring ---

    @(link_name = "mtmd_context_params_default")
    mtmd_context_params_default :: proc() -> mtmd_context_params ---

    @(link_name = "mtmd_init_from_file")
    mtmd_init_from_file :: proc(mmproj_fname: cstring, text_model: ^model, ctx_params: mtmd_context_params) -> ^mtmd_context ---

    @(link_name = "mtmd_free")
    mtmd_free :: proc(ctx: ^mtmd_context) ---

    @(link_name = "mtmd_decode_use_non_causal")
    mtmd_decode_use_non_causal :: proc(ctx: ^mtmd_context, chunk: ^mtmd_input_chunk) -> b8 ---

    @(link_name = "mtmd_decode_use_mrope")
    mtmd_decode_use_mrope :: proc(ctx: ^mtmd_context) -> b8 ---

    @(link_name = "mtmd_support_vision")
    mtmd_support_vision :: proc(ctx: ^mtmd_context) -> b8 ---

    @(link_name = "mtmd_support_audio")
    mtmd_support_audio :: proc(ctx: ^mtmd_context) -> b8 ---

    @(link_name = "mtmd_get_audio_sample_rate")
    mtmd_get_audio_sample_rate :: proc(ctx: ^mtmd_context) -> i32 ---

    @(link_name = "mtmd_get_video_config")
    mtmd_get_video_config :: proc(ctx: ^mtmd_context, src_width: i32, src_height: i32, src_n_frames: i32, src_fps: f32) -> mtmd_video_config ---

    @(link_name = "mtmd_get_marker")
    mtmd_get_marker :: proc(ctx: ^mtmd_context) -> cstring ---

    @(link_name = "mtmd_bitmap_init")
    mtmd_bitmap_init :: proc(nx: u32, ny: u32, data: ^u8) -> ^mtmd_bitmap ---

    @(link_name = "mtmd_bitmap_init_from_audio")
    mtmd_bitmap_init_from_audio :: proc(n_samples: uint, data: ^f32) -> ^mtmd_bitmap ---

    @(link_name = "mtmd_bitmap_get_nx")
    mtmd_bitmap_get_nx :: proc(bitmap: ^mtmd_bitmap) -> u32 ---

    @(link_name = "mtmd_bitmap_get_ny")
    mtmd_bitmap_get_ny :: proc(bitmap: ^mtmd_bitmap) -> u32 ---

    @(link_name = "mtmd_bitmap_get_data")
    mtmd_bitmap_get_data :: proc(bitmap: ^mtmd_bitmap) -> ^u8 ---

    @(link_name = "mtmd_bitmap_get_n_bytes")
    mtmd_bitmap_get_n_bytes :: proc(bitmap: ^mtmd_bitmap) -> uint ---

    @(link_name = "mtmd_bitmap_is_audio")
    mtmd_bitmap_is_audio :: proc(bitmap: ^mtmd_bitmap) -> b8 ---

    @(link_name = "mtmd_bitmap_is_voice")
    mtmd_bitmap_is_voice :: proc(bitmap: ^mtmd_bitmap) -> b8 ---

    @(link_name = "mtmd_bitmap_free")
    mtmd_bitmap_free :: proc(bitmap: ^mtmd_bitmap) ---

    @(link_name = "mtmd_bitmap_get_id")
    mtmd_bitmap_get_id :: proc(bitmap: ^mtmd_bitmap) -> cstring ---

    @(link_name = "mtmd_bitmap_set_id")
    mtmd_bitmap_set_id :: proc(bitmap: ^mtmd_bitmap, id: cstring) ---

    @(link_name = "mtmd_bitmap_set_mergeable")
    mtmd_bitmap_set_mergeable :: proc(bitmap: ^mtmd_bitmap, mergeable: b8) ---

    @(link_name = "mtmd_bitmap_set_is_video")
    mtmd_bitmap_set_is_video :: proc(bitmap: ^mtmd_bitmap, is_video: b8) ---

    @(link_name = "mtmd_bitmap_init_lazy")
    mtmd_bitmap_init_lazy :: proc(ctx: ^mtmd_context, id: cstring, user_data: rawptr, callback: mtmd_bitmap_lazy_callback) -> ^mtmd_bitmap ---

    @(link_name = "mtmd_input_chunks_init")
    mtmd_input_chunks_init :: proc() -> ^mtmd_input_chunks ---

    @(link_name = "mtmd_input_chunks_size")
    mtmd_input_chunks_size :: proc(chunks: [^]mtmd_input_chunks) -> uint ---

    @(link_name = "mtmd_input_chunks_get")
    mtmd_input_chunks_get :: proc(chunks: [^]mtmd_input_chunks, idx: uint) -> ^mtmd_input_chunk ---

    @(link_name = "mtmd_input_chunks_free")
    mtmd_input_chunks_free :: proc(chunks: [^]mtmd_input_chunks) ---

    @(link_name = "mtmd_input_chunk_get_type")
    mtmd_input_chunk_get_type :: proc(chunk: ^mtmd_input_chunk) -> mtmd_input_chunk_type ---

    @(link_name = "mtmd_input_chunk_get_tokens_text")
    mtmd_input_chunk_get_tokens_text :: proc(chunk: ^mtmd_input_chunk, n_tokens_output: ^uint) -> ^token ---

    @(link_name = "mtmd_input_chunk_get_tokens_image")
    mtmd_input_chunk_get_tokens_image :: proc(chunk: ^mtmd_input_chunk) -> ^mtmd_image_tokens ---

    @(link_name = "mtmd_input_chunk_get_n_tokens")
    mtmd_input_chunk_get_n_tokens :: proc(chunk: ^mtmd_input_chunk) -> uint ---

    @(link_name = "mtmd_input_chunk_get_id")
    mtmd_input_chunk_get_id :: proc(chunk: ^mtmd_input_chunk) -> cstring ---

    @(link_name = "mtmd_input_chunk_get_n_pos")
    mtmd_input_chunk_get_n_pos :: proc(chunk: ^mtmd_input_chunk) -> pos ---

    @(link_name = "mtmd_input_chunk_copy")
    mtmd_input_chunk_copy :: proc(chunk: ^mtmd_input_chunk) -> ^mtmd_input_chunk ---

    @(link_name = "mtmd_input_chunk_free")
    mtmd_input_chunk_free :: proc(chunk: ^mtmd_input_chunk) ---

    @(link_name = "mtmd_input_chunk_get_placeholder")
    mtmd_input_chunk_get_placeholder :: proc(chunk: ^mtmd_input_chunk) -> ^mtmd_input_chunk ---

    @(link_name = "mtmd_input_chunk_save")
    mtmd_input_chunk_save :: proc(chunk: ^mtmd_input_chunk, out_buf: cstring, out_len: uint, expected_out_len: ^uint) -> i32 ---

    @(link_name = "mtmd_input_chunk_load")
    mtmd_input_chunk_load :: proc(buf: cstring, len: uint) -> ^mtmd_input_chunk ---

    @(link_name = "mtmd_image_tokens_get_n_tokens")
    mtmd_image_tokens_get_n_tokens :: proc(image_tokens: [^]mtmd_image_tokens) -> uint ---

    @(link_name = "mtmd_image_tokens_get_id")
    mtmd_image_tokens_get_id :: proc(image_tokens: [^]mtmd_image_tokens) -> cstring ---

    @(link_name = "mtmd_image_tokens_get_n_pos")
    mtmd_image_tokens_get_n_pos :: proc(image_tokens: [^]mtmd_image_tokens) -> pos ---

    @(link_name = "mtmd_image_tokens_get_nx")
    mtmd_image_tokens_get_nx :: proc(image_tokens: [^]mtmd_image_tokens) -> uint ---

    @(link_name = "mtmd_image_tokens_get_ny")
    mtmd_image_tokens_get_ny :: proc(image_tokens: [^]mtmd_image_tokens) -> uint ---

    @(link_name = "mtmd_image_tokens_get_decoder_pos")
    mtmd_image_tokens_get_decoder_pos :: proc(image_tokens: [^]mtmd_image_tokens, pos_0: pos, i: uint) -> mtmd_decoder_pos ---

    @(link_name = "mtmd_tokenize")
    mtmd_tokenize :: proc(ctx: ^mtmd_context, output: ^mtmd_input_chunks, text: ^mtmd_input_text, bitmaps: [^]^mtmd_bitmap, n_bitmaps: uint) -> i32 ---

    @(link_name = "mtmd_tokenize_from_parts")
    mtmd_tokenize_from_parts :: proc(ctx: ^mtmd_context, output: ^mtmd_input_chunks, parts: [^]^mtmd_input_part, n_parts: uint, add_special: b8) -> i32 ---

    @(link_name = "mtmd_encode")
    mtmd_encode :: proc(ctx: ^mtmd_context, image_tokens: [^]mtmd_image_tokens) -> i32 ---

    @(link_name = "mtmd_encode_chunk")
    mtmd_encode_chunk :: proc(ctx: ^mtmd_context, chunk: ^mtmd_input_chunk) -> i32 ---

    @(link_name = "mtmd_get_output_embd")
    mtmd_get_output_embd :: proc(ctx: ^mtmd_context) -> ^f32 ---

    @(link_name = "mtmd_batch_init")
    mtmd_batch_init :: proc(ctx: ^mtmd_context) -> ^mtmd_batch ---

    @(link_name = "mtmd_batch_free")
    mtmd_batch_free :: proc(batch_p: ^mtmd_batch) ---

    @(link_name = "mtmd_batch_add_chunk")
    mtmd_batch_add_chunk :: proc(batch_p: ^mtmd_batch, chunk: ^mtmd_input_chunk) -> i32 ---

    @(link_name = "mtmd_batch_encode")
    mtmd_batch_encode :: proc(batch_p: ^mtmd_batch) -> i32 ---

    @(link_name = "mtmd_batch_get_output_embd")
    mtmd_batch_get_output_embd :: proc(batch_p: ^mtmd_batch, chunk: ^mtmd_input_chunk) -> ^f32 ---

    @(link_name = "mtmd_log_set")
    mtmd_log_set :: proc(log_callback: ggml_log_callback, user_data: rawptr) ---

    @(link_name = "mtmd_get_cap_from_file")
    mtmd_get_cap_from_file :: proc(mmproj_fname: cstring) -> mtmd_caps ---

    @(link_name = "mtmd_support_audio_stream")
    mtmd_support_audio_stream :: proc(ctx: ^mtmd_context) -> b8 ---

    @(link_name = "mtmd_audio_stream_params_default")
    mtmd_audio_stream_params_default :: proc() -> mtmd_audio_stream_params ---

    @(link_name = "mtmd_audio_stream_init")
    mtmd_audio_stream_init :: proc(ctx: ^mtmd_context, params: mtmd_audio_stream_params) -> ^mtmd_audio_stream ---

    @(link_name = "mtmd_audio_stream_free")
    mtmd_audio_stream_free :: proc(stream: ^mtmd_audio_stream) ---

    @(link_name = "mtmd_audio_stream_push")
    mtmd_audio_stream_push :: proc(stream: ^mtmd_audio_stream, samples: [^]f32, n_samples: uint) -> i32 ---

    @(link_name = "mtmd_audio_stream_flush")
    mtmd_audio_stream_flush :: proc(stream: ^mtmd_audio_stream, end: b8) -> i32 ---

    @(link_name = "mtmd_audio_stream_step")
    mtmd_audio_stream_step :: proc(stream: ^mtmd_audio_stream, last_token: token) -> i32 ---

    @(link_name = "mtmd_audio_stream_get_output_embd")
    mtmd_audio_stream_get_output_embd :: proc(stream: ^mtmd_audio_stream) -> ^f32 ---

    @(link_name = "mtmd_audio_stream_is_seq_start")
    mtmd_audio_stream_is_seq_start :: proc(stream: ^mtmd_audio_stream) -> b8 ---

    @(link_name = "mtmd_audio_stream_get_n_rows")
    mtmd_audio_stream_get_n_rows :: proc(stream: ^mtmd_audio_stream) -> i64 ---

    @(link_name = "mtmd_audio_stream_get_n_rows_flushed")
    mtmd_audio_stream_get_n_rows_flushed :: proc(stream: ^mtmd_audio_stream) -> i64 ---

    @(link_name = "mtmd_gen_audio_get_info")
    mtmd_gen_audio_get_info :: proc(ctx: ^mtmd_context) -> mtmd_gen_audio_info ---

    @(link_name = "mtmd_gen_audio_read_tensor")
    mtmd_gen_audio_read_tensor :: proc(ctx: ^mtmd_context, name: cstring, out: ^f32, n_max: uint) -> uint ---

    @(link_name = "mtmd_gen_audio_voice_name")
    mtmd_gen_audio_voice_name :: proc(ctx: ^mtmd_context, idx: i32) -> cstring ---

    @(link_name = "mtmd_gen_audio_get_voice")
    mtmd_gen_audio_get_voice :: proc(ctx: ^mtmd_context, name: cstring) -> ^mtmd_bitmap ---

    @(link_name = "mtmd_gen_state_params_default")
    mtmd_gen_state_params_default :: proc() -> mtmd_gen_state_params ---

    @(link_name = "mtmd_gen_state_init")
    mtmd_gen_state_init :: proc(ctx: ^mtmd_context, params: mtmd_gen_state_params) -> ^mtmd_gen_state ---

    @(link_name = "mtmd_gen_state_free")
    mtmd_gen_state_free :: proc(state: ^mtmd_gen_state) ---

    @(link_name = "mtmd_gen_state_reset")
    mtmd_gen_state_reset :: proc(state: ^mtmd_gen_state) ---

    @(link_name = "mtmd_gen_state_set_ref")
    mtmd_gen_state_set_ref :: proc(ctx: ^mtmd_context, state: ^mtmd_gen_state) -> i32 ---

    @(link_name = "mtmd_gen_inp_default")
    mtmd_gen_inp_default :: proc(ctx: ^mtmd_context) -> mtmd_gen_inp ---

    @(link_name = "mtmd_gen_audio_process")
    mtmd_gen_audio_process :: proc(ctx: ^mtmd_context, state: ^mtmd_gen_state, inp: ^mtmd_gen_inp, out: ^mtmd_gen_out) -> i32 ---

    @(link_name = "mtmd_test_create_input_chunks")
    mtmd_test_create_input_chunks :: proc() -> ^mtmd_input_chunks ---

    @(link_name = "mtmd_helper_video_init_params_default")
    mtmd_helper_video_init_params_default :: proc() -> mtmd_helper_video_init_params ---

    @(link_name = "mtmd_helper_init_opt_default")
    mtmd_helper_init_opt_default :: proc() -> mtmd_helper_init_opt ---

    @(link_name = "mtmd_helper_log_set")
    mtmd_helper_log_set :: proc(log_callback: ggml_log_callback, user_data: rawptr) ---

    @(link_name = "mtmd_helper_bitmap_init_from_file")
    mtmd_helper_bitmap_init_from_file :: proc(ctx: ^mtmd_context, fname: cstring, placeholder: b8, opt: mtmd_helper_init_opt) -> mtmd_helper_bitmap_wrapper ---

    @(link_name = "mtmd_helper_bitmap_init_from_buf")
    mtmd_helper_bitmap_init_from_buf :: proc(ctx: ^mtmd_context, buf: ^u8, len: uint, placeholder: b8, opt: mtmd_helper_init_opt) -> mtmd_helper_bitmap_wrapper ---

    @(link_name = "mtmd_helper_resampler_init")
    mtmd_helper_resampler_init :: proc(rate_in: i32, rate_out: i32) -> ^mtmd_helper_resampler ---

    @(link_name = "mtmd_helper_resampler_free")
    mtmd_helper_resampler_free :: proc(ctx: ^mtmd_helper_resampler) ---

    @(link_name = "mtmd_helper_resampler_process")
    mtmd_helper_resampler_process :: proc(ctx: ^mtmd_helper_resampler, in_p: ^f32, n_in: uint, out: ^^f32) -> i64 ---

    @(link_name = "mtmd_helper_get_n_tokens")
    mtmd_helper_get_n_tokens :: proc(chunks: [^]mtmd_input_chunks) -> uint ---

    @(link_name = "mtmd_helper_get_n_pos")
    mtmd_helper_get_n_pos :: proc(chunks: [^]mtmd_input_chunks) -> pos ---

    @(link_name = "mtmd_helper_image_get_decoder_pos")
    mtmd_helper_image_get_decoder_pos :: proc(image: ^mtmd_image_tokens, pos_0: pos, out_pos: [^]mtmd_decoder_pos) ---

    @(link_name = "mtmd_helper_eval_chunks")
    mtmd_helper_eval_chunks :: proc(ctx: ^mtmd_context, lctx: ^context_, chunks: [^]mtmd_input_chunks, n_past: pos, seq_id_p: seq_id, n_batch: i32, logits_last: b8, new_n_past: ^pos) -> i32 ---

    @(link_name = "mtmd_helper_eval_chunk_single")
    mtmd_helper_eval_chunk_single :: proc(ctx: ^mtmd_context, lctx: ^context_, chunk: ^mtmd_input_chunk, n_past: pos, seq_id_p: seq_id, n_batch: i32, logits_last: b8, new_n_past: ^pos) -> i32 ---

    @(link_name = "mtmd_helper_decode_image_chunk")
    mtmd_helper_decode_image_chunk :: proc(ctx: ^mtmd_context, lctx: ^context_, chunk: ^mtmd_input_chunk, encoded_embd: ^f32, n_past: pos, seq_id_p: seq_id, n_batch: i32, new_n_past: ^pos, callback: mtmd_helper_post_decode_callback, user_data: rawptr) -> i32 ---

    @(link_name = "mtmd_helper_video_init")
    mtmd_helper_video_init :: proc(mctx: ^mtmd_context, path: cstring, params: mtmd_helper_video_init_params) -> ^mtmd_helper_video ---

    @(link_name = "mtmd_helper_video_init_from_buf")
    mtmd_helper_video_init_from_buf :: proc(mctx: ^mtmd_context, buf: ^u8, len: uint, params: mtmd_helper_video_init_params) -> ^mtmd_helper_video ---

    @(link_name = "mtmd_helper_video_free")
    mtmd_helper_video_free :: proc(ctx: ^mtmd_helper_video) ---

    @(link_name = "mtmd_helper_video_get_info")
    mtmd_helper_video_get_info :: proc(ctx: ^mtmd_helper_video) -> mtmd_helper_video_info ---

    @(link_name = "mtmd_helper_video_read_next")
    mtmd_helper_video_read_next :: proc(ctx: ^mtmd_helper_video, out_bitmap: ^^mtmd_bitmap, out_text: ^cstring) -> i32 ---

    @(link_name = "mtmd_helper_get_capabilities")
    mtmd_helper_get_capabilities :: proc(model_p: ^model, mctx: ^mtmd_context) -> mtmd_helper_cap ---

    @(link_name = "mtmd_helper_model_can_chat")
    mtmd_helper_model_can_chat :: proc(lctx: ^context_, mctx: ^mtmd_context) -> b8 ---

    @(link_name = "mtmd_helper_support_video")
    mtmd_helper_support_video :: proc(ctx: ^mtmd_context) -> b8 ---

    @(link_name = "mtmd_helper_gen_audio_inp_default")
    mtmd_helper_gen_audio_inp_default :: proc() -> mtmd_helper_gen_audio_inp ---

    @(link_name = "mtmd_helper_gen_audio_init")
    mtmd_helper_gen_audio_init :: proc(lctx: ^context_, mctx: ^mtmd_context) -> ^mtmd_helper_gen_audio ---

    @(link_name = "mtmd_helper_gen_audio_free")
    mtmd_helper_gen_audio_free :: proc(ctx: ^mtmd_helper_gen_audio) ---

    @(link_name = "mtmd_helper_gen_audio_reset")
    mtmd_helper_gen_audio_reset :: proc(ctx: ^mtmd_helper_gen_audio) ---

    @(link_name = "mtmd_helper_gen_audio_set_input")
    mtmd_helper_gen_audio_set_input :: proc(ctx: ^mtmd_helper_gen_audio, inp: ^mtmd_helper_gen_audio_inp) -> i32 ---

    @(link_name = "mtmd_helper_gen_audio_step_prompt")
    mtmd_helper_gen_audio_step_prompt :: proc(ctx: ^mtmd_helper_gen_audio, n_batch: i32) -> i32 ---

    @(link_name = "mtmd_helper_gen_audio_step_gen")
    mtmd_helper_gen_audio_step_gen :: proc(ctx: ^mtmd_helper_gen_audio, sampled: token, h_state_in: ^f32, h_state_out: ^^f32, out_stop: ^b8) -> i32 ---

    @(link_name = "mtmd_helper_gen_audio_next_is_text")
    mtmd_helper_gen_audio_next_is_text :: proc(ctx: ^mtmd_helper_gen_audio) -> b8 ---

    @(link_name = "mtmd_helper_gen_audio_get_logit_bias")
    mtmd_helper_gen_audio_get_logit_bias :: proc(ctx: ^mtmd_helper_gen_audio, n_bias: [^]uint) -> ^logit_bias ---

    @(link_name = "mtmd_helper_audio_stream_get_logit_bias")
    mtmd_helper_audio_stream_get_logit_bias :: proc(mctx: ^mtmd_context, model_p: ^model, out: ^logit_bias, n_max: i32) -> i32 ---

    @(link_name = "mtmd_helper_gen_audio_get_output")
    mtmd_helper_gen_audio_get_output :: proc(ctx: ^mtmd_helper_gen_audio, out_sample_rate: ^i32, out_data: ^cstring, out_data_len: ^uint, out_n_samples: [^]i64) -> i32 ---

    @(link_name = "mtmd_helper_gen_audio_flush")
    mtmd_helper_gen_audio_flush :: proc(ctx: ^mtmd_helper_gen_audio) -> i32 ---

}
