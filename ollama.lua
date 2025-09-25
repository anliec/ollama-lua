--[[
-- Simple Ollama client for Lua
-- Uses LuaSocket and cjson.safe
-- Supports optional image via file path
--]]

local http = require("socket.http")
local ltn12 = require("ltn12")
local json = require("cjson.safe")
local mime = require("mime")

local function read_file(path)
  local f = io.open(path, "rb")
  if not f then
    error("Cannot open image file: " .. path)
  end
  local content = f:read("*all")
  f:close()
  return content
end

local function send_prompt(model, prompt, image_path)
  local payload = {
    model = model,
    prompt = prompt,
    stream = false,
  }

  if image_path then
    local data = read_file(image_path)
    if not data then
      error("Image read failed: " .. image_path)
    end
    -- Base64 encode image content
    local b64 = mime.b64(data)
    -- Payload expects an array of base64 strings only
    payload.images = {b64}
  end

  local body = json.encode(payload)
  if not body then
    error("Failed to encode JSON payload")
  end

  local res_body = {}
  local _, code, _ = http.request{
    url = "http://localhost:11434/api/generate",
    method = "POST",
    headers = {
      ["Content-Type"] = "application/json",
      ["Content-Length"] = tostring(#body),
    },
    source = ltn12.source.string(body),
    sink = ltn12.sink.table(res_body),
  }

  if not code or code ~= 200 then
    error("Ollama request failed: HTTP " .. tostring(code))
  end

  local data = table.concat(res_body)
  local decoded = json.decode(data)
  if not decoded or not decoded.response then
    error("Unexpected Ollama response: " .. tostring(data))
  end
  return decoded.response
end

return {
  send_prompt = send_prompt,
}
