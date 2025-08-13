from flask import Flask, request, jsonify
import requests

app = Flask(__name__)

# LibreTranslate local URL (installed via our service)
LIBRETRANSLATE_URL = "http://127.0.0.1:5000/translate"

@app.route("/translate", methods=["POST"])
def translate():
    data = request.get_json()

    # Validate required fields
    if not data or not all(k in data for k in ("q", "source", "target")):
        return jsonify({"error": "Missing required parameters"}), 400

    try:
        # Forward request to local LibreTranslate service
        resp = requests.post(
            LIBRETRANSLATE_URL,
            json={
                "q": data["q"],
                "source": data["source"],
                "target": data["target"],
                "format": data.get("format", "text")
            },
            timeout=10
        )
        resp.raise_for_status()
        return jsonify(resp.json())

    except requests.exceptions.RequestException as e:
        return jsonify({"error": str(e)}), 500


@app.route("/health", methods=["GET"])
def health():
    # Simple check endpoint
    return jsonify({"status": "ok"})


if __name__ == "__main__":
    # Listen only locally on port 5001 (so WoW bridge calls this, not 5000 directly)
    app.run(host="127.0.0.1", port=5001)
