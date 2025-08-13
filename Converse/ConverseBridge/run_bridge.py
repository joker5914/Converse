from flask import Flask, request, jsonify
from translator import translate_text

app = Flask(__name__)

@app.route("/translate", methods=["POST"])
def translate():
    data = request.json
    source = data.get("source", "en")
    target = data.get("target", "es")
    text = data.get("text", "")
    translated = translate_text(source, target, text)
    return jsonify({"translatedText": translated})

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000)
