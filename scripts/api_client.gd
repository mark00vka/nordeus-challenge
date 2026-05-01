extends Node

const REQUEST_TIMEOUT := 10.0

func fetch_run() -> Dictionary:
	var url := ApiConfig.base_url + "/run"
	var body := await _http_get(url)
	if body.is_empty():
		return {}
	var parsed : Variant = JSON.parse_string(body)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("[ApiClient] /run returned non-object payload")
		return {}
	return parsed

func request_enemy_move(state: Dictionary) -> String:
	var encoded := _encode_state(state)
	var url := ApiConfig.base_url + "/battle/move?state=" + encoded
	var body := await _http_get(url)
	if body.is_empty():
		return ""
	var parsed : Variant = JSON.parse_string(body)
	if typeof(parsed) != TYPE_DICTIONARY or not (parsed as Dictionary).has("move"):
		push_error("[ApiClient] /battle/move returned bad payload: %s" % body)
		return ""
	return parsed["move"]

func _http_get(url: String) -> String:
	var req := HTTPRequest.new()
	req.timeout = REQUEST_TIMEOUT
	add_child(req)
	var err := req.request(url)
	if err != OK:
		push_error("[ApiClient] request() failed for %s (err=%s)" % [url, err])
		req.queue_free()
		return ""
	var result : Array = await req.request_completed
	req.queue_free()
	var http_result : int = result[0]
	var status_code : int = result[1]
	var body : PackedByteArray = result[3]
	if http_result != HTTPRequest.RESULT_SUCCESS:
		push_error("[ApiClient] HTTP failure (result=%s) for %s" % [http_result, url])
		return ""
	if status_code != 200:
		push_error("[ApiClient] HTTP %d for %s" % [status_code, url])
		return ""
	return body.get_string_from_utf8()

# urlsafe-base64-encoded JSON, padding stripped. Server accepts either form.
func _encode_state(state: Dictionary) -> String:
	var json_str := JSON.stringify(state)
	var b64 := Marshalls.utf8_to_base64(json_str)
	b64 = b64.replace("+", "-").replace("/", "_").rstrip("=")
	return b64
