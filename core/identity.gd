extends RefCounted
# Introduced v0.1. Built-in SHA-256 and OS-backed Crypto. Record keys, never credentials.
static func uuid() -> String:
	var bytes := Crypto.new().generate_random_bytes(16)
	bytes[6] = (bytes[6] & 15) | 64
	bytes[8] = (bytes[8] & 63) | 128
	var s := bytes.hex_encode()
	return "%s-%s-%s-%s-%s" % [s.left(8),s.substr(8,4),s.substr(12,4),s.substr(16,4),s.right(12)]

static func canonical(key:String) -> String:
	assert(not key.is_empty() and key.validate_filename()==key and not key.contains("|"))
	return "model-v1|range01|" + key

static func instance_id(model:String, seed_hex:String) -> String:
	return ("instance-v1|range01|"+model+"|"+seed_hex).sha256_text()

static func insert(registry:Dictionary, item:Dictionary) -> bool:
	if registry.has(item.id) or item.id != instance_id(item.model,item.seed_hex):
		return false
	registry[item.id] = item
	return true
