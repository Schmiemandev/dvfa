# DVFA Mock Backend Server
# Run (Local): pip install -r requirements.txt && python server.py
# Run (Docker): docker compose up -d
#
# Deliberately vulnerable. Do not reuse any of this in a real API.
from datetime import datetime, timedelta, timezone
from functools import wraps

import jwt
from flask import Flask, g, jsonify, request

app = Flask(__name__)

# Shared with the mobile app, which checks token signatures itself (Challenge 14).
JWT_SECRET = "dvfa-hs256-signing-key-2026-prod"
JWT_ALGORITHM = "HS256"
TOKEN_LIFETIME = timedelta(hours=12)

ACCOUNTS = {
    "88888888": {
        "pin": "1234",
        "name": "Alex Morgan",
        "role": "customer",
        "balance": "$12,450.00",
        "transactions": [
            {"date": "2026-11-28", "description": "Starbucks Coffee", "amount": "-5.45"},
            {"date": "2026-11-27", "description": "Salary Deposit", "amount": "+4,200.00"},
            {"date": "2026-11-25", "description": "Amazon.com", "amount": "-120.50"},
            {"date": "2026-11-22", "description": "Gym Membership", "amount": "-45.00"},
            {"date": "2026-11-20", "description": "Rent", "amount": "-1,650.00"},
        ],
    },
    "88888885": {
        "pin": "7391",
        "name": "Priya Raman",
        "role": "customer",
        "balance": "$3,212.18",
        "transactions": [
            {"date": "2026-11-29", "description": "Grocery Store", "amount": "-86.20"},
            {"date": "2026-11-26", "description": "Salary Deposit", "amount": "+2,950.00"},
            {"date": "2026-11-24", "description": "Pharmacy", "amount": "-23.10"},
        ],
    },
    "88888886": {
        "pin": "5502",
        "name": "Tom Okafor",
        "role": "customer",
        "balance": "$58.40",
        "transactions": [
            {"date": "2026-11-30", "description": "Payday Loan Repayment", "amount": "-400.00"},
            {"date": "2026-11-23", "description": "Online Casino", "amount": "-250.00"},
            {"date": "2026-11-21", "description": "Online Casino", "amount": "-180.00"},
        ],
    },
    "88888890": {
        "pin": "0417",
        "name": "Lena Vos",
        "role": "customer",
        "balance": "$41,075.92",
        "transactions": [
            {"date": "2026-11-27", "description": "Fertility Clinic", "amount": "-3,400.00"},
            {"date": "2026-11-26", "description": "Salary Deposit", "amount": "+6,100.00"},
        ],
    },
    "88888801": {
        "pin": "9020",
        "name": "Victoria Hale (CEO)",
        "role": "admin",
        "balance": "$2,318,440.00",
        "transactions": [
            {"date": "2026-11-30", "description": "Board Bonus Q4", "amount": "+250,000.00"},
            {"date": "2026-11-28", "description": "Offshore Transfer - Cayman Trust", "amount": "-180,000.00"},
            {"date": "2026-11-25", "description": "Yacht Club Membership", "amount": "-12,500.00"},
        ],
    },
}


def issue_token(account_id):
    account = ACCOUNTS[account_id]
    now = datetime.now(timezone.utc)
    claims = {
        "sub": account_id,
        "name": account["name"],
        "role": account["role"],
        "iat": now,
        "exp": now + TOKEN_LIFETIME,
    }
    return jwt.encode(claims, JWT_SECRET, algorithm=JWT_ALGORITHM)


def require_token(view):
    @wraps(view)
    def wrapper(*args, **kwargs):
        header = request.headers.get("Authorization", "")
        if not header.startswith("Bearer "):
            return jsonify({"status": "error", "message": "Missing bearer token"}), 401
        try:
            g.claims = jwt.decode(
                header.removeprefix("Bearer "), JWT_SECRET, algorithms=[JWT_ALGORITHM]
            )
        except jwt.InvalidTokenError:
            return jsonify({"status": "error", "message": "Invalid or expired token"}), 401
        return view(*args, **kwargs)

    return wrapper


# Challenge 3: unauthenticated, plain HTTP.
@app.route('/v1/balance', methods=['GET'])
def get_balance():
    response = {
        "status": "success",
        "balance": "$12,450.00",
        "message": "Plaintext traffic intercepted"
    }
    return jsonify(response), 200


# No rate limiting or lockout: the 4-digit PIN can be brute-forced online.
@app.route('/v1/auth/login', methods=['POST'])
def login():
    body = request.get_json(silent=True) or {}
    account_id = str(body.get("account_id", ""))
    pin = str(body.get("pin", ""))

    account = ACCOUNTS.get(account_id)
    if account is None or account["pin"] != pin:
        return jsonify({"status": "error", "message": "Invalid account ID or PIN"}), 401

    return jsonify({"status": "success", "token": issue_token(account_id)}), 200


# Challenge 13: checks that the token is valid, but not that it belongs to account_id.
@app.route('/v1/accounts/<account_id>/transactions', methods=['GET'])
@require_token
def get_transactions(account_id):
    account = ACCOUNTS.get(account_id)
    if account is None:
        return jsonify({"status": "error", "message": "Account not found"}), 404

    return jsonify({
        "status": "success",
        "account_id": account_id,
        "name": account["name"],
        "balance": account["balance"],
        "transactions": account["transactions"],
    }), 200


# Challenge 14: trusts the role claim in a token anyone with the secret can sign.
@app.route('/v1/admin/customers', methods=['GET'])
@require_token
def list_customers():
    if g.claims.get("role") != "admin":
        return jsonify({"status": "error", "message": "Admin role required"}), 403

    customers = [
        {
            "account_id": account_id,
            "name": account["name"],
            "role": account["role"],
            "balance": account["balance"],
            "pin": account["pin"],
        }
        for account_id, account in ACCOUNTS.items()
    ]
    return jsonify({"status": "success", "customers": customers}), 200


if __name__ == '__main__':
    app.run(host="0.0.0.0", port=5000)
