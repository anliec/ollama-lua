-- Basic integration test for `ollama.send_prompt`
--
-- This test calls the real Ollama API (localhost:11434) and
-- sends a simple text prompt. It also verifies that an image
-- file `tmpimg.jpg` can be read, base64‑encoded, and sent.
--
-- NOTE: The test requires that an Ollama server is running and
-- the `gemma3:4b` model is available.

local ollama = require("ollama")
local json   = require("cjson.safe")

local function test_send_prompt()
  -- Basic text prompt
  local resp = ollama.send_prompt("gemma3:4b", "Hello from test")
  assert(resp, "No response from Ollama")
  print("Text prompt response:", resp)

  -- Prompt with image
  -- tmpimg.jpg should exist in project root. If not, the test will
  -- raise an error. The dummy content is sufficient for a base64
  -- encoding test because Ollama doesn't care about the actual
  -- image data for this simple model.
  local temp_image = "tmpimg.jpg"
  local img_resp = ollama.send_prompt("gemma3:4b", "Describe image", temp_image)
  assert(img_resp, "No image response from Ollama")
  print("Image prompt response:", img_resp)
end

test_send_prompt()
print("ollama.test.lua test passed")

