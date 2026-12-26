"""Yalnızca yerel Firebase emülatörüne örnek hesaplar yazar (canlı veriye dokunmaz).

    firebase emulators:start --only auth,firestore
    python3 scripts/seed_emulator.py

Tüm örnek hesapların şifresi: Deneme123
"""
import json
import urllib.request
from datetime import datetime, timezone

PROJECT = "randevups-852ad"
AUTH = "http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1"
STORE = f"http://127.0.0.1:8085/v1/projects/{PROJECT}/databases/(default)/documents"
PASSWORD = "Deneme123"


def call(url, body, method="POST"):
    req = urllib.request.Request(
        url, json.dumps(body).encode(), method=method,
        headers={"Content-Type": "application/json", "Authorization": "Bearer owner"})
    return json.load(urllib.request.urlopen(req))


def value(v):
    if isinstance(v, bool):
        return {"booleanValue": v}
    if isinstance(v, int):
        return {"integerValue": str(v)}
    if isinstance(v, datetime):
        return {"timestampValue": v.isoformat().replace("+00:00", "Z")}
    if isinstance(v, list):
        return {"arrayValue": {"values": [value(x) for x in v]}}
    if isinstance(v, dict):
        return {"mapValue": {"fields": {k: value(x) for k, x in v.items()}}}
    return {"stringValue": v}


def account(email, name, bio, business=None, services=(), private=False, auto=False):
    user = call(f"{AUTH}/projects/{PROJECT}/accounts",
                {"email": email, "password": PASSWORD, "displayName": name,
                 "emailVerified": True})
    now = datetime.now(timezone.utc)
    doc = {
        "id": user["localId"], "email": email, "displayName": name, "bio": bio,
        "interests": [], "socialMediaLinks": [], "followers": [], "following": [],
        "followRequests": [], "sentFollowRequests": [], "blockedUsers": [],
        "privacySettings": {},
        "appointmentSettings": {
            "isPrivateProfile": private, "autoAcceptAppointments": auto,
            "availableDays": [1, 2, 3, 4, 5, 6],
            "availableHours": {"start": "09:00", "end": "19:00"},
            "maxAppointmentsPerDay": 12, "minNoticeHours": 1,
            "blockedDates": [], "blockedTimeSlots": {}},
        "createdAt": now, "lastSeen": now, "language": "tr",
        "emailVerified": True, "disabled": False, "onboarded": True,
        "accountType": "business" if business else "personal",
        "business": business or {},
        "services": [{"id": f"s{i}", "name": n, "durationMinutes": m, "price": p}
                     for i, (n, m, p) in enumerate(services)],
    }
    call(f"{STORE}/users/{user['localId']}",
         {"fields": {k: value(v) for k, v in doc.items()}}, "PATCH")
    print(email)


account("kuafor@example.com", "Mavi Makas", "Randevulu çalışan mahalle kuaförü.",
        {"category": "hair", "phone": "05550000001", "address": "Moda Cd. 12, Kadıköy"},
        [("Saç kesimi", 45, 600), ("Sakal", 30, 300), ("Saç boyama", 120, 1800)])
account("klinik@example.com", "Işık Diş Kliniği", "Aile diş hekimliği.",
        {"category": "health", "phone": "05550000002", "address": "Bağdat Cd. 210, Maltepe"},
        [("Muayene", 30, 0), ("Diş temizliği", 60, 1500)], auto=True)
account("studyo@example.com", "Denge Pilates", "Birebir ve küçük grup dersleri.",
        {"category": "fitness", "phone": "05550000003", "address": "Nispetiye Cd. 8, Beşiktaş"},
        [("Birebir ders", 60, 900)])
account("elif@example.com", "Elif Kaya", "Ürün tasarımcısı.")
account("can@example.com", "Can Demir", "", private=True)
