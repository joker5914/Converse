import requests

def translate_text(source, target, text):
    response = requests.post(
        "http://127.0.0.1:5000/translate",
        json={"q": text, "source": source, "target": target, "format": "text"}
    )
    return response.json().get("translatedText", "")
