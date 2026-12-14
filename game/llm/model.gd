# The local model. ask() gives its reply, or null if it cannot be had in time.
extends Node

const URL := "http://127.0.0.1:11434/api/generate"
const MODEL := "qwen3:4b-instruct"
const CONTEXT := 2048         # the order prompt with its examples is about 700 words

var limit := 5.0             # seconds; nothing waits on it, the buttons stay live
var chat_limit := 12.0
var keep_alive := "5m"
var url := URL
var fresh_for := 240000       # ms: less than keep_alive, after which the model may have been unloaded
var _used := -1               # when it last answered; -1: not known to be loaded
var _warming := false
var _wanted := false          # a real order has come in: stop practising


func ask(prompt: String) -> Variant:
	_wanted = true
	return await _answer(prompt, limit)


# Talk, not a one-word order: longer, looser, and given more time. The context stays the same size,
# so the model is not loaded afresh.
func chat(prompt: String) -> Variant:
	_wanted = true
	var reply: Variant = await _post({"model": MODEL, "prompt": prompt, "stream": false, "keep_alive": keep_alive,
		"options": {"temperature": 0.7, "num_predict": 50, "num_ctx": CONTEXT, "stop": ["\n", "Captain:"]}}, chat_limit)
	_used = Time.get_ticks_msec() if reply is Dictionary else -1
	return reply.get("response") if reply is Dictionary else null


func _answer(prompt: String, seconds: float) -> Variant:
	var reply: Variant = await _post({"model": MODEL, "prompt": prompt, "stream": false, "keep_alive": keep_alive,
		"options": {"temperature": 0, "num_predict": 6, "num_ctx": CONTEXT}}, seconds)
	_used = Time.get_ticks_msec() if reply is Dictionary else -1
	return reply.get("response") if reply is Dictionary else null


# The first answers after loading are slow, so a few practice orders are sent and thrown away when a
# game starts, and again if the model may have been unloaded since it last answered.
func warm(prompts: Array) -> void:
	if _warming or (_used >= 0 and Time.get_ticks_msec() - _used < fresh_for):
		return
	_warming = true
	_wanted = false
	for prompt in prompts:
		if _wanted or await _answer(prompt, 60.0) == null:
			break
	_warming = false


func _post(body: Dictionary, seconds: float) -> Variant:
	var http := HTTPRequest.new()
	http.timeout = seconds
	add_child(http)
	var out: Variant = null
	if http.request(url, ["Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify(body)) == OK:
		var r: Array = await http.request_completed
		if r[0] == HTTPRequest.RESULT_SUCCESS and r[1] == 200:
			out = JSON.parse_string(r[3].get_string_from_utf8())
	http.queue_free()
	return out
