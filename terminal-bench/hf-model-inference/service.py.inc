from flask import Flask, jsonify, request
import torch
from transformers import AutoModelForSequenceClassification, AutoTokenizer

app = Flask(__name__)
tokenizer = AutoTokenizer.from_pretrained("MODEL_PATH", local_files_only=True)
model = AutoModelForSequenceClassification.from_pretrained("MODEL_PATH", local_files_only=True)
model.eval()
torch.set_num_threads(2)

@app.get("/")
def ready():
    return jsonify(status="ready")

@app.post("/sentiment")
def sentiment():
    body = request.get_json(silent=True)
    if not isinstance(body, dict) or not isinstance(body.get("text"), str):
        return jsonify(error="Expected a JSON object with a text string"), 400
    encoding = tokenizer(body["text"], return_tensors="pt", truncation=True)
    with torch.inference_mode():
        logits = model(**encoding).logits[0]
        confidence = logits.softmax(dim=-1).tolist()
    scores = {model.config.id2label[i].lower(): value for i, value in enumerate(confidence)}
    return jsonify(sentiment=max(scores, key=scores.get), confidence=scores)

if __name__ == "__main__":
    app.run(host="LISTEN_HOST", port=LISTEN_PORT, use_reloader=False)
