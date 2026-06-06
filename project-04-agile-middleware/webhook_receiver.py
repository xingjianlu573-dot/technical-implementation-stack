import hmac
import hashlib
import json
from flask import Flask, request, jsonify

app = Flask(__name__)
SHARED_SECRET_KEY = b"secure_webhook_token_signing_2026"

@app.route('/api/v1/sync/order', methods=['POST'])
def receive_secure_webhook():
    signature_header = request.headers.get('X-Hub-Signature-256')
    if not signature_header:
        return jsonify({"status": "DENIED", "reason": "Missing security signature token"}), 401
    
    raw_payload = request.get_data()
    computed_signature = "sha256=" + hmac.new(SHARED_SECRET_KEY, raw_payload, hashlib.sha256).hexdigest()
    
    if not hmac.compare_digest(computed_signature, signature_header):
        return jsonify({"status": "DENIED", "reason": "Signature verification failed"}), 403
    
    try:
        payload_data = json.loads(raw_payload)
        payment_status = payload_data.get("payment_status")
        if payment_status == "PAID":
            print(f"[AUDIT SUCCESS] 合同数据锁定存储。客户编号: {payload_data.get('client_id')}")
            return jsonify({"status": "SUCCESS", "action": "DATA_LOCKED_AND_SYNCED"}), 200
        else:
            return jsonify({"status": "SUCCESS", "action": "LOGGED_ONLY"}), 200
    except Exception as error_context:
        return jsonify({"status": "SYSTEM_ERROR", "detail": str(error_context)}), 500
