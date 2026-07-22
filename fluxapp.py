import requests, base64

API_KEY = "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"  # from build.nvidia.com
url = "https://ai.api.nvidia.com/v1/genai/black-forest-labs/flux.1-dev"

payload = {
    "prompt": "a cozy cabin in a snowy forest, cinematic lighting",
    "width": 1024,
    "height": 1024,
    "steps": 50,
    "seed": 0,
}
headers = {
    "Authorization": f"Bearer {API_KEY}",
    "Accept": "application/json",
}

resp = requests.post(url, headers=headers, json=payload)
resp.raise_for_status()
img_b64 = resp.json()["artifacts"][0]["base64"]

with open("out.png", "wb") as f:
    f.write(base64.b64decode(img_b64))